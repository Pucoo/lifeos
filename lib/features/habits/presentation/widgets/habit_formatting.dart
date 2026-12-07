import '../../domain/entities/habit_rules.dart';

const _shortWeekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// For example `Mon, Wed, Fri`, or `Every day` when all seven are set.
String formatHabitWeekdays(Set<int> weekdays) {
  if (weekdays.length == 7) return 'Every day';
  final days = weekdays.toList()..sort();
  return days.map((day) => _shortWeekdayNames[day - 1]).join(', ');
}

/// For example `2 of 3 completed` or `1 of 3 completed, 1 skipped`.
/// `No scheduled days yet this week` when nothing counts yet.
String formatHabitCompletion(HabitCompletion completion) {
  if (completion.scheduled == 0) return 'No scheduled days yet this week';
  final text = '${completion.completed} of ${completion.scheduled} completed';
  return completion.skipped == 0
      ? text
      : '$text, ${completion.skipped} skipped';
}
