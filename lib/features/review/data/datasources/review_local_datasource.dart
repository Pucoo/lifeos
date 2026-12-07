import '../../../../core/database/app_database.dart';

/// The only code that queries the weekly reviews table. Works with Drift
/// rows; mapping to domain types happens in the repository.
class ReviewLocalDataSource {
  ReviewLocalDataSource(this._db);

  final AppDatabase _db;

  /// The review row of [weekStartLocal] (`yyyy-MM-dd`), or null.
  Stream<WeeklyReview?> watchByWeek(String weekStartLocal) => (_db.select(
    _db.weeklyReviews,
  )..where((r) => r.weekStartLocal.equals(weekStartLocal))).watchSingleOrNull();

  /// Inserts [review], or updates the notes and updated time of the existing
  /// row of the same week, in one transaction.
  Future<void> save(WeeklyReviewsCompanion review) => _db.transaction(() async {
    final existing =
        await (_db.select(_db.weeklyReviews)..where(
              (r) => r.weekStartLocal.equals(review.weekStartLocal.value),
            ))
            .getSingleOrNull();
    if (existing == null) {
      await _db.into(_db.weeklyReviews).insert(review);
    } else {
      await (_db.update(
        _db.weeklyReviews,
      )..where((r) => r.id.equals(existing.id))).write(
        WeeklyReviewsCompanion(
          notes: review.notes,
          updatedAtUtcMs: review.updatedAtUtcMs,
        ),
      );
    }
  });
}
