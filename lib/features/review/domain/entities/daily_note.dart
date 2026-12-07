/// Maximum number of priority tasks for one day (1.0 spec, requirement 6.2).
const maxDailyPriorities = 3;

/// The Daily Wrap-up note of one local day. Immutable.
class DailyNote {
  const DailyNote({
    required this.id,
    required this.date,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// Local calendar date at local midnight.
  final DateTime date;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
}
