import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_date_range.dart';
import '../../../../core/time/local_day.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../domain/entities/today_progress.dart';

/// Today's progress, built from the task, habit and habit log streams that
/// the Today sections already watch (no data is duplicated, design.md
/// section 8). It is loading until all three have a value, and an error as
/// soon as one of them has one.
final todayProgressProvider = Provider.autoDispose<AsyncValue<TodayProgress>>((
  ref,
) {
  final today = localDateOnly(ref.watch(clockProvider)());
  final tasks = ref.watch(tasksDueTodayProvider);
  final habits = ref.watch(habitsProvider);
  // The Habits list watches the same week range, so the stream is shared.
  final logs = ref.watch(
    habitLogsProvider(LocalDateRange.week(localWeekStart(today))),
  );

  for (final value in <AsyncValue<Object?>>[tasks, habits, logs]) {
    if (value.hasError) {
      return AsyncError(value.error!, value.stackTrace ?? StackTrace.empty);
    }
  }
  if (!tasks.hasValue || !habits.hasValue || !logs.hasValue) {
    return const AsyncLoading();
  }
  return AsyncData(
    calculateTodayProgress(
      tasksDueToday: tasks.requireValue,
      habits: habits.requireValue,
      logs: logs.requireValue,
      today: today,
    ),
  );
});
