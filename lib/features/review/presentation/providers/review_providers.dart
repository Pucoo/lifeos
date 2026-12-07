import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_date_range.dart';
import '../../../../core/time/local_day.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/usecases/read_tasks.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../data/datasources/review_local_datasource.dart';
import '../../data/repositories/review_repository_impl.dart';
import '../../domain/entities/weekly_review.dart';
import '../../domain/entities/weekly_statistics.dart';
import '../../domain/repositories/review_repository.dart';
import '../../domain/usecases/weekly_notes.dart';

/// The review repository. Widget tests override this provider.
final reviewRepositoryProvider = Provider<ReviewRepository>(
  (ref) => ReviewRepositoryImpl(
    ReviewLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
);

const _uuid = Uuid();

final reviewIdGeneratorProvider = Provider<ReviewIdGenerator>(
  (ref) => _uuid.v4,
);

final saveWeeklyNotesProvider = Provider(
  (ref) => SaveWeeklyNotes(
    ref.watch(reviewRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(reviewIdGeneratorProvider),
  ),
);

/// The saved review of a week (null when none), by the week's Monday.
final weeklyReviewProvider = StreamProvider.autoDispose
    .family<WeeklyReview?, DateTime>(
      (ref, weekStart) =>
          WatchWeeklyReview(ref.watch(reviewRepositoryProvider))(weekStart),
    );

/// Tasks completed in a week, by the week's Monday.
final completedTasksProvider = StreamProvider.autoDispose
    .family<List<Task>, DateTime>(
      (ref, weekStart) =>
          WatchCompletedTasks(ref.watch(taskRepositoryProvider))(weekStart),
    );

/// Statistics of a week, built from the task and habit streams (no data is
/// duplicated, design.md section 14.2). Loading until all three have a value
/// and an error as soon as one fails.
final weeklyStatisticsProvider = Provider.autoDispose
    .family<AsyncValue<WeeklyStatistics>, DateTime>((ref, weekStart) {
      final today = localDateOnly(ref.watch(clockProvider)());
      final tasks = ref.watch(completedTasksProvider(weekStart));
      final habits = ref.watch(habitsProvider);
      final logs = ref.watch(habitLogsProvider(LocalDateRange.week(weekStart)));

      for (final value in <AsyncValue<Object?>>[tasks, habits, logs]) {
        if (value.hasError) {
          return AsyncError(value.error!, value.stackTrace ?? StackTrace.empty);
        }
      }
      if (!tasks.hasValue || !habits.hasValue || !logs.hasValue) {
        return const AsyncLoading();
      }
      return AsyncData(
        calculateWeeklyStatistics(
          completedTasks: tasks.requireValue,
          habits: habits.requireValue,
          logs: logs.requireValue,
          weekStart: weekStart,
          today: today,
        ),
      );
    });
