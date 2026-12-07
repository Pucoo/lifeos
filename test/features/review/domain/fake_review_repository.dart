import 'dart:async';

import 'package:lifeos/core/time/local_day.dart';
import 'package:lifeos/features/review/domain/entities/weekly_review.dart';
import 'package:lifeos/features/review/domain/repositories/review_repository.dart';

/// In-memory [ReviewRepository]. Follows the contract: one review per
/// week, a second save keeps the id and creation time.
class FakeReviewRepository implements ReviewRepository {
  /// Reviews by the formatted week start.
  final Map<String, WeeklyReview> reviews = {};
  final _changes = StreamController<void>.broadcast();

  void seed(WeeklyReview review) =>
      reviews[formatLocalDate(review.weekStart)] = review;

  @override
  Stream<WeeklyReview?> watchReview(DateTime weekStart) async* {
    yield reviews[formatLocalDate(weekStart)];
    await for (final _ in _changes.stream) {
      yield reviews[formatLocalDate(weekStart)];
    }
  }

  @override
  Future<void> saveReview(WeeklyReview review) async {
    final key = formatLocalDate(review.weekStart);
    final existing = reviews[key];
    reviews[key] = existing == null
        ? review
        : WeeklyReview(
            id: existing.id,
            weekStart: existing.weekStart,
            notes: review.notes,
            createdAt: existing.createdAt,
            updatedAt: review.updatedAt,
          );
    _changes.add(null);
  }
}
