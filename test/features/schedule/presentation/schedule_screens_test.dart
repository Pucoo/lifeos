import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';

import '../domain/fake_schedule_repository.dart';
import 'schedule_test_app.dart';

ScheduleEntry _recurring(
  String id, {
  String? title,
  String? description,
  int weekday = DateTime.tuesday,
  int start = 540,
  int end = 600,
  bool isActive = true,
}) => ScheduleEntry(
  id: id,
  title: title ?? 'Entry $id',
  description: description,
  kind: ScheduleKind.recurring,
  weekday: weekday,
  startMinuteOfDay: start,
  endMinuteOfDay: end,
  isActive: isActive,
  createdAt: DateTime.utc(2026, 3, 1),
  updatedAt: DateTime.utc(2026, 3, 1),
);

ScheduleEntry _oneTime(String id, {String? title, required DateTime date}) =>
    ScheduleEntry(
      id: id,
      title: title ?? 'Entry $id',
      kind: ScheduleKind.oneTime,
      date: date,
      startMinuteOfDay: 840,
      endMinuteOfDay: 900,
      createdAt: DateTime.utc(2026, 3, 1),
      updatedAt: DateTime.utc(2026, 3, 1),
    );

/// A fake whose weekly stream can be replaced, for loading and error
/// states.
class _ScriptedRepository extends FakeScheduleRepository {
  Stream<List<ScheduleEntry>> Function()? watchOverride;

  @override
  Stream<List<ScheduleEntry>> watchWeeklySchedule(DateTime weekStart) =>
      watchOverride?.call() ?? super.watchWeeklySchedule(weekStart);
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

