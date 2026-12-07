/// The user's notes for one week (requirement 5.3). At most one review
/// exists per week.
class WeeklyReview {
  const WeeklyReview({
    required this.id,
    required this.weekStart,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// The Monday of the week, as a local date at local midnight.
  final DateTime weekStart;

  /// Trimmed notes, or null when empty.
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
}
