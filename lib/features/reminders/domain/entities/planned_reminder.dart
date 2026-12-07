/// How a reminder repeats.
enum ReminderRepeat {
  /// Once, on [PlannedReminder.date].
  once,

  /// Every day.
  daily,

  /// Every week on [PlannedReminder.weekday].
  weekly,
}

/// One local notification to schedule (1.0 spec, section 8). Times are
/// local wall-clock times, so the scheduler keeps them right across
/// daylight-saving changes.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.repeat,
    required this.minuteOfDay,
    this.weekday,
    this.date,
  });

  /// Stable notification id, so planning again never duplicates.
  final int id;
  final String title;
  final String body;
  final ReminderRepeat repeat;
  final int minuteOfDay;

  /// ISO weekday for [ReminderRepeat.weekly].
  final int? weekday;

  /// Local date for [ReminderRepeat.once].
  final DateTime? date;

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder &&
      other.id == id &&
      other.title == title &&
      other.body == body &&
      other.repeat == repeat &&
      other.minuteOfDay == minuteOfDay &&
      other.weekday == weekday &&
      other.date == date;

  @override
  int get hashCode =>
      Object.hash(id, title, body, repeat, minuteOfDay, weekday, date);

  @override
  String toString() =>
      'PlannedReminder($id, $title, ${repeat.name}, $minuteOfDay, '
      'weekday: $weekday, date: $date)';
}
