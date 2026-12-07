import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/time/clock_provider.dart';
import 'package:lifeos/features/reminders/domain/entities/reminder_planner.dart';
import 'package:lifeos/features/reminders/domain/entities/reminder_texts.dart';
import 'package:lifeos/features/reminders/presentation/providers/reminder_providers.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';
import 'package:lifeos/features/settings/presentation/providers/settings_providers.dart';
import 'package:lifeos/l10n/gen/app_localizations.dart';

import '../domain/fake_reminder_scheduler.dart';

final _created = DateTime.utc(2026, 1, 1);

// Tuesday 10 March 2026, 09:00 local.
final _now = DateTime(2026, 3, 10, 9);

ScheduleEntry _weekly(String id, int offset) => ScheduleEntry(
  id: id,
  title: 'Football',
  kind: ScheduleKind.recurring,
  weekday: 1,
  startMinuteOfDay: 18 * 60,
  endMinuteOfDay: 18 * 60 + 30,
  reminderOffsetMinutes: offset,
  createdAt: _created,
  updatedAt: _created,
);

final _allReviews = AppSettings.defaults.copyWith(
  wrapUpReminderMinute: 21 * 60,
  weeklyReviewReminderMinute: 19 * 60,
  rollingReviewReminderMinute: 20 * 60,
);

ReminderTexts _texts(String code) =>
    reminderTextsFor(lookupAppLocalizations(Locale(code)));

void main() {
  group('Vietnamese texts', () {
    test('event reminders use the Vietnamese body', () {
      final plan = planReminders(
        entries: [_weekly('now', 0), _weekly('soon', 15)],
        settings: AppSettings.defaults,
        now: _now,
        texts: _texts('vi'),
      );
      expect(plan.map((r) => r.body), [
        'Bắt đầu ngay bây giờ (18:00)',
        'Bắt đầu sau 15 phút (18:00)',
      ]);
      expect(plan.first.title, 'Football');
    });

    test('hidden titles use the Vietnamese hidden title', () {
      final plan = planReminders(
        entries: [_weekly('a', 10)],
        settings: AppSettings.defaults.copyWith(hideNotificationText: true),
        now: _now,
        texts: _texts('vi'),
      );
      expect(plan.single.title, 'Nhắc nhở từ LifeOS');
    });

    test('review reminders use the Vietnamese titles and bodies', () {
      final plan = planReminders(
        entries: const [],
        settings: _allReviews,
        now: _now,
        texts: _texts('vi'),
      );
      final byTitle = {for (final r in plan) r.title: r.body};
      expect(byTitle['Tổng kết ngày'], isNotEmpty);
      expect(
        byTitle['Tổng kết tuần'],
        'Nhìn lại tuần qua và lên kế hoạch cho tuần tới.',
      );
      expect(
        byTitle['Tổng kết nhanh'],
        'Nhìn nhanh ${_allReviews.rollingReviewDays} ngày vừa qua.',
      );
    });

    test('the English ARB texts equal ReminderTexts.english', () {
      final settings = _allReviews.copyWith(hideNotificationText: true);
      List<Object> plan(ReminderTexts texts) => planReminders(
        entries: [_weekly('now', 0), _weekly('soon', 15)],
        settings: settings,
        now: _now,
        texts: texts,
      );
      expect(plan(_texts('en')), plan(ReminderTexts.english));
      expect(
        reminderLabelsFor(lookupAppLocalizations(const Locale('en'))),
        ReminderLabels.english,
      );
    });
  });

  test('changing the language schedules a new plan and labels', () async {
    final scheduler = FakeReminderScheduler();
    final language = StateProvider<String>((ref) => 'en');
    final container = ProviderContainer(
      overrides: [
        reminderSchedulerProvider.overrideWithValue(scheduler),
        clockProvider.overrideWithValue(() => _now),
        activeScheduleEntriesProvider.overrideWith(
          (ref) => Stream.value([_weekly('a', 15)]),
        ),
        settingsProvider.overrideWith((ref) => Stream.value(_allReviews)),
        effectiveLanguageCodeProvider.overrideWith(
          (ref) => ref.watch(language),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(reminderSyncProvider, (_, _) {});

    await container.read(activeScheduleEntriesProvider.future);
    await container.read(settingsProvider.future);
    await pumpEventQueue();
    expect(scheduler.plans, hasLength(1));
    expect(scheduler.plans.last.first.body, 'Starts in 15 minutes (18:00)');

    container.read(language.notifier).state = 'vi';
    await pumpEventQueue();
    expect(scheduler.plans, hasLength(2));
    expect(scheduler.plans.last.first.body, 'Bắt đầu sau 15 phút (18:00)');
    expect(scheduler.labelsUsed.last.skip, 'Bỏ qua');

    // The same language again does not schedule again.
    container.read(language.notifier).state = 'vi';
    await pumpEventQueue();
    expect(scheduler.plans, hasLength(2));
  });
}
