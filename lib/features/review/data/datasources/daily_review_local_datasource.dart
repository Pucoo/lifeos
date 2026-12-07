import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

/// The only code that queries the daily notes and daily priorities tables.
class DailyReviewLocalDataSource {
  DailyReviewLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<DailyNote?> watchNote(String localDate) => (_db.select(
    _db.dailyNotes,
  )..where((n) => n.localDate.equals(localDate))).watchSingleOrNull();

  /// Inserts [note], or updates the text and updated time of the existing
  /// row of the same day, in one transaction.
  Future<void> saveNote(DailyNotesCompanion note) => _db.transaction(() async {
    final existing =
        await (_db.select(_db.dailyNotes)
              ..where((n) => n.localDate.equals(note.localDate.value)))
            .getSingleOrNull();
    if (existing == null) {
      await _db.into(_db.dailyNotes).insert(note);
    } else {
      await (_db.update(
        _db.dailyNotes,
      )..where((n) => n.id.equals(existing.id))).write(
        DailyNotesCompanion(
          note: note.note,
          updatedAtUtcMs: note.updatedAtUtcMs,
        ),
      );
    }
  });

  Stream<List<DailyPriority>> watchPriorities(String localDate) =>
      (_db.select(_db.dailyPriorities)
            ..where((p) => p.localDate.equals(localDate))
            ..orderBy([(p) => OrderingTerm.asc(p.position)]))
          .watch();

  /// Deletes the day's rows and inserts [rows], in one transaction.
  Future<void> replacePriorities(
    String localDate,
    List<DailyPrioritiesCompanion> rows,
  ) => _db.transaction(() async {
    await (_db.delete(
      _db.dailyPriorities,
    )..where((p) => p.localDate.equals(localDate))).go();
    for (final row in rows) {
      await _db.into(_db.dailyPriorities).insert(row);
    }
  });
}
