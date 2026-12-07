import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/core/time/local_day.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';
import 'package:lifeos/features/review/domain/entities/weekly_review.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';

import '../../../support/app_harness.dart';
import '../../habits/domain/fake_habit_repository.dart';
import '../../tasks/domain/fake_task_repository.dart';
import '../domain/fake_review_repository.dart';

// Tuesday 10 March 2026 is "today". The current week is 9 to 15 March.

Task _task(String id, {required String title, DateTime? completedAt}) => Task(
  id: id,
  title: title,
  priority: TaskPriority.medium,
  status: TaskStatus.done,
  completedAt: completedAt,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

Habit _habit(
  String id, {
  required String name,
  Set<int> weekdays = const {1, 2},
}) => Habit(
  id: id,
  name: name,
  weekdays: weekdays,
  createdAt: DateTime(2026, 1, 5, 8).toUtc(),
  updatedAt: DateTime.utc(2026, 1, 5),
);

HabitLog _log(String habitId, DateTime date, HabitLogStatus status) => HabitLog(
  id: '$habitId-${date.day}',
  habitId: habitId,
  date: date,
  status: status,
  loggedAt: DateTime.utc(2026, 3, 9),
);

class _ScriptedTasks extends FakeTaskRepository {
  Stream<List<Task>> Function()? completedOverride;

  @override
  Stream<List<Task>> watchTasksCompletedIn(LocalDayRange range) =>
      completedOverride?.call() ?? super.watchTasksCompletedIn(range);
}

class _ScriptedHabits extends FakeHabitRepository {
  Stream<List<Habit>> Function()? watchOverride;

  @override
  Stream<List<Habit>> watchHabits() =>
      watchOverride?.call() ?? super.watchHabits();
}

void main() {
  late _ScriptedTasks tasks;
  late _ScriptedHabits habits;
  late FakeReviewRepository review;

  setUp(() {
    tasks = _ScriptedTasks();
    habits = _ScriptedHabits();
    review = FakeReviewRepository();
  });

  Future<void> pump(WidgetTester tester, {bool settle = true}) {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return pumpLifeOsApp(
      tester,
      tasks: tasks,
      habits: habits,
      review: review,
      location: AppRoutes.review,
      settle: settle,
    );
  }

  testWidgets('shows empty states and an empty notes field', (tester) async {
    await pump(tester);

    expect(find.widgetWithText(AppBar, 'Review'), findsOneWidget);
    expect(find.text('Mar 9 – Mar 15'), findsOneWidget);
    expect(find.text('No tasks completed this week.'), findsOneWidget);
    expect(find.text('No habits scheduled this week.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('lists tasks completed in the week with their count', (
    tester,
  ) async {
    tasks
      ..seed(
        _task(
          'b',
          title: 'Pay rent',
          completedAt: DateTime(2026, 3, 10, 8).toUtc(),
        ),
      )
      ..seed(
        _task(
          'a',
          title: 'Call bank',
          completedAt: DateTime(2026, 3, 9, 15).toUtc(),
        ),
      )
      ..seed(
        _task(
          'last-week',
          title: 'Old task',
          completedAt: DateTime(2026, 3, 8, 23).toUtc(),
        ),
      )
      ..seed(_task('migrated', title: 'Migrated task'));

    await pump(tester);

    expect(find.text('Tasks completed: 2'), findsOneWidget);
    expect(find.text('Call bank'), findsOneWidget);
    expect(find.text('Pay rent'), findsOneWidget);
    expect(find.text('Old task'), findsNothing);
    expect(find.text('Migrated task'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Call bank')).dy,
      lessThan(tester.getTopLeft(find.text('Pay rent')).dy),
    );
    expect(find.text('Mon, Mar 9'), findsOneWidget);
    expect(find.text('Tue, Mar 10'), findsOneWidget);
  });

  testWidgets('shows habit completion for the week', (tester) async {
    habits
      ..seed(_habit('read', name: 'Read'))
      ..seed(_habit('run', name: 'Run', weekdays: {1}))
      ..seedLog(_log('read', DateTime(2026, 3, 9), HabitLogStatus.completed))
      ..seedLog(_log('run', DateTime(2026, 3, 9), HabitLogStatus.skipped));

    await pump(tester);

    // Read: Monday and Tuesday counted so far, Monday done. Run: Monday only,
    // skipped.
    expect(find.text('1 of 2 completed'), findsOneWidget);
    expect(find.text('0 of 1 completed, 1 skipped'), findsOneWidget);
    expect(find.text('1 of 3 completed, 1 skipped'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('No habits scheduled this week.'), findsNothing);
  });

  testWidgets('week navigation shows another week and returns', (tester) async {
    tasks.seed(
      _task(
        'old',
        title: 'Old task',
        completedAt: DateTime(2026, 3, 5, 12).toUtc(),
      ),
    );
    habits
      ..seed(_habit('read', name: 'Read'))
      ..seedLog(_log('read', DateTime(2026, 3, 2), HabitLogStatus.completed));
    await pump(tester);
    expect(find.text('Old task'), findsNothing);

    await tester.tap(find.byTooltip('Previous week'));
    await tester.pumpAndSettle();

    expect(find.text('Mar 2 – Mar 8'), findsOneWidget);
    expect(find.text('Old task'), findsOneWidget);
    expect(find.text('Tasks completed: 1'), findsOneWidget);
    // A past week counts every scheduled day: Monday done, Tuesday not.
    expect(find.text('1 of 2 completed'), findsWidgets);

    await tester.tap(find.text('This week'));
    await tester.pumpAndSettle();

    expect(find.text('Mar 9 – Mar 15'), findsOneWidget);
    expect(find.text('Old task'), findsNothing);
  });

  testWidgets('a future week has nothing scheduled', (tester) async {
    habits.seed(_habit('read', name: 'Read'));
    await pump(tester);

    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();

    expect(find.text('Mar 16 – Mar 22'), findsOneWidget);
    expect(find.text('No habits scheduled this week.'), findsOneWidget);
    expect(find.text('No tasks completed this week.'), findsOneWidget);
  });

  group('notes', () {
    testWidgets('are saved for the week and shown when it is reopened', (
      tester,
    ) async {
      await pump(tester);

      await tester.enterText(find.byType(TextField), '  Good week.  ');
      await tester.tap(find.text('Save notes'));
      await tester.pumpAndSettle();

      expect(review.reviews['2026-03-09']!.notes, 'Good week.');
      expect(find.text('Notes saved.'), findsOneWidget);

      await tester.tap(find.byTooltip('Next week'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );

      await tester.tap(find.byTooltip('Previous week'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Good week.',
      );
    });

    testWidgets('load from the saved review', (tester) async {
      review.seed(
        WeeklyReview(
          id: 'r',
          weekStart: DateTime(2026, 3, 9),
          notes: 'Earlier notes',
          createdAt: DateTime.utc(2026, 3, 9),
          updatedAt: DateTime.utc(2026, 3, 9),
        ),
      );

      await pump(tester);

      expect(find.text('Earlier notes'), findsOneWidget);
    });

    testWidgets('can be cleared', (tester) async {
      review.seed(
        WeeklyReview(
          id: 'r',
          weekStart: DateTime(2026, 3, 9),
          notes: 'Earlier notes',
          createdAt: DateTime.utc(2026, 3, 9),
          updatedAt: DateTime.utc(2026, 3, 9),
        ),
      );
      await pump(tester);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.text('Save notes'));
      await tester.pumpAndSettle();

      expect(review.reviews['2026-03-09']!.notes, isNull);
    });

    testWidgets('do not change what is typed while the stream updates', (
      tester,
    ) async {
      await pump(tester);

      await tester.enterText(find.byType(TextField), 'Draft');
      await tester.tap(find.text('Save notes'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Draft, more');
      await tester.pumpAndSettle();

      expect(find.text('Draft, more'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('shows a loading state', (tester) async {
      final pending = StreamController<List<Task>>();
      addTearDown(pending.close);
      tasks.completedOverride = () => pending.stream;

      await pump(tester, settle: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows an error state with retry', (tester) async {
      tasks
        ..seed(
          _task(
            'a',
            title: 'Recovered',
            completedAt: DateTime(2026, 3, 10).toUtc(),
          ),
        )
        ..completedOverride = () =>
            Stream.error(const DatabaseFailure('Could not load tasks.'));

      await pump(tester);

      expect(find.text('Could not load tasks.'), findsOneWidget);
      expect(find.text('Save notes'), findsOneWidget);

      tasks.completedOverride = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Recovered'), findsOneWidget);
    });

    testWidgets('a habit error also shows retry', (tester) async {
      habits.watchOverride = () =>
          Stream.error(const DatabaseFailure('Could not load habits.'));

      await pump(tester);

      expect(find.text('Could not load habits.'), findsOneWidget);

      habits.watchOverride = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Could not load habits.'), findsNothing);
      expect(find.text('No habits scheduled this week.'), findsOneWidget);
    });

    testWidgets('unexpected errors show a generic message', (tester) async {
      tasks.completedOverride = () => Stream.error(StateError('bug'));

      await pump(tester);

      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('bug'), findsNothing);
    });
  });
}
