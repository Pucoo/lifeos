import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/local_day.dart';
import '../entities/habit.dart';
import '../entities/habit_log.dart';
import '../repositories/habit_repository.dart';
import 'create_habit.dart';

const _removed = ValidationFailure(
  'This habit was removed.',
  code: 'habit.removed',
);

/// Checks that [date] can be logged for [habit] and returns its local day.
/// Throws `ValidationFailure` otherwise (design.md section 12.2).
DateTime _checkedLogDay(Habit habit, DateTime date, DateTime now) {
  if (!habit.isActive) {
    throw _removed;
  }
  final day = localDateOnly(date);
  if (day.isAfter(localDateOnly(now))) {
    throw const ValidationFailure(
      'You can only log today or earlier.',
      code: 'habit.futureDate',
    );
  }
  if (!habit.isScheduledOn(day)) {
    throw const ValidationFailure(
      'This habit is not scheduled on that day.',
      code: 'habit.notScheduled',
    );
  }
  if (day.isBefore(habit.startDate)) {
    throw const ValidationFailure(
      'That day is before the habit was created.',
      code: 'habit.beforeStart',
    );
  }
  return day;
}

/// Marks a habit completed or skipped for a local date (requirement 4.3).
/// Logging the same date again changes the existing log (requirement 4.4).
class SetHabitLog {
  const SetHabitLog(this._repository, this._clock, this._newId);

  final HabitRepository _repository;
  final Clock _clock;
  final HabitIdGenerator _newId;

  /// Throws `NotFoundFailure` for an unknown habit and `ValidationFailure`
  /// when the date cannot be logged.
  Future<HabitLog> call(
    String habitId,
    DateTime date,
    HabitLogStatus status,
  ) async {
    final habit = await _repository.getHabit(habitId);
    final now = _clock();
    final log = HabitLog(
      id: _newId(),
      habitId: habit.id,
      date: _checkedLogDay(habit, date, now),
      status: status,
      loggedAt: now.toUtc(),
    );
    await _repository.saveLog(log);
    return log;
  }
}

/// Removes the log of a habit on a local date, for example to undo a
/// mistake. Does nothing when there is no log.
class ClearHabitLog {
  const ClearHabitLog(this._repository);

  final HabitRepository _repository;

  /// Throws `NotFoundFailure` for an unknown habit and `ValidationFailure`
  /// for a removed habit.
  Future<void> call(String habitId, DateTime date) async {
    final habit = await _repository.getHabit(habitId);
    if (!habit.isActive) {
      throw _removed;
    }
    await _repository.deleteLog(habit.id, localDateOnly(date));
  }
}
