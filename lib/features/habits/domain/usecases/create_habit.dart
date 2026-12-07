import '../../../../core/time/clock.dart';
import '../entities/habit.dart';
import '../entities/habit_input.dart';
import '../repositories/habit_repository.dart';

/// Generates a new unique id (UUID v4 in the app).
typedef HabitIdGenerator = String Function();

/// Creates an active habit (requirements 4.1, 4.2).
class CreateHabit {
  const CreateHabit(this._repository, this._clock, this._newId);

  final HabitRepository _repository;
  final Clock _clock;
  final HabitIdGenerator _newId;

  /// Throws `ValidationFailure` for invalid input.
  Future<Habit> call(HabitInput input) async {
    final content = input.normalized();
    final now = _clock().toUtc();
    final habit = Habit(
      id: _newId(),
      name: content.name,
      description: content.description,
      weekdays: content.weekdays,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.createHabit(habit);
    return habit;
  }
}
