import '../../../../core/time/local_day.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/domain/entities/habit_log.dart';
import '../../../habits/domain/entities/habit_rules.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/entities/task_rules.dart';

/// One habit's completion in the reviewed week.
class HabitWeekSummary {
  const HabitWeekSummary({required this.habit, required this.completion});

  final Habit habit;
  final HabitCompletion completion;
}

/// Statistics of one week (requirements 5.1 and 5.2, design.md 14.2).
class WeeklyStatistics {
  const WeeklyStatistics({
    required this.weekStart,
    required this.completedTasks,
    required this.habits,
  });

  /// The Monday of the week, as a local date at local midnight.
  final DateTime weekStart;

  /// Tasks completed in the week, in completion order.
  final List<Task> completedTasks;

  /// Habits scheduled at least once in the counted days, ordered by name.
  final List<HabitWeekSummary> habits;

  int get completedTaskCount => completedTasks.length;

  /// All habits together.
  HabitCompletion get habitTotals => HabitCompletion(
    scheduled: habits.fold(0, (sum, h) => sum + h.completion.scheduled),
    completed: habits.fold(0, (sum, h) => sum + h.completion.completed),
    skipped: habits.fold(0, (sum, h) => sum + h.completion.skipped),
  );
}

/// Calculates [WeeklyStatistics] for the local week that contains
/// [weekStart].
///
/// - A task counts when its completion time is set, and it is done or
///   archived (design.md section 6.3). The repository already limits
///   [completedTasks] to the week, so the week is not checked again here.
///   Tasks with no completion time are never counted.
/// - Habit completion uses `calculateHabitCompletion`: days up to today,
///   from the habit's start date. A past week counts all seven days, a
///   future week counts none. Only active habits are given, so a removed
///   habit does not appear in the review.
WeeklyStatistics calculateWeeklyStatistics({
  required Iterable<Task> completedTasks,
  required Iterable<Habit> habits,
  required Iterable<HabitLog> logs,
  required DateTime weekStart,
  required DateTime today,
}) {
  final monday = localWeekStart(weekStart);
  final tasks = [
    for (final task in completedTasks)
      if (task.completedAt != null &&
          (task.status == TaskStatus.done || task.isArchived))
        task,
  ]..sort(compareTasksByCompletion);

  final summaries = <HabitWeekSummary>[];
  for (final habit
      in habits.where((h) => h.isActive).toList()..sort(compareHabits)) {
    final completion = calculateHabitCompletion(
      habit: habit,
      logs: logs,
      weekStart: monday,
      today: today,
    );
    if (completion.scheduled > 0) {
      summaries.add(HabitWeekSummary(habit: habit, completion: completion));
    }
  }

  return WeeklyStatistics(
    weekStart: monday,
    completedTasks: tasks,
    habits: summaries,
  );
}
