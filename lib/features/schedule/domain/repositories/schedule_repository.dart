import '../entities/schedule_entry.dart';

/// Stores and loads schedule entries (design.md sections 7 and 11).
///
/// It only persists data. Validation and normalization are done by the use
/// cases. Implementations throw `NotFoundFailure` for an unknown id and
/// `DatabaseFailure` for unexpected database errors.
abstract interface class ScheduleRepository {
  /// Active entries that take place on the local day of [date]: recurring
  /// entries for its weekday plus one-time entries on that date. Ordered by
  /// `compareScheduleEntries`.
  Stream<List<ScheduleEntry>> watchScheduleForDate(DateTime date);

  /// Active recurring entries plus active one-time entries dated within the
  /// seven local days starting at [weekStart]. Ordered by
  /// `compareScheduleEntries`.
  Stream<List<ScheduleEntry>> watchWeeklySchedule(DateTime weekStart);

  /// Every active entry, recurring or one-time, ordered by
  /// `compareScheduleEntries`. Used to plan reminders.
  Stream<List<ScheduleEntry>> watchActiveEntries();

  /// Returns the entry, active or not.
  Future<ScheduleEntry> getEntry(String id);

  Future<void> createEntry(ScheduleEntry entry);

  /// Writes content fields and `updatedAt` only. `isActive` is not changed.
  Future<void> updateEntry(ScheduleEntry entry);

  /// Marks the entry inactive. The row is kept.
  Future<void> deactivateEntry(String id, DateTime updatedAt);
}
