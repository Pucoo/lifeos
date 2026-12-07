import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/tables.dart' as storage;
import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_log.dart';

/// Converts between Drift habit rows and domain types.
///
/// Stored strings (`tables.dart`) never change. A row that cannot be
/// understood (unknown status, bad date, bad weekday) is reported as a
/// [DatabaseFailure] instead of being guessed.
abstract final class HabitMapper {
  static const _statusToStorage = {
    HabitLogStatus.completed: storage.HabitLogStatus.completed,
    HabitLogStatus.skipped: storage.HabitLogStatus.skipped,
  };

  static String statusToStorage(HabitLogStatus status) =>
      _statusToStorage[status]!;

  static HabitLogStatus statusFromStorage(String value) {
    for (final entry in _statusToStorage.entries) {
      if (entry.value == value) return entry.key;
    }
    throw const DatabaseFailure(
      'A saved habit log has an unknown status.',
      code: 'habit.storedLogStatusInvalid',
    );
  }

  static int instantToStorage(DateTime instant) =>
      instant.toUtc().millisecondsSinceEpoch;

  static DateTime instantFromStorage(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static Habit fromRow(db.Habit row, List<int> weekdays) {
    if (weekdays.any((day) => day < 1 || day > 7)) {
      throw const DatabaseFailure(
        'A saved habit has an invalid weekday.',
        code: 'habit.storedWeekdayInvalid',
      );
    }
    return Habit(
      id: row.id,
      name: row.name,
      description: row.description,
      weekdays: weekdays.toSet(),
      isActive: row.isActive,
      createdAt: instantFromStorage(row.createdAtUtcMs),
      updatedAt: instantFromStorage(row.updatedAtUtcMs),
    );
  }

  /// A full row for inserting [habit].
  static db.HabitsCompanion toInsert(Habit habit) => db.HabitsCompanion.insert(
    id: habit.id,
    name: habit.name,
    description: Value(habit.description),
    isActive: Value(habit.isActive),
    createdAtUtcMs: instantToStorage(habit.createdAt),
    updatedAtUtcMs: instantToStorage(habit.updatedAt),
  );

  /// Content fields and updatedAt only. `isActive` is absent, so a content
  /// update never changes it.
  static db.HabitsCompanion toContentUpdate(Habit habit) => db.HabitsCompanion(
    name: Value(habit.name),
    description: Value(habit.description),
    updatedAtUtcMs: Value(instantToStorage(habit.updatedAt)),
  );

  /// `isActive = false` and updatedAt only.
  static db.HabitsCompanion toDeactivate(DateTime updatedAt) =>
      db.HabitsCompanion(
        isActive: const Value(false),
        updatedAtUtcMs: Value(instantToStorage(updatedAt)),
      );

  static db.HabitScheduleDaysCompanion weekdayToInsert({
    required String id,
    required String habitId,
    required int weekday,
  }) => db.HabitScheduleDaysCompanion.insert(
    id: id,
    habitId: habitId,
    weekday: weekday,
  );

  static HabitLog logFromRow(db.HabitLog row) {
    final date = parseLocalDate(row.localDate);
    if (date == null) {
      throw const DatabaseFailure(
        'A saved habit log has an invalid date.',
        code: 'habit.storedLogDateInvalid',
      );
    }
    return HabitLog(
      id: row.id,
      habitId: row.habitId,
      date: date,
      status: statusFromStorage(row.status),
      loggedAt: instantFromStorage(row.loggedAtUtcMs),
    );
  }

  static db.HabitLogsCompanion logToInsert(HabitLog log) =>
      db.HabitLogsCompanion.insert(
        id: log.id,
        habitId: log.habitId,
        localDate: formatLocalDate(log.date),
        status: statusToStorage(log.status),
        loggedAtUtcMs: instantToStorage(log.loggedAt),
      );
}
