import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

/// The only code that queries the captures table.
class CaptureLocalDataSource {
  CaptureLocalDataSource(this._db);

  final AppDatabase _db;

  /// Rows with [status], newest first.
  Stream<List<Capture>> watchByStatus(String status) =>
      (_db.select(_db.captures)
            ..where((c) => c.status.equals(status))
            ..orderBy([
              (c) => OrderingTerm.desc(c.createdAtUtcMs),
              (c) => OrderingTerm.asc(c.id),
            ]))
          .watch();

  Future<Capture?> find(String id) => (_db.select(
    _db.captures,
  )..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<void> insert(CapturesCompanion row) =>
      _db.into(_db.captures).insert(row);

  /// Returns the number of updated rows (0 when [id] does not exist).
  Future<int> update(String id, CapturesCompanion row) =>
      (_db.update(_db.captures)..where((c) => c.id.equals(id))).write(row);

  /// Returns the number of deleted rows.
  Future<int> delete(String id) =>
      (_db.delete(_db.captures)..where((c) => c.id.equals(id))).go();
}
