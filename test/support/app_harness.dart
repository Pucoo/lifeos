import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/time/clock_provider.dart';
import 'package:lifeos/features/capture/domain/repositories/capture_repository.dart';
import 'package:lifeos/features/capture/presentation/providers/capture_providers.dart';
import 'package:lifeos/features/habits/domain/repositories/habit_repository.dart';
import 'package:lifeos/features/habits/presentation/providers/habit_providers.dart';
import 'package:lifeos/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:lifeos/features/reminders/presentation/providers/reminder_providers.dart';
import 'package:lifeos/features/review/domain/repositories/daily_review_repository.dart';
import 'package:lifeos/features/review/domain/repositories/review_repository.dart';
import 'package:lifeos/features/review/presentation/providers/daily_providers.dart';
import 'package:lifeos/features/review/presentation/providers/review_providers.dart';
import 'package:lifeos/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:lifeos/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:lifeos/features/settings/domain/repositories/settings_repository.dart';
import 'package:lifeos/features/settings/presentation/providers/settings_providers.dart';
import 'package:lifeos/features/tasks/domain/repositories/task_repository.dart';
import 'package:lifeos/features/tasks/presentation/providers/task_providers.dart';

import '../features/capture/domain/fake_capture_repository.dart';
import '../features/habits/domain/fake_habit_repository.dart';
import '../features/reminders/domain/fake_reminder_scheduler.dart';
import '../features/review/domain/fake_daily_review_repository.dart';
import '../features/review/domain/fake_review_repository.dart';
import '../features/schedule/domain/fake_schedule_repository.dart';
import '../features/settings/domain/fake_settings_repository.dart';
import '../features/tasks/domain/fake_task_repository.dart';

/// Fixed "now" for widget tests: Tuesday 10 March 2026, 09:00 local.
final harnessNow = DateTime(2026, 3, 10, 9);

/// Pumps the whole app with in-memory repositories instead of the database,
/// a fake notification scheduler and a fixed clock, then opens [location].
///
/// Every repository defaults to an empty fake, because the Today screen
/// reads most features. The router is a single app-wide instance, so every
/// test sets its start location explicitly.
Future<void> pumpLifeOsApp(
  WidgetTester tester, {
  TaskRepository? tasks,
  ScheduleRepository? schedule,
  HabitRepository? habits,
  ReviewRepository? review,
  SettingsRepository? settings,
  CaptureRepository? captures,
  DailyReviewRepository? daily,
  ReminderScheduler? reminders,
  String location = AppRoutes.today,
  bool settle = true,
  DateTime? now,
}) async {
  final clock = now ?? harnessNow;
  await initializeDateFormatting();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        taskRepositoryProvider.overrideWithValue(tasks ?? FakeTaskRepository()),
        scheduleRepositoryProvider.overrideWithValue(
          schedule ?? FakeScheduleRepository(),
        ),
        habitRepositoryProvider.overrideWithValue(
          habits ?? FakeHabitRepository(),
        ),
        reviewRepositoryProvider.overrideWithValue(
          review ?? FakeReviewRepository(),
        ),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? FakeSettingsRepository(),
        ),
        captureRepositoryProvider.overrideWithValue(
          captures ?? FakeCaptureRepository(),
        ),
        dailyReviewRepositoryProvider.overrideWithValue(
          daily ?? FakeDailyReviewRepository(),
        ),
        reminderSchedulerProvider.overrideWithValue(
          reminders ?? FakeReminderScheduler(),
        ),
        clockProvider.overrideWithValue(() => clock),
      ],
      child: const LifeOsApp(),
    ),
  );
  appRouter.go(location);
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
}
