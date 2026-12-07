import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/weekly_review.dart';

/// Converts between Drift review rows and domain [WeeklyReview]s. A row
/// with an invalid week date is reported as a [DatabaseFailure].
abstract final class ReviewMapper {
  static int instantToStorage(DateTime instant) =>
      instant.toUtc().millisecondsSinceEpoch;

  static DateTime instantFromStorage(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static WeeklyReview fromRow(db.WeeklyReview row) {
    final weekStart = parseLocalDate(row.weekStartLocal);
    if (weekStart == null) {
      throw const DatabaseFailure(
        'A saved weekly review has an invalid date.',
        code: 'review.storedWeekDateInvalid',
      );
    }
    return WeeklyReview(
      id: row.id,
      weekStart: weekStart,
      notes: row.notes,
      createdAt: instantFromStorage(row.createdAtUtcMs),
      updatedAt: instantFromStorage(row.updatedAtUtcMs),
    );
  }

  static db.WeeklyReviewsCompanion toCompanion(WeeklyReview review) =>
      db.WeeklyReviewsCompanion.insert(
        id: review.id,
        weekStartLocal: formatLocalDate(review.weekStart),
        notes: Value(review.notes),
        createdAtUtcMs: instantToStorage(review.createdAt),
        updatedAtUtcMs: instantToStorage(review.updatedAt),
      );
}
