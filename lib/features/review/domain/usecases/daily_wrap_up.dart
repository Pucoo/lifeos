import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/local_day.dart';
import '../entities/daily_note.dart';
import '../repositories/daily_review_repository.dart';
import 'weekly_notes.dart';

/// Saves the Daily Wrap-up note of a day (requirement 6.1). The note is
/// trimmed and empty notes are stored as null.
class SaveDailyNote {
  const SaveDailyNote(this._repository, this._clock, this._newId);

  final DailyReviewRepository _repository;
  final Clock _clock;
  final ReviewIdGenerator _newId;

  Future<DailyNote> call(DateTime date, String? note) async {
    final trimmed = note?.trim();
    final now = _clock().toUtc();
    final saved = DailyNote(
      id: _newId(),
      date: localDateOnly(date),
      note: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.saveNote(saved);
    return saved;
  }
}

/// Sets the priority tasks of a day (requirement 6.2): at most
/// [maxDailyPriorities], no duplicates, in the given order.
class SetDailyPriorities {
  const SetDailyPriorities(this._repository);

  final DailyReviewRepository _repository;

  /// Throws `ValidationFailure` for more than three tasks or duplicates.
  Future<void> call(DateTime date, List<String> taskIds) async {
    if (taskIds.length > maxDailyPriorities) {
      throw const ValidationFailure(
        'Pick up to $maxDailyPriorities priorities.',
        code: 'review.tooManyPriorities',
        args: {'max': maxDailyPriorities},
      );
    }
    if (taskIds.toSet().length != taskIds.length) {
      throw const ValidationFailure(
        'A task can be picked only once.',
        code: 'review.priorityPickedTwice',
      );
    }
    await _repository.setPriorities(localDateOnly(date), taskIds);
  }
}
