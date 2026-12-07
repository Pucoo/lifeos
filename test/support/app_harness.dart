import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/time/clock_provider.dart';
import 'package:lifeos/features/habits/domain/repositories/habit_repository.dart';
import 'package:lifeos/features/habits/presentation/providers/habit_providers.dart';
import 'package:lifeos/features/review/domain/repositories/review_repository.dart';
import 'package:lifeos/features/review/presentation/providers/review_providers.dart';
import 'package:lifeos/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:lifeos/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:lifeos/features/tasks/domain/repositories/task_repository.dart';
import 'package:lifeos/features/tasks/presentation/providers/task_providers.dart';

import '../features/habits/domain/fake_habit_repository.dart';
import '../features/review/domain/fake_review_repository.dart';
import '../features/schedule/domain/fake_schedule_repository.dart';
import '../features/tasks/domain/fake_task_repository.dart';

/// Fixed "now" for widget tests: Tuesday 10 March 2026, 09:00 local.
final harnessNow = DateTime(2026, 3, 10, 9);

/// Pumps the whole app with in-memory repositories instead of the database
/// and a fixed clock, then opens [location].
///
/// Every repository defaults to an empty fake, because the Today screen
/// reads tasks, schedule and habits. The router is a single app-wide
/// instance, so every test sets its start location explicitly.
Future<void> pumpLifeOsApp(
  WidgetTester tester, {
  TaskRepository? tasks,
  ScheduleRepository? schedule,
  HabitRepository? habits,
  ReviewRepository? review,
  String location = AppRoutes.today,
  bool settle = true,
  DateTime? now,
}) async {
  final clock = now ?? harnessNow;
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
