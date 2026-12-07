import '../entities/weekly_review.dart';

/// Stores and loads weekly reviews (design.md sections 7 and 14).
///
/// It only persists data. Statistics are calculated in the domain from the
/// task and habit repositories, so nothing is duplicated here.
abstract interface class ReviewRepository {
  /// The review of the week that starts on [weekStart], or null when the
  /// user has not saved one. Emits again after a save.
  Stream<WeeklyReview?> watchReview(DateTime weekStart);

  /// Inserts [review], or updates the notes and `updatedAt` of the existing
  /// review of the same week (keeping its id and `createdAt`), in one
  /// transaction.
  Future<void> saveReview(WeeklyReview review);
}
