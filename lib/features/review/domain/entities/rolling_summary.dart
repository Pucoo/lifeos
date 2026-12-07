import '../../../../core/time/local_date_range.dart';
import '../../../../core/time/local_day.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/domain/entities/habit_log.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/entities/task_rules.dart';

/// One habit over the rolling period.
class HabitPeriodSummary {
  const HabitPeriodSummary({
    required this.habit,
    required this.scheduled,
    required this.completed,
    required this.skipped,
  });

  final Habit habit;

  /// Scheduled days in the period, from the habit's start date on.
  final int scheduled;
  final int completed;
  final int skipped;
}

/// The Rolling Review of the last few days (1.0 spec, requirement 7.1).
class RollingSummary {
  const RollingSummary({
    required this.period,
    required this.done,
    required this.overdue,
    required this.open,
    required this.habits,
  });

  /// From `days - 1` days ago to today, inclusive.
  final LocalDateRange period;

  /// Tasks completed in the period, in completion order.
  final List<Task> done;

  /// Open tasks due before today, in default order.
  final List<Task> overdue;

  /// Open tasks due today or later, or without a due date, in default order.
  final List<Task> open;

  final List<HabitPeriodSummary> habits;
}

/// The local days of the Rolling Review that ends [today].
LocalDateRange rollingPeriod(DateTime today, int days) =>
    LocalDateRange(addLocalDays(today, -(days - 1)), today);

/// Builds the summary. [completedInPeriod] are the tasks completed in
/// [rollingPeriod]; [activeTasks] are all non-archived tasks; [habits] are
/// the active habits and [logs] their logs in the period.
RollingSummary calculateRollingSummary({
  required int days,
  required DateTime today,
  required List<Task> completedInPeriod,
  required List<Task> activeTasks,
  required List<Habit> habits,
  required List<HabitLog> logs,
}) {
  final period = rollingPeriod(today, days);
  final now = localDateOnly(today);
  bool isOpen(Task t) =>
      t.status == TaskStatus.todo || t.status == TaskStatus.inProgress;

  final overdue = <Task>[];
  final open = <Task>[];
  for (final task in activeTasks.where(isOpen)) {
    (isTaskOverdue(task, now) ? overdue : open).add(task);
  }
  overdue.sort(compareTasksByDefaultOrder);
  open.sort(compareTasksByDefaultOrder);

  final periodDays = [
    for (var d = period.first; !d.isAfter(period.last); d = addLocalDays(d, 1))
      d,
  ];
  final habitSummaries = [
    for (final habit in habits)
      HabitPeriodSummary(
        habit: habit,
        scheduled: periodDays
            .where(
              (d) => habit.isScheduledOn(d) && !d.isBefore(habit.startDate),
            )
            .length,
        completed: logs
            .where(
              (l) =>
                  l.habitId == habit.id &&
                  l.status == HabitLogStatus.completed &&
                  period.contains(l.date),
            )
            .length,
        skipped: logs
            .where(
              (l) =>
                  l.habitId == habit.id &&
                  l.status == HabitLogStatus.skipped &&
                  period.contains(l.date),
            )
            .length,
      ),
  ];

  return RollingSummary(
    period: period,
    done: [...completedInPeriod]..sort(compareTasksByCompletion),
    overdue: overdue,
    open: open,
    habits: habitSummaries,
  );
}
