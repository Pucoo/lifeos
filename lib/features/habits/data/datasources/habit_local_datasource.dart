import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

/// A habit row with the weekdays stored for it.
class HabitWithDays {
  const HabitWithDays(this.habit, this.weekdays);

  final Habit habit;
  final List<int> weekdays;
}

/// The only code that queries the habit tables. Works with Drift rows;
/// mapping to domain types happens in the repository.
class HabitLocalDataSource {
  HabitLocalDataSource(this._db);

  final AppDatabase _db;

  /// Active habits with their weekdays.
  Stream<List<HabitWithDays>> watchActiveHabits() {
    final days = _db.habitScheduleDays;
    final query = _db.select(_db.habits).join([
      leftOuterJoin(days, days.habitId.equalsExp(_db.habits.id)),
    ])..where(_db.habits.isActive.equals(true));
    return query.watch().map((rows) {
      final habits = <String, Habit>{};
      final weekdays = <String, List<int>>{};
      for (final row in rows) {
        final habit = row.readTable(_db.habits);
        habits[habit.id] = habit;
        final list = weekdays.putIfAbsent(habit.id, () => []);
        final day = row.readTableOrNull(days);
        if (day != null) list.add(day.weekday);
      }
      return [
        for (final entry in habits.entries)
          HabitWithDays(entry.value, weekdays[entry.key]!),
      ];
    });
  }

  Future<HabitWithDays?> findHabit(String id) async {
    final habit = await (_db.select(
      _db.habits,
    )..where((h) => h.id.equals(id))).getSingleOrNull();
    if (habit == null) return null;
    final days = await (_db.select(
      _db.habitScheduleDays,
    )..where((d) => d.habitId.equals(id))).get();
    return HabitWithDays(habit, [for (final day in days) day.weekday]);
  }

  /// Inserts the habit and its weekday rows in one transaction.
  Future<void> insertHabit(
    HabitsCompanion habit,
    List<HabitScheduleDaysCompanion> days,
  ) => _db.transaction(() async {
    await _db.into(_db.habits).insert(habit);
    for (final day in days) {
      await _db.into(_db.habitScheduleDays).insert(day);
    }
  });

  /// Updates the habit row and makes the stored weekdays equal to [days]:
  /// rows for weekdays that are no longer wanted are deleted, rows for new
  /// weekdays are inserted, and rows that stay are kept. Returns the number
  /// of updated habit rows (0 when [id] does not exist, and nothing else is
  /// written).
  Future<int> updateHabit(
    String id,
    HabitsCompanion habit,
    List<HabitScheduleDaysCompanion> days,
  ) => _db.transaction(() async {
    final updated = await (_db.update(
      _db.habits,
    )..where((h) => h.id.equals(id))).write(habit);
    if (updated == 0) return 0;

    final wanted = {for (final day in days) day.weekday.value};
    final existing = await (_db.select(
      _db.habitScheduleDays,
    )..where((d) => d.habitId.equals(id))).get();
    final existingWeekdays = {for (final day in existing) day.weekday};

    await (_db.delete(
      _db.habitScheduleDays,
    )..where((d) => d.habitId.equals(id) & d.weekday.isIn(wanted).not())).go();
    for (final day in days) {
      if (!existingWeekdays.contains(day.weekday.value)) {
        await _db.into(_db.habitScheduleDays).insert(day);
      }
    }
    return updated;
  });

  /// Returns the number of updated rows (0 when [id] does not exist).
  Future<int> updateHabitRow(String id, HabitsCompanion habit) =>
      (_db.update(_db.habits)..where((h) => h.id.equals(id))).write(habit);

  /// Logs with `firstDate <= localDate <= lastDate` (`yyyy-MM-dd` strings
  /// compare in date order).
  Stream<List<HabitLog>> watchLogs(String firstDate, String lastDate) {
    final query = _db.select(_db.habitLogs)
      ..where(
        (l) =>
            l.localDate.isBiggerOrEqualValue(firstDate) &
            l.localDate.isSmallerOrEqualValue(lastDate),
      );
    return query.watch();
  }

  /// Inserts [log], or updates the status and logged time of the existing
  /// log of the same habit and date, in one transaction.
  Future<void> saveLog(HabitLogsCompanion log) => _db.transaction(() async {
    final existing =
        await (_db.select(_db.habitLogs)..where(
              (l) =>
                  l.habitId.equals(log.habitId.value) &
                  l.localDate.equals(log.localDate.value),
            ))
            .getSingleOrNull();
    if (existing == null) {
      await _db.into(_db.habitLogs).insert(log);
    } else {
      await (_db.update(
        _db.habitLogs,
      )..where((l) => l.id.equals(existing.id))).write(
        HabitLogsCompanion(
          status: log.status,
          loggedAtUtcMs: log.loggedAtUtcMs,
        ),
      );
    }
  });

  Future<int> deleteLog(String habitId, String localDate) =>
      (_db.delete(_db.habitLogs)..where(
            (l) => l.habitId.equals(habitId) & l.localDate.equals(localDate),
          ))
          .go();
}
