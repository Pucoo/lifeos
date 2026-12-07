import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock.dart';
import '../entities/habit.dart';
import '../entities/habit_input.dart';
import '../repositories/habit_repository.dart';

/// Edits a habit's content and weekdays (requirement 4.1). Logs are never
/// changed. Inactive habits are read-only.
class UpdateHabit {
  const UpdateHabit(this._repository, this._clock);

  final HabitRepository _repository;
  final Clock _clock;

  /// Throws `NotFoundFailure` if the habit does not exist and
  /// `ValidationFailure` for invalid input or an inactive habit.
  Future<Habit> call(String id, HabitInput input) async {
    final existing = await _repository.getHabit(id);
    if (!existing.isActive) {
      throw const ValidationFailure(
        'This habit was removed and cannot be edited.',
        code: 'habit.removedNotEditable',
      );
    }
    final content = input.normalized();
    final habit = Habit(
      id: existing.id,
      name: content.name,
      description: content.description,
      weekdays: content.weekdays,
      createdAt: existing.createdAt,
      updatedAt: _clock().toUtc(),
    );
    await _repository.updateHabit(habit);
    return habit;
  }
}
