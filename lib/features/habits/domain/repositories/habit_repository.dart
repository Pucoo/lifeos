import '../../../../core/time/local_date_range.dart';
import '../entities/habit.dart';
import '../entities/habit_log.dart';

/// Stores and loads habits and their logs (design.md section 12.4).
///
/// It only persists data. Validation and the logging rules are in the use
/// cases. Implementations throw `NotFoundFailure` for an unknown id and
/// `DatabaseFailure` for unexpected database errors.
abstract interface class HabitRepository {
  /// Active habits with their weekdays, ordered by `compareHabits`.
  Stream<List<Habit>> watchHabits();

  /// Returns the habit, active or not.
  Future<Habit> getHabit(String id);

  /// Writes the habit and its weekdays in one transaction.
  Future<void> createHabit(Habit habit);

  /// Writes content fields, `updatedAt` and the weekdays in one
  /// transaction. `isActive` is not changed and logs are not touched.
  Future<void> updateHabit(Habit habit);

  /// Marks the habit inactive. The habit, its weekdays and its logs are kept.
  Future<void> deactivateHabit(String id, DateTime updatedAt);

  /// Logs with a date inside [range], for every habit.
  Stream<List<HabitLog>> watchLogs(LocalDateRange range);

  /// Inserts [log], or updates the status and logged time of the existing
  /// log for the same habit and date (keeping its id), in one transaction.
  Future<void> saveLog(HabitLog log);

  /// Deletes the log of [habitId] on [date]. Does nothing when none exists.
  Future<void> deleteLog(String habitId, DateTime date);
}
