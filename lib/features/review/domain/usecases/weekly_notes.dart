import '../../../../core/time/clock.dart';
import '../../../../core/time/local_day.dart';
import '../entities/weekly_review.dart';
import '../repositories/review_repository.dart';

/// Generates a new unique id (UUID v4 in the app).
typedef ReviewIdGenerator = String Function();

/// Saves the notes of a week (requirements 5.3 and 5.4). Notes are trimmed
/// and empty notes are stored as null.
class SaveWeeklyNotes {
  const SaveWeeklyNotes(this._repository, this._clock, this._newId);

  final ReviewRepository _repository;
  final Clock _clock;
  final ReviewIdGenerator _newId;

  /// [weekStart] can be any day of the week. It is moved to that week's
  /// Monday.
  Future<WeeklyReview> call(DateTime weekStart, String? notes) async {
    final trimmed = notes?.trim();
    final now = _clock().toUtc();
    final review = WeeklyReview(
      id: _newId(),
      weekStart: localWeekStart(weekStart),
      notes: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.saveReview(review);
    return review;
  }
}

/// The saved review of the week that contains [anyDayOfWeek], or null.
class WatchWeeklyReview {
  const WatchWeeklyReview(this._repository);

  final ReviewRepository _repository;

  Stream<WeeklyReview?> call(DateTime anyDayOfWeek) =>
      _repository.watchReview(localWeekStart(anyDayOfWeek));
}