  group('Weekly schedule screen', () {
    testWidgets('shows a loading state', (tester) async {
      final pending = StreamController<List<ScheduleEntry>>();
      addTearDown(pending.close);
      repository.watchOverride = () => pending.stream;

      await pumpScheduleApp(tester, repository, settle: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows an error state with retry', (tester) async {
      repository
        ..seed(_recurring('a', title: 'Recovered'))
        ..watchOverride = () =>
            Stream.error(const DatabaseFailure('Could not load the schedule.'));

      await pumpScheduleApp(tester, repository);

      expect(find.text('Could not load the schedule.'), findsOneWidget);

      repository.watchOverride = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Recovered'), findsOneWidget);
    });

    testWidgets('unexpected errors show a generic message', (tester) async {
      repository.watchOverride = () => Stream.error(StateError('bug'));

      await pumpScheduleApp(tester, repository);

      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('bug'), findsNothing);
    });

    testWidgets('shows an empty state', (tester) async {
      await pumpScheduleApp(tester, repository);

      expect(find.text('No events this week'), findsOneWidget);
    });

    testWidgets('shows the week with events per day in time order', (
      tester,
    ) async {
      repository
        ..seed(
          _recurring(
            'late',
            title: 'Evening study',
            start: 1080,
            end: 1140,
            description: 'Flutter',
          ),
        )
        ..seed(_recurring('early', title: 'Standup'))
        ..seed(_oneTime('once', title: 'Dentist', date: DateTime(2026, 3, 12)))
        ..seed(_recurring('gone', title: 'Old class', isActive: false));

      await pumpScheduleApp(tester, repository);

      expect(find.text('Mar 9 – Mar 15'), findsOneWidget);
      expect(find.text('Tuesday, Mar 10 (today)'), findsOneWidget);
      expect(find.text('Thursday, Mar 12'), findsOneWidget);
      expect(find.text('Standup'), findsOneWidget);
      expect(find.text('Dentist'), findsOneWidget);
      expect(find.text('Old class'), findsNothing);
      expect(find.text('9:00 AM – 10:00 AM'), findsOneWidget);
      expect(find.textContaining('6:00 PM – 7:00 PM'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Standup')).dy,
        lessThan(tester.getTopLeft(find.text('Evening study')).dy),
      );
      expect(find.text('No events'), findsWidgets);
    });

    testWidgets('week navigation changes the one-time events shown', (
      tester,
    ) async {
      repository
        ..seed(_recurring('a', title: 'Standup'))
        ..seed(_oneTime('once', title: 'Dentist', date: DateTime(2026, 3, 12)));
      await pumpScheduleApp(tester, repository);
      expect(find.text('This week'), findsNothing);

      await tester.tap(find.byTooltip('Next week'));
      await tester.pumpAndSettle();

      expect(find.text('Mar 16 – Mar 22'), findsOneWidget);
      expect(find.text('Standup'), findsOneWidget);
      expect(find.text('Dentist'), findsNothing);

      await tester.tap(find.text('This week'));
      await tester.pumpAndSettle();

      expect(find.text('Mar 9 – Mar 15'), findsOneWidget);
      expect(find.text('Dentist'), findsOneWidget);

      await tester.tap(find.byTooltip('Previous week'));
      await tester.pumpAndSettle();

      expect(find.text('Mar 2 – Mar 8'), findsOneWidget);
      expect(find.text('Dentist'), findsNothing);
    });
  });

  group('Schedule form', () {
    testWidgets('creates a weekly event after validating the title', (
      tester,
    ) async {
      await pumpScheduleApp(tester, repository);

      await tester.tap(find.text('New event'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'New event'), findsOneWidget);
      // The form is outside the tab shell.
      expect(find.byType(NavigationBar), findsNothing);

      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text('Title is required.'), findsOneWidget);
      expect(repository.entries, isEmpty);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        '  Standup  ',
      );
      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));

      expect(repository.entries, hasLength(1));
      final saved = repository.entries.values.single;
      expect(saved.title, 'Standup');
      expect(saved.kind, ScheduleKind.recurring);
      expect(saved.weekday, DateTime.tuesday);
      expect(saved.startMinuteOfDay, 540);
      expect(saved.endMinuteOfDay, 600);
      // Back on the weekly screen, with the new event shown.
      expect(find.widgetWithText(AppBar, 'Schedule'), findsOneWidget);
      expect(find.text('Standup'), findsOneWidget);
    });

    testWidgets('creates a one-time event on the chosen date', (tester) async {
      await pumpScheduleApp(
        tester,
        repository,
        location: AppRoutes.newSchedule,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Dentist',
      );
      await _tapVisible(tester, find.text('One-time'));
      expect(find.text('Tuesday, March 10, 2026'), findsOneWidget);
      expect(find.text('Repeats every'), findsNothing);

      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));

      final saved = repository.entries.values.single;
      expect(saved.kind, ScheduleKind.oneTime);
      expect(saved.date, DateTime(2026, 3, 10));
      expect(saved.weekday, isNull);
    });

    testWidgets('does not save when end time is not after start time', (
      tester,
    ) async {
      repository.seed(_recurring('a', title: 'Standup', start: 600, end: 600));
      await pumpScheduleApp(
        tester,
        repository,
        location: AppRoutes.editSchedule('a'),
      );

      expect(
        find.text('End time must be later than start time.'),
        findsOneWidget,
      );

      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));

      expect(repository.entries['a']!.endMinuteOfDay, 600);
      expect(find.widgetWithText(AppBar, 'Edit event'), findsOneWidget);
    });

    testWidgets('edits an event from the list', (tester) async {
      repository.seed(_recurring('a', title: 'Standup'));
      await pumpScheduleApp(tester, repository);

      await tester.tap(find.text('Standup'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Edit event'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Standup'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Daily sync',
      );
      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));

      expect(repository.entries['a']!.title, 'Daily sync');
      expect(find.text('Daily sync'), findsOneWidget);
    });

    testWidgets('removing an event asks first and keeps the data', (
      tester,
    ) async {
      repository.seed(_recurring('a', title: 'Standup'));
      await pumpScheduleApp(
        tester,
        repository,
        location: AppRoutes.editSchedule('a'),
      );

      await tester.tap(find.byTooltip('Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Remove event?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repository.entries['a']!.isActive, isTrue);

      await tester.tap(find.byTooltip('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();

      expect(repository.entries['a']!.isActive, isFalse);
      expect(repository.entries['a']!.title, 'Standup');
      expect(find.text('Standup'), findsNothing);
      expect(find.text('No events this week'), findsOneWidget);
    });

    testWidgets('shows a message for an event that does not exist', (
      tester,
    ) async {
      await pumpScheduleApp(
        tester,
        repository,
        location: AppRoutes.editSchedule('missing'),
      );

      expect(find.text('Event not found'), findsOneWidget);
    });

    testWidgets('a removed event cannot be edited', (tester) async {
      repository.seed(_recurring('a', title: 'Standup', isActive: false));
      await pumpScheduleApp(
        tester,
        repository,
        location: AppRoutes.editSchedule('a'),
      );

      expect(
        find.text('This event was removed from your schedule.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Save'), findsNothing);
    });
  });
}
