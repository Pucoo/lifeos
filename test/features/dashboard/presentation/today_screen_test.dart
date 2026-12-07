import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';

import '../../../support/app_harness.dart';
import '../../habits/domain/fake_habit_repository.dart';
import '../../schedule/domain/fake_schedule_repository.dart';
import '../../tasks/domain/fake_task_repository.dart';

// Tuesday 10 March 2026 is "today".

ScheduleEntry _entry(
  String id, {
  required String title,
  int start = 540,
  int end = 600,
  int weekday = DateTime.tuesday,
}) => ScheduleEntry(
  id: id,
  title: title,
  kind: ScheduleKind.recurring,
  weekday: weekday,
  startMinuteOfDay: start,
  endMinuteOfDay: end,
  createdAt: DateTime.utc(2026, 3, 1),
  updatedAt: DateTime.utc(2026, 3, 1),
);

Task _task(String id, {required String title, TaskStatus? status}) => Task(
  id: id,
  title: title,
  priority: TaskPriority.medium,
  status: status ?? TaskStatus.todo,
  dueDate: DateTime(2026, 3, 10),
  createdAt: DateTime.utc(2026, 3, 1),
  updatedAt: DateTime.utc(2026, 3, 1),
);

Habit _habit(
  String id, {
  required String name,
  Set<int> weekdays = const {2},
}) => Habit(
  id: id,
  name: name,
  weekdays: weekdays,
  createdAt: DateTime(2026, 3, 2, 8).toUtc(),
  updatedAt: DateTime.utc(2026, 3, 2),
);

HabitLog _log(String habitId, HabitLogStatus status) => HabitLog(
  id: '$habitId-log',
  habitId: habitId,
  date: DateTime(2026, 3, 10),
  status: status,
  loggedAt: DateTime.utc(2026, 3, 10),
);

class _ScriptedSchedule extends FakeScheduleRepository {
  Stream<List<ScheduleEntry>> Function()? watchOverride;

  @override
  Stream<List<ScheduleEntry>> watchScheduleForDate(DateTime date) =>
      watchOverride?.call() ?? super.watchScheduleForDate(date);
}

class _ScriptedHabits extends FakeHabitRepository {
  Stream<List<Habit>> Function()? watchOverride;

  @override
  Stream<List<Habit>> watchHabits() =>
      watchOverride?.call() ?? super.watchHabits();
}

/// A tall test surface, so the whole Today list is built without scrolling.
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Finder _checkboxOf(String title) => find.descendant(
  of: find.widgetWithText(ListTile, title),
  matching: find.byType(Checkbox),
);

