import '../../../../core/time/clock.dart';
import '../repositories/habit_repository.dart';

/// Removes a habit from the lists without deleting its data.
class DeactivateHabit {
  const DeactivateHabit(this._repository, this._clock);

  final HabitRepository _repository;
  final Clock _clock;

  /// Throws `NotFoundFailure` if the habit does not exist.
  Future<void> call(String id) =>
      _repository.deactivateHabit(id, _clock().toUtc());
}
