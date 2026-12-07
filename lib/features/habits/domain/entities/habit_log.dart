/// Outcome of a habit on one day.
enum HabitLogStatus { completed, skipped }

/// A completion or skip record for a habit on a local calendar date. There
/// is at most one log per habit and date (requirement 4.4).
class HabitLog {
  const HabitLog({
    required this.id,
    required this.habitId,
    required this.date,
    required this.status,
    required this.loggedAt,
  });

  final String id;
  final String habitId;

  /// Local calendar date at local midnight.
  final DateTime date;
  final HabitLogStatus status;
  final DateTime loggedAt;
}
