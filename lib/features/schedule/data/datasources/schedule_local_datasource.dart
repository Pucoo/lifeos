import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

/// The only code that queries the schedule entries table. Works with Drift
/// rows; mapping to domain types happens in the repository.
class ScheduleLocalDataSource {
  ScheduleLocalDataSource(this._db);

  final AppDatabase _db;

  /// Active recurring rows for [weekday] plus active one-time rows on
  /// [localDate] (`yyyy-MM-dd`).
  Stream<List<ScheduleEntry>> watchForDate(int weekday, String localDate) {
    final query = _db.select(_db.scheduleEntries)
      ..where(
        (e) =>
            e.isActive.equals(true) &
            ((e.isRecurring.equals(true) & e.dayOfWeek.equals(weekday)) |
                (e.isRecurring.equals(false) &
                    e.specificDateLocal.equals(localDate))),
      );
    return query.watch();
  }

  /// Active recurring rows plus active one-time rows with
  /// `firstDate <= specificDateLocal <= lastDate` (`yyyy-MM-dd` strings
  /// compare in date order).
  Stream<List<ScheduleEntry>> watchBetween(String firstDate, String lastDate) {
    final query = _db.select(_db.scheduleEntries)
      ..where(
        (e) =>
            e.isActive.equals(true) &
            (e.isRecurring.equals(true) |
                (e.isRecurring.equals(false) &
                    e.specificDateLocal.isBiggerOrEqualValue(firstDate) &
                    e.specificDateLocal.isSmallerOrEqualValue(lastDate))),
      );
    return query.watch();
  }

  /// Every active row.
  Stream<List<ScheduleEntry>> watchActive() => (_db.select(
    _db.scheduleEntries,
  )..where((e) => e.isActive.equals(true))).watch();

  Future<ScheduleEntry?> find(String id) => (_db.select(
    _db.scheduleEntries,
  )..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<void> insert(ScheduleEntriesCompanion row) =>
      _db.into(_db.scheduleEntries).insert(row);

  /// Returns the number of updated rows (0 when [id] does not exist).
  Future<int> update(String id, ScheduleEntriesCompanion row) => (_db.update(
    _db.scheduleEntries,
  )..where((e) => e.id.equals(id))).write(row);
}
