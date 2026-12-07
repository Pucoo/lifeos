import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_day.dart';
import '../../../../shared/providers/action_notifier.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../data/datasources/daily_review_local_datasource.dart';
import '../../data/repositories/daily_review_repository_impl.dart';
import '../../domain/entities/daily_note.dart';
import '../../domain/entities/rolling_summary.dart';
import '../../domain/repositories/daily_review_repository.dart';
import '../../domain/usecases/daily_wrap_up.dart';
import 'review_providers.dart';

/// The daily review repository. Widget tests override this provider.
final dailyReviewRepositoryProvider = Provider<DailyReviewRepository>(
  (ref) => DailyReviewRepositoryImpl(
    DailyReviewLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
);

/// The Daily Wrap-up note of a local day (null when none).
final dailyNoteProvider = StreamProvider.autoDispose
    .family<DailyNote?, DateTime>(
      (ref, date) => ref.watch(dailyReviewRepositoryProvider).watchNote(date),
    );

/// The priority task ids of a local day, in order.
final priorityTaskIdsProvider = StreamProvider.autoDispose
    .family<List<String>, DateTime>(
      (ref, date) =>
          ref.watch(dailyReviewRepositoryProvider).watchPriorityTaskIds(date),
    );

/// The priority tasks of a local day, in order. Archived tasks are left
/// out (they are read-only and hidden from normal lists).
final priorityTasksProvider = Provider.autoDispose
    .family<AsyncValue<List<Task>>, DateTime>((ref, date) {
      final ids = ref.watch(priorityTaskIdsProvider(date));
      final tasks = ref.watch(tasksProvider(null));
      for (final value in <AsyncValue<Object?>>[ids, tasks]) {
        if (value.hasError) {
          return AsyncError(value.error!, value.stackTrace ?? StackTrace.empty);
        }
      }
      if (!ids.hasValue || !tasks.hasValue) return const AsyncLoading();
      final byId = {for (final task in tasks.requireValue) task.id: task};
      return AsyncData([for (final id in ids.requireValue) ?byId[id]]);
    });

/// The Rolling Review ending today, over the period set in Settings.
final rollingSummaryProvider = Provider.autoDispose<AsyncValue<RollingSummary>>(
  (ref) {
    final today = localDateOnly(ref.watch(clockProvider)());
    final settings = ref.watch(settingsProvider);
    if (settings.hasError) {
      return AsyncError(
        settings.error!,
        settings.stackTrace ?? StackTrace.empty,
      );
    }
    final days = settings.valueOrNull?.rollingReviewDays;
    if (days == null) return const AsyncLoading();
    final period = rollingPeriod(today, days);

    final completed = ref.watch(
      tasksCompletedInPeriodProvider((first: period.first, days: days)),
    );
    final tasks = ref.watch(tasksProvider(null));
    final habits = ref.watch(habitsProvider);
    final logs = ref.watch(habitLogsProvider(period));
    for (final value in <AsyncValue<Object?>>[completed, tasks, habits, logs]) {
      if (value.hasError) {
        return AsyncError(value.error!, value.stackTrace ?? StackTrace.empty);
      }
    }
    if (!completed.hasValue ||
        !tasks.hasValue ||
        !habits.hasValue ||
        !logs.hasValue) {
      return const AsyncLoading();
    }
    return AsyncData(
      calculateRollingSummary(
        days: days,
        today: today,
        completedInPeriod: completed.requireValue,
        activeTasks: tasks.requireValue,
        habits: habits.requireValue,
        logs: logs.requireValue,
      ),
    );
  },
);

/// Tasks completed in `days` local days from `first`.
final tasksCompletedInPeriodProvider = StreamProvider.autoDispose
    .family<List<Task>, ({DateTime first, int days})>(
      (ref, period) => ref
          .watch(taskRepositoryProvider)
          .watchTasksCompletedIn(LocalDayRange.days(period.first, period.days)),
    );

final dailyReviewActionsProvider =
    AsyncNotifierProvider<DailyReviewActions, void>(DailyReviewActions.new);

/// User actions of the Daily Wrap-up. Each returns null on success or the
/// [Failure] to show.
class DailyReviewActions extends ActionNotifier {
  Future<Failure?> saveNote(DateTime date, String? note) => run(
    () => SaveDailyNote(
      ref.read(dailyReviewRepositoryProvider),
      ref.read(clockProvider),
      ref.read(reviewIdGeneratorProvider),
    )(date, note),
  );

  Future<Failure?> setPriorities(DateTime date, List<String> taskIds) => run(
    () => SetDailyPriorities(ref.read(dailyReviewRepositoryProvider))(
      date,
      taskIds,
    ),
  );
}