void main() {
  late FakeTaskRepository tasks;
  late _ScriptedSchedule schedule;
  late _ScriptedHabits habits;

  setUp(() {
    tasks = FakeTaskRepository();
    schedule = _ScriptedSchedule();
    habits = _ScriptedHabits();
  });

  Future<void> pump(WidgetTester tester, {bool settle = true}) {
    _useTallScreen(tester);
    return pumpLifeOsApp(
      tester,
      tasks: tasks,
      schedule: schedule,
      habits: habits,
      settle: settle,
    );
  }

  testWidgets('shows calm empty states when nothing is planned', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Tuesday, March 10, 2026'), findsOneWidget);
    expect(find.text('Nothing planned for today.'), findsOneWidget);
    expect(find.text('No events today.'), findsOneWidget);
    expect(find.text('No tasks due today.'), findsOneWidget);
    expect(find.text('No habits scheduled today.'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('combines schedule, tasks, habits and progress', (tester) async {
    schedule
      ..seed(_entry('late', title: 'Evening study', start: 1080, end: 1140))
      ..seed(_entry('early', title: 'Standup'))
      ..seed(_entry('other-day', title: 'Gym class', weekday: DateTime.friday));
    tasks
      ..seed(_task('t1', title: 'Pay rent'))
      ..seed(_task('t2', title: 'Call bank', status: TaskStatus.done))
      ..seed(
        Task(
          id: 't3',
          title: 'Due tomorrow',
          priority: TaskPriority.medium,
          status: TaskStatus.todo,
          dueDate: DateTime(2026, 3, 11),
          createdAt: DateTime.utc(2026, 3, 1),
          updatedAt: DateTime.utc(2026, 3, 1),
        ),
      );
    habits
      ..seed(_habit('read', name: 'Read'))
      ..seed(_habit('run', name: 'Run'))
      ..seed(_habit('gym', name: 'Gym', weekdays: {3}))
      ..seedLog(_log('run', HabitLogStatus.skipped));

    await pump(tester);

    expect(find.text("Today's schedule"), findsOneWidget);
    expect(find.text('Standup'), findsOneWidget);
    expect(find.text('Evening study'), findsOneWidget);
    expect(find.text('Gym class'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Standup')).dy,
      lessThan(tester.getTopLeft(find.text('Evening study')).dy),
    );

    expect(find.text('Pay rent'), findsOneWidget);
    expect(find.text('Call bank'), findsOneWidget);
    expect(find.text('Due tomorrow'), findsNothing);

    expect(find.text("Today's habits"), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Run'), findsOneWidget);
    expect(find.text('Gym'), findsNothing);

    // Tasks: 1 of 2 done. Habits: Read not done, Run skipped (left out).
    expect(find.text('1 of 3 done today'), findsOneWidget);
    expect(find.text('Nothing planned for today.'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('completing a task updates the progress', (tester) async {
    tasks
      ..seed(_task('t1', title: 'Pay rent'))
      ..seed(_task('t2', title: 'Call bank'));
    await pump(tester);
    expect(find.text('0 of 2 done today'), findsOneWidget);

    await tester.tap(_checkboxOf('Pay rent'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 2 done today'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.5);
  });

  testWidgets('completing and skipping habits updates the progress', (
    tester,
  ) async {
    habits
      ..seed(_habit('read', name: 'Read'))
      ..seed(_habit('run', name: 'Run'));
    await pump(tester);
    expect(find.text('0 of 2 done today'), findsOneWidget);

    await tester.tap(_checkboxOf('Read'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 done today'), findsOneWidget);

    // Skipping Run leaves it out, so Read alone is 1 of 1.
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Run'),
        matching: find.byTooltip('Habit actions'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip today'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 done today'), findsOneWidget);

    // Clearing Read again leaves 0 of 1.
    await tester.tap(_checkboxOf('Read'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 1 done today'), findsOneWidget);
  });

  testWidgets('shows a loading state for a section that is still loading', (
    tester,
  ) async {
    final pending = StreamController<List<ScheduleEntry>>();
    addTearDown(pending.close);
    schedule.watchOverride = () => pending.stream;

    await pump(tester, settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('a schedule error shows retry and does not hide the rest', (
    tester,
  ) async {
    schedule
      ..seed(_entry('a', title: 'Standup'))
      ..watchOverride = () =>
          Stream.error(const DatabaseFailure('Could not load the schedule.'));
    tasks.seed(_task('t1', title: 'Pay rent'));

    await pump(tester);

    expect(find.text('Could not load the schedule.'), findsOneWidget);
    expect(find.text('Pay rent'), findsOneWidget);
    expect(find.text('0 of 1 done today'), findsOneWidget);

    schedule.watchOverride = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Standup'), findsOneWidget);
    expect(find.text('Could not load the schedule.'), findsNothing);
  });

  testWidgets('a habit error shows retry and marks progress unavailable', (
    tester,
  ) async {
    habits
      ..seed(_habit('read', name: 'Read'))
      ..watchOverride = () =>
          Stream.error(const DatabaseFailure('Could not load habits.'));

    await pump(tester);

    expect(find.text('Could not load habits.'), findsWidgets);
    expect(find.textContaining('Progress is unavailable.'), findsOneWidget);

    habits.watchOverride = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Read'), findsOneWidget);
    expect(find.text('0 of 1 done today'), findsOneWidget);
  });

  testWidgets('unexpected errors show a generic message', (tester) async {
    schedule.watchOverride = () => Stream.error(StateError('bug'));

    await pump(tester);

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('bug'), findsNothing);
  });

  testWidgets('View Schedule and View Habits open their tabs', (tester) async {
    await pump(tester);

    await tester.tap(find.text('View Schedule'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Schedule'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Today'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Habits'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Habits'), findsOneWidget);
  });

  testWidgets('tapping an event opens it for editing', (tester) async {
    schedule.seed(_entry('a', title: 'Standup'));
    await pump(tester);

    await tester.tap(find.text('Standup'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Edit event'), findsOneWidget);
  });
}
