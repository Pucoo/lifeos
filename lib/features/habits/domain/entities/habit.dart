import '../../../../core/time/local_day.dart';

/// A habit the user wants to track (design.md section 12.1). Immutable,
/// with no Flutter or Drift imports.
///
/// [weekdays] are the ISO weekdays (Monday = 1 ... Sunday = 7) the habit is
/// scheduled on.
class Habit {
  Habit({
    required this.id,
    required this.name,
    this.description,
    required Set<int> weekdays,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  }) : weekdays = Set.unmodifiable(weekdays);

  final String id;
  final String name;
  final String? description;
  final Set<int> weekdays;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The local calendar date the habit was created on. Tracking starts on
  /// this day (design.md section 12.2).
  DateTime get startDate => localDateOnly(createdAt);

  /// Whether the habit is scheduled on the weekday of [day]. Ignores
  /// [isActive] and [startDate].
  bool isScheduledOn(DateTime day) =>
      weekdays.contains(localDateOnly(day).weekday);
}
