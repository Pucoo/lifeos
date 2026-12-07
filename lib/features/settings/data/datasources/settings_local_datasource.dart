import '../../../../core/database/app_database.dart';

/// The only code that queries the app settings table.
class SettingsLocalDataSource {
  SettingsLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<List<AppSetting>> watchAll() => _db.select(_db.appSettings).watch();

  /// Inserts or replaces every row in one transaction.
  Future<void> upsertAll(List<AppSettingsCompanion> rows) =>
      _db.transaction(() async {
        for (final row in rows) {
          await _db.into(_db.appSettings).insertOnConflictUpdate(row);
        }
      });
}
