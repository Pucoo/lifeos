import '../../../../core/time/local_day.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/domain/entities/habit_log.dart';
import '../../../habits/domain/entities/habit_rules.dart';
import '../../../tasks/domain/entities/task.dart';

/// Today's progress across tasks and habits (requirement 1.5,
/// design.md section 13.2).
class TodayProgress {
  const TodayProgress({required this.completed, required this.total});

  /// Tasks done plus habits completed today.
  final int completed;

  /// Tasks due today plus habits to do today, not counting skipped habits.
  final int total;

  /// `completed / total`, or null when nothing is planned for today.
  double? get ratio => total == 0 ? null : completed / total;

  @override
  bool operator ==(Object other) =>
      other is TodayProgress &&
      other.completed == completed &&
      other.total == total;

  @override
  int get hashCode => Object.hash(completed, total);

  @override
  String toString() => 'TodayProgress(completed: $completed, total: $total)';
}

/// Calculates [TodayProgress] for the local day of [today].
///
/// - Every non-archived task in [tasksDueToday] counts; it is completed when
///   its status is done.
/// - Every habit in [habits] that can be logged today counts. It is
///   completed when today's log is completed. A habit skipped today is left
///   out of both numbers, so a conscious skip is not shown as unfinished.
/// - Logs of other days and of other habits are ignored.
TodayProgress calculateTodayProgress({
  required Iterable<Task> tasksDueToday,
  required Iterable<Habit> habits,
  required Iterable<HabitLog> logs,
  required DateTime today,
}) {
  final day = localDateOnly(today);
  var completed = 0;
  var total = 0;

  for (final task in tasksDueToday) {
    if (task.status == TaskStatus.archived) continue;
    total++;
    if (task.status == TaskStatus.done) completed++;
  }

  final statusByHabit = <String, HabitLogStatus>{
    for (final log in logs)
      if (localDateOnly(log.date) == day) log.habitId: log.status,
  };
  for (final habit in habits) {
    if (!canLogHabitOn(habit, day, day)) continue;
    switch (statusByHabit[habit.id]) {
      case HabitLogStatus.skipped:
        break;
      case HabitLogStatus.completed:
        total++;
        completed++;
      case null:
        total++;
    }
  }

  return TodayProgress(completed: completed, total: total);
}
