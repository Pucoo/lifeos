import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/reminders/domain/entities/planned_reminder.dart';
import 'package:lifeos/features/reminders/domain/entities/reminder_planner.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';

final _created = DateTime.utc(2026, 1, 1);

ScheduleEntry _weekly(
  String id,
  int weekday,
  int start, {
  int? offset,
  bool active = true,
  String title = 'Event',
}) => ScheduleEntry(
  id: id,
  title: title,
  kind: ScheduleKind.recurring,
  weekday: weekday,
  startMinuteOfDay: start,
  endMinuteOfDay: start + 30 > 1439 ? 1439 : start + 30,
  reminderOffsetMinutes: offset,
  isActive: active,
  createdAt: _created,
  updatedAt: _created,
);

ScheduleEntry _once(String id, DateTime date, int start, {int? offset}) =>
    ScheduleEntry(
      id: id,
      title: 'Dentist',
      kind: ScheduleKind.oneTime,
      date: date,
      startMinuteOfDay: start,
      endMinuteOfDay: start + 30,
      reminderOffsetMinutes: offset,
      createdAt: _created,
      updatedAt: _created,
    );

// Tuesday 10 March 2026, 09:00 local.
final _now = DateTime(2026, 3, 10, 9);

void main() {
  group('event reminders', () {
    test('only active entries with a reminder are planned', () {
      final plan = planReminders(
        entries: [
          _weekly('a', 1, 18 * 60, offset: 10),
          _weekly('b', 1, 18 * 60),
          _weekly('c', 1, 18 * 60, offset: 0, active: false),
        ],
        settings: AppSettings.defaults,
        now: _now,
      );
      expect(plan, hasLength(1));
      expect(plan.single.id, reminderId('entry|a'));
    });

    test('recurring entries repeat weekly at start minus offset', () {
      final plan = planReminders(
        entries: [
          _weekly('football', 1, 18 * 60, offset: 15, title: 'Football'),
        ],
        settings: AppSettings.defaults,
        now: _now,
      );
      final reminder = plan.single;
      expect(reminder.repeat, ReminderRepeat.weekly);
      expect(reminder.weekday, 1);
      expect(reminder.minuteOfDay, 17 * 60 + 45);
      expect(reminder.title, 'Football');
      expect(reminder.body, 'Starts in 15 minutes (18:00)');
    });

    test('each day uses that day\'s own time', () {
      final plan = planReminders(
        entries: [
          _weekly('mon', 1, 20 * 60 + 15, offset: 0),
          _weekly('tue', 2, 19 * 60, offset: 0),
        ],
        settings: AppSettings.defaults,
        now: _now,
      );
      expect(
        {for (final r in plan) r.weekday: r.minuteOfDay},
        {1: 20 * 60 + 15, 2: 19 * 60},
      );
    });

    test('an offset before midnight moves to the previous weekday', () {
      final quietOff = AppSettings.defaults.copyWith(
        quietHoursStartMinute: 0,
        quietHoursEndMinute: 0,
      );
      final plan = planReminders(
        entries: [_weekly('early', 1, 5, offset: 10)],
        settings: quietOff,
        now: _now,
      );
      expect(plan.single.weekday, 7);
      expect(plan.single.minuteOfDay, 1435);
    });

    test('reminders inside quiet hours are left out', () {
      final plan = planReminders(
        entries: [
          _weekly('late', 1, 23 * 60 + 30, offset: 0),
          _weekly('early', 1, 5 * 60 + 30, offset: 0),
          _weekly('ok', 1, 6 * 60 + 30, offset: 0),
        ],
        settings: AppSettings.defaults,
        now: _now,
      );
      expect(plan.map((r) => r.id), [reminderId('entry|ok')]);
    });

    test('one-time entries are planned once, only in the future', () {
      final plan = planReminders(
        entries: [
          _once('past', DateTime(2026, 3, 9), 10 * 60, offset: 0),
          _once('earlier-today', DateTime(2026, 3, 10), 8 * 60, offset: 0),
          _once('later-today', DateTime(2026, 3, 10), 10 * 60, offset: 5),
          _once('next-week', DateTime(2026, 3, 17), 10 * 60, offset: 0),
        ],
        settings: AppSettings.defaults,
        now: _now,
      );
      expect(plan.map((r) => r.id), [
        reminderId('entry|later-today'),
        reminderId('entry|next-week'),
      ]);
      expect(plan.first.repeat, ReminderRepeat.once);
      expect(plan.first.date, DateTime(2026, 3, 10));
      expect(plan.first.minuteOfDay, 9 * 60 + 55);
    });

    test('hidden notification text replaces the title', () {
      final plan = planReminders(
        entries: [_weekly('a', 1, 18 * 60, offset: 0, title: 'Therapy')],
        settings: AppSettings.defaults.copyWith(hideNotificationText: true),
        now: _now,
      );
      expect(plan.single.title, hiddenReminderTitle);
    });

    test('planning twice gives the same ids', () {
      List<int> ids() => planReminders(
        entries: [_weekly('a', 1, 18 * 60, offset: 0)],
        settings: AppSettings.defaults,
        now: _now,
      ).map((r) => r.id).toList();
      expect(ids(), ids());
    });
  });

  group('review reminders', () {
    test('are off by default', () {
      expect(
        planReminders(entries: [], settings: AppSettings.defaults, now: _now),
        isEmpty,
      );
    });

    test('wrap-up is daily and weekly review is on Sunday', () {
      final plan = planReminders(
        entries: [],
        settings: AppSettings.defaults.copyWith(
          wrapUpReminderMinute: 22 * 60,
          weeklyReviewReminderMinute: 19 * 60 + 15,
        ),
        now: _now,
      );
      final wrapUp = plan.singleWhere((r) => r.title == 'Daily wrap-up');
      expect(wrapUp.repeat, ReminderRepeat.daily);
      expect(wrapUp.minuteOfDay, 22 * 60);
      final weekly = plan.singleWhere((r) => r.title == 'Weekly review');
      expect(weekly.repeat, ReminderRepeat.weekly);
      expect(weekly.weekday, DateTime.sunday);
    });

    test('a review reminder in quiet hours is left out', () {
      final plan = planReminders(
        entries: [],
        settings: AppSettings.defaults.copyWith(wrapUpReminderMinute: 23 * 60),
        now: _now,
      );
      expect(plan, isEmpty);
    });

    test('rolling review reminders follow a stable cadence', () {
      final settings = AppSettings.defaults.copyWith(
        rollingReviewReminderMinute: 20 * 60,
        rollingReviewDays: 3,
      );
      final plan = planReminders(entries: [], settings: settings, now: _now);
      expect(plan, hasLength(rollingReviewRemindersAhead));
      final dates = plan.map((r) => r.date!).toList();
      for (var i = 1; i < dates.length; i++) {
        expect(dates[i].difference(dates[i - 1]).inDays, 3);
      }
      expect(dates.first.isBefore(DateTime(2026, 3, 13)), isTrue);

      // A day later the same dates are still on the plan.
      final later = planReminders(
        entries: [],
        settings: settings,
        now: _now.add(const Duration(days: 1)),
      ).map((r) => r.date!).toSet();
      expect(later.intersection(dates.toSet()), isNotEmpty);
    });
  });
}
