import '../entities/daily_note.dart';

/// Stores Daily Wrap-up notes and daily priorities. Implementations throw
/// `DatabaseFailure` for database errors and `NotFoundFailure` when a
/// priority refers to a task that does not exist.
abstract interface class DailyReviewRepository {
  /// The note of the local day of [date], or null.
  Stream<DailyNote?> watchNote(DateTime date);

  /// Inserts the note, or updates the text of the existing note of that day.
  Future<void> saveNote(DailyNote note);

  /// Ids of the priority tasks of the local day of [date], in order.
  Stream<List<String>> watchPriorityTaskIds(DateTime date);

  /// Replaces the priorities of the local day of [date] with [taskIds], in
  /// order, in one transaction.
  Future<void> setPriorities(DateTime date, List<String> taskIds);
}
