import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';

import '../domain/fake_habit_repository.dart';
import 'habit_test_app.dart';

// Tuesday 10 March 2026 is "today". Habits are created on 2 March.
Habit _habit(
  String id, {
  String? name,
  String? description,
  Set<int> weekdays = const {1, 2, 3},
  bool isActive = true,
}) => Habit(
  id: id,
  name: name ?? 'Habit $id',
  description: description,
  weekdays: weekdays,
  isActive: isActive,
  createdAt: DateTime(2026, 3, 2, 8).toUtc(),
  updatedAt: DateTime(2026, 3, 2, 8).toUtc(),
);

HabitLog _log(String habitId, DateTime date, HabitLogStatus status) => HabitLog(
  id: '$habitId-${date.day}',
  habitId: habitId,
  date: date,
  status: status,
  loggedAt: DateTime.utc(2026, 3, 9),
);

/// A fake whose habit list stream can be replaced, for loading and error
/// states.
class _ScriptedRepository extends FakeHabitRepository {
  Stream<List<Habit>> Function()? watchOverride;

  @override
  Stream<List<Habit>> watchHabits() =>
      watchOverride?.call() ?? super.watchHabits();
}

/// Scrolls [finder] into view and taps it. Settles first, because a
/// focused text field scrolls itself back into view after enterText.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  late _ScriptedRepository repository;

  setUp(() {
    repository = _ScriptedRepository();
  });

  group('Habits screen', () {
    testWidgets('shows a loading state', (tester) async {
      final pending = StreamController<List<Habit>>();
      addTearDown(pending.close);
      repository.watchOverride = () => pending.stream;

      await pumpHabitApp(tester, repository, settle: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows an error state with retry', (tester) async {
      repository
        ..seed(_habit('a', name: 'Recovered'))
        ..watchOverride = () =>
            Stream.error(const DatabaseFailure('Could not load habits.'));

      await pumpHabitApp(tester, repository);

      expect(find.text('Could not load habits.'), findsOneWidget);

      repository.watchOverride = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Recovered'), findsOneWidget);
    });

    testWidgets('unexpected errors show a generic message', (tester) async {
      repository.watchOverride = () => Stream.error(StateError('bug'));

      await pumpHabitApp(tester, repository);

      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('bug'), findsNothing);
    });

    testWidgets('shows an empty state', (tester) async {
      await pumpHabitApp(tester, repository);

      expect(find.text('No habits yet'), findsOneWidget);
    });

    testWidgets('lists active habits by name with schedule and completion', (
      tester,
    ) async {
      repository
        ..seed(_habit('b', name: 'Run', weekdays: {2, 4}))
        ..seed(_habit('a', name: 'Read', weekdays: {1, 2, 3, 4, 5, 6, 7}))
        ..seed(_habit('gone', name: 'Old habit', isActive: false))
        ..seedLog(_log('b', DateTime(2026, 3, 10), HabitLogStatus.completed));

      await pumpHabitApp(tester, repository);

      expect(find.text('Old habit'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Read')).dy,
        lessThan(tester.getTopLeft(find.text('Run')).dy),
      );
      // Read: Monday and Tuesday counted so far, nothing logged.
      expect(find.text('Every day · 0 of 2 completed'), findsOneWidget);
      // Run: only Tuesday counted so far, and it is completed.
      expect(find.text('Tue, Thu · 1 of 1 completed'), findsOneWidget);
    });

    testWidgets('a habit not scheduled today has no checkbox', (tester) async {
      repository.seed(_habit('a', name: 'Gym', weekdays: {1, 3}));

      await pumpHabitApp(tester, repository);

      expect(find.byType(Checkbox), findsNothing);
      expect(find.byIcon(Icons.event_busy_outlined), findsOneWidget);
    });

    testWidgets('the checkbox completes today and clears it again', (
      tester,
    ) async {
      repository.seed(_habit('a', name: 'Read'));
      await pumpHabitApp(tester, repository);

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(repository.logs.values.single.status, HabitLogStatus.completed);
      expect(repository.logs.values.single.date, DateTime(2026, 3, 10));
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
      expect(find.textContaining('1 of 2 completed'), findsOneWidget);

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(repository.logs, isEmpty);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    });

    testWidgets('the menu skips today and then clears the log', (tester) async {
      repository.seed(_habit('a', name: 'Read'));
      await pumpHabitApp(tester, repository);

      await tester.tap(find.byTooltip('Habit actions'));
      await tester.pumpAndSettle();
      expect(find.text('Mark as completed'), findsOneWidget);
      expect(find.text('Skip today'), findsOneWidget);
      expect(find.text("Clear today's log"), findsNothing);
      await tester.tap(find.text('Skip today'));
      await tester.pumpAndSettle();

      expect(repository.logs.values.single.status, HabitLogStatus.skipped);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isNull);
      expect(find.textContaining('Skipped today'), findsOneWidget);

      await tester.tap(find.byTooltip('Habit actions'));
      await tester.pumpAndSettle();
      expect(find.text('Skip today'), findsNothing);
      await tester.tap(find.text("Clear today's log"));
      await tester.pumpAndSettle();

      expect(repository.logs, isEmpty);
    });

    testWidgets('removing a habit asks first and keeps its logs', (
      tester,
    ) async {
      repository
        ..seed(_habit('a', name: 'Read'))
        ..seedLog(_log('a', DateTime(2026, 3, 9), HabitLogStatus.completed));
      await pumpHabitApp(tester, repository);

      await tester.tap(find.byTooltip('Habit actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Remove habit?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repository.habits['a']!.isActive, isTrue);

      await tester.tap(find.byTooltip('Habit actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();

      expect(repository.habits['a']!.isActive, isFalse);
      expect(repository.logs, hasLength(1));
      expect(find.text('No habits yet'), findsOneWidget);
    });

    testWidgets('the tab stays inside the shell with four tabs', (
      tester,
    ) async {
      await pumpHabitApp(tester, repository);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Habits'), findsOneWidget);
    });
  });

  group('Habit form', () {
    testWidgets('creates a habit, every weekday selected by default', (
      tester,
    ) async {
      await pumpHabitApp(tester, repository);

      await tester.tap(find.text('New habit'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'New habit'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(
        tester
            .widgetList<FilterChip>(find.byType(FilterChip))
            .every((chip) => chip.selected),
        isTrue,
      );

      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text('Name is required.'), findsOneWidget);
      expect(repository.habits, isEmpty);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        '  Read  ',
      );
      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));

      final saved = repository.habits.values.single;
      expect(saved.name, 'Read');
      expect(saved.weekdays, {1, 2, 3, 4, 5, 6, 7});
      expect(find.widgetWithText(AppBar, 'Habits'), findsOneWidget);
      expect(find.text('Read'), findsOneWidget);
    });

    testWidgets('needs at least one weekday', (tester) async {
      await pumpHabitApp(tester, repository, location: AppRoutes.newHabit);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Read',
      );

      for (final label in [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ]) {
        await _tapVisible(tester, find.widgetWithText(FilterChip, label));
      }
      expect(find.text('Choose at least one day of the week.'), findsOneWidget);

      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(repository.habits, isEmpty);

      await _tapVisible(tester, find.widgetWithText(FilterChip, 'Monday'));
      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));

      expect(repository.habits.values.single.weekdays, {1});
    });

    testWidgets('edits a habit and its weekdays', (tester) async {
      repository.seed(_habit('a', name: 'Read', weekdays: {1, 2}));
      await pumpHabitApp(
        tester,
        repository,
        location: AppRoutes.editHabit('a'),
      );

      expect(find.widgetWithText(AppBar, 'Edit habit'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Read'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Read more',
      );
      await _tapVisible(tester, find.widgetWithText(FilterChip, 'Wednesday'));
      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));

      expect(repository.habits['a']!.name, 'Read more');
      expect(repository.habits['a']!.weekdays, {1, 2, 3});
    });

    testWidgets('removing from the form keeps the habit data', (tester) async {
      repository.seed(_habit('a', name: 'Read'));
      await pumpHabitApp(
        tester,
        repository,
        location: AppRoutes.editHabit('a'),
      );

      await tester.tap(find.byTooltip('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();

      expect(repository.habits['a']!.isActive, isFalse);
      expect(repository.habits['a']!.name, 'Read');
      expect(find.text('No habits yet'), findsOneWidget);
    });

    testWidgets('shows a message for a habit that does not exist', (
      tester,
    ) async {
      await pumpHabitApp(
        tester,
        repository,
        location: AppRoutes.editHabit('missing'),
      );

      expect(find.text('Habit not found'), findsOneWidget);
    });

    testWidgets('a removed habit cannot be edited', (tester) async {
      repository.seed(_habit('a', name: 'Read', isActive: false));
      await pumpHabitApp(
        tester,
        repository,
        location: AppRoutes.editHabit('a'),
      );

      expect(find.text('This habit was removed.'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Save'), findsNothing);
    });
  });

  group('Habit detail', () {
    testWidgets('shows the week with scheduled days and their status', (
      tester,
    ) async {
      repository
        ..seed(_habit('a', name: 'Read', weekdays: {1, 2, 4}))
        ..seedLog(_log('a', DateTime(2026, 3, 9), HabitLogStatus.completed));

      await pumpHabitApp(
        tester,
        repository,
        location: AppRoutes.habitDetail('a'),
      );

      expect(find.widgetWithText(AppBar, 'Read'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Mar 9 – Mar 15'), findsOneWidget);
      expect(find.text('1 of 2 completed'), findsOneWidget);
      expect(find.text('Monday, Mar 9'), findsOneWidget);
      expect(find.text('Tuesday, Mar 10'), findsOneWidget);
      expect(find.text('Thursday, Mar 12'), findsOneWidget);
      expect(find.text('Wednesday, Mar 11'), findsNothing);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Not logged'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
    });

    testWidgets('logs a day from the menu', (tester) async {
      repository.seed(_habit('a', name: 'Read', weekdays: {1, 2}));
      await pumpHabitApp(
        tester,
        repository,
        location: AppRoutes.habitDetail('a'),
      );

      // Monday's menu is the first one.
      await tester.tap(find.byTooltip('Log actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark as skipped'));
      await tester.pumpAndSettle();

      expect(repository.logs.values.single.date, DateTime(2026, 3, 9));
      expect(repository.logs.values.single.status, HabitLogStatus.skipped);
      expect(find.text('Skipped'), findsOneWidget);
      expect(find.text('0 of 2 completed, 1 skipped'), findsOneWidget);

      await tester.tap(find.byTooltip('Log actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark as completed'));
      await tester.pumpAndSettle();

      expect(repository.logs, hasLength(1));
      expect(repository.logs.values.single.status, HabitLogStatus.completed);
      expect(find.text('1 of 2 completed'), findsOneWidget);

      await tester.tap(find.byTooltip('Log actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      expect(repository.logs, isEmpty);
    });

    testWidgets('future days and days before creation have no actions', (
      tester,
    ) async {
      repository.seed(_habit('a', name: 'Read', weekdays: {1, 2, 4}));
      await pumpHabitApp(
        tester,
        repository,
        location: AppRoutes.habitDetail('a'),
      );

      // Monday and Tuesday can be logged. Thursday is in the future.
      expect(find.byTooltip('Log actions'), findsNWidgets(2));

      await tester.tap(find.byTooltip('Previous week'));
      await tester.pumpAndSettle();

      expect(find.text('Mar 2 – Mar 8'), findsOneWidget);
      // Habit was created on Monday 2 March, so that week is still loggable.
      expect(find.byTooltip('Log actions'), findsNWidgets(3));

      await tester.tap(find.byTooltip('Previous week'));
      await tester.pumpAndSettle();

      expect(find.text('Before the habit was created'), findsNWidgets(3));
      expect(find.byTooltip('Log actions'), findsNothing);
    });

    testWidgets('week navigation shows that week\'s history', (tester) async {
      repository
        ..seed(_habit('a', name: 'Read', weekdays: {1}))
        ..seedLog(_log('a', DateTime(2026, 3, 2), HabitLogStatus.completed));
      await pumpHabitApp(
        tester,
        repository,
        location: AppRoutes.habitDetail('a'),
      );
      expect(find.text('Completed'), findsNothing);

      await tester.tap(find.byTooltip('Previous week'));
      await tester.pumpAndSettle();

      expect(find.text('Monday, Mar 2'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('1 of 1 completed'), findsOneWidget);

      await tester.tap(find.text('This week'));
      await tester.pumpAndSettle();
      expect(find.text('Mar 9 – Mar 15'), findsOneWidget);
    });

    testWidgets('opens from the list and goes to the edit screen', (
      tester,
    ) async {
      repository.seed(_habit('a', name: 'Read'));
      await pumpHabitApp(tester, repository);

      await tester.tap(find.text('Read'));
      await tester.pumpAndSettle();
      expect(find.text('Monday, Mar 9'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Edit habit'), findsOneWidget);
    });

    testWidgets('shows a message for a habit that does not exist', (
      tester,
    ) async {
      await pumpHabitApp(
        tester,
        repository,
        location: AppRoutes.habitDetail('missing'),
      );

      expect(find.text('Habit not found'), findsOneWidget);
    });

    testWidgets('does not treat "new" as a habit id', (tester) async {
      await pumpHabitApp(tester, repository, location: AppRoutes.newHabit);

      expect(find.widgetWithText(AppBar, 'New habit'), findsOneWidget);
    });
  });
}
