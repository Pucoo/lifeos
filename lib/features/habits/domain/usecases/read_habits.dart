import '../../../../core/time/local_date_range.dart';
import '../entities/habit.dart';
import '../entities/habit_log.dart';
import '../repositories/habit_repository.dart';

/// Active habits, ordered by name.
class WatchHabits {
  const WatchHabits(this._repository);

  final HabitRepository _repository;

  Stream<List<Habit>> call() => _repository.watchHabits();
}

/// Logs of every habit inside [range] (requirement 4.5).
class WatchHabitLogs {
  const WatchHabitLogs(this._repository);

  final HabitRepository _repository;

  Stream<List<HabitLog>> call(LocalDateRange range) =>
      _repository.watchLogs(range);
}

/// Loads one habit, for the edit screen.
class GetHabit {
  const GetHabit(this._repository);

  final HabitRepository _repository;

  /// Throws `NotFoundFailure` if the habit does not exist.
  Future<Habit> call(String id) => _repository.getHabit(id);
}
