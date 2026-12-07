import '../../../../core/time/local_day.dart';
import 'habit.dart';
import 'habit_log.dart';

/// Order of the habit list: name (case-insensitive), then id.
int compareHabits(Habit a, Habit b) {
  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return byName != 0 ? byName : a.id.compareTo(b.id);
}

/// Completion of one habit in one week (design.md section 12.3).
class HabitCompletion {
  const HabitCompletion({
    required this.scheduled,
    required this.completed,
    required this.skipped,
  });

  /// Counted days the habit was scheduled on.
  final int scheduled;
  final int completed;
  final int skipped;

  /// `completed / scheduled`, or null when nothing was scheduled.
  double? get ratio => scheduled == 0 ? null : completed / scheduled;

  @override
  bool operator ==(Object other) =>
      other is HabitCompletion &&
      other.scheduled == scheduled &&
      other.completed == completed &&
      other.skipped == skipped;

  @override
  int get hashCode => Object.hash(scheduled, completed, skipped);

  @override
  String toString() =>
      'HabitCompletion(scheduled: $scheduled, completed: $completed, '
      'skipped: $skipped)';
}

/// Whether [day] can be logged for [habit]: the habit is active, scheduled
/// on that weekday, and [day] is neither after [today] nor before the
/// habit's start date.
bool canLogHabitOn(Habit habit, DateTime day, DateTime today) {
  final date = localDateOnly(day);
  return habit.isActive &&
      habit.isScheduledOn(date) &&
      !date.isAfter(localDateOnly(today)) &&
      !date.isBefore(habit.startDate);
}

/// Weekly completion of [habit] for the week that starts on [weekStart]
/// (a local Monday), counting days up to and including [today] and from the
/// habit's start date. Logs of other habits and on uncounted days are
/// ignored.
HabitCompletion calculateHabitCompletion({
  required Habit habit,
  required Iterable<HabitLog> logs,
  required DateTime weekStart,
  required DateTime today,
}) {
  final statusByDate = <DateTime, HabitLogStatus>{
    for (final log in logs)
      if (log.habitId == habit.id) localDateOnly(log.date): log.status,
  };
  final lastDay = localDateOnly(today);
  var scheduled = 0;
  var completed = 0;
  var skipped = 0;
  for (var i = 0; i < 7; i++) {
    final day = addLocalDays(weekStart, i);
    if (day.isAfter(lastDay)) break;
    if (day.isBefore(habit.startDate) || !habit.isScheduledOn(day)) continue;
    scheduled++;
    switch (statusByDate[day]) {
      case HabitLogStatus.completed:
        completed++;
      case HabitLogStatus.skipped:
        skipped++;
      case null:
        break;
    }
  }
  return HabitCompletion(
    scheduled: scheduled,
    completed: completed,
    skipped: skipped,
  );
}
