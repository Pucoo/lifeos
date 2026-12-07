import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_errors.dart';
import '../../../../core/failures/failure.dart';
import '../../domain/repositories/backup_repository.dart';
import '../datasources/backup_file_picker.dart';

/// Tables every LifeOS database has since schema version 1.
const _requiredTables = {
  'tasks',
  'schedule_entries',
  'habits',
  'habit_schedule_days',
  'habit_logs',
  'weekly_reviews',
};

/// Name of the copy of the current database kept by a restore.
const safetyCopyFileName = 'lifeos.before-restore.sqlite';

/// File-based [BackupRepository] (design section 2.2).
class BackupRepositoryImpl implements BackupRepository {
  BackupRepositoryImpl({
    required AppDatabase database,
    required Future<File> Function() databaseFile,
    required Future<Directory> Function() tempDirectory,
    required BackupFilePicker picker,
  }) : _db = database,
       _databaseFile = databaseFile,
       _tempDirectory = tempDirectory,
       _picker = picker;

  final AppDatabase _db;
  final Future<File> Function() _databaseFile;
  final Future<Directory> Function() _tempDirectory;
  final BackupFilePicker _picker;

  static String _sqlString(String value) => "'${value.replaceAll("'", "''")}'";

  @override
  Future<bool> exportDatabase(String fileName) async {
    final temp = File(p.join((await _tempDirectory()).path, fileName));
    try {
      if (temp.existsSync()) temp.deleteSync();
      // VACUUM INTO writes a consistent single-file copy while the
      // database stays open.
      await guardDatabase(
        () => _db.customStatement('VACUUM INTO ${_sqlString(temp.path)}'),
        message: 'Could not create the backup.',
        code: 'backup.createFailed',
      );
      return await _picker.save(fileName, await temp.readAsBytes());
    } on FileSystemException catch (_, stackTrace) {
      Error.throwWithStackTrace(
        const DatabaseFailure(
          'Could not create the backup.',
          code: 'backup.createFailed',
        ),
        stackTrace,
      );
    } finally {
      if (temp.existsSync()) temp.deleteSync();
    }
  }

  @override
  Future<RestoreCandidate?> pickBackup() async {
    final bytes = await _picker.open();
    if (bytes == null) return null;
    final copy = File(
      p.join((await _tempDirectory()).path, 'lifeos-restore.sqlite'),
    );
    await copy.writeAsBytes(bytes, flush: true);
    final version = checkBackupFile(copy.path, _db.schemaVersion);
    return RestoreCandidate(path: copy.path, schemaVersion: version);
  }

  @override
  Future<void> restore(RestoreCandidate candidate) async {
    // Check again: the file may have changed since it was picked.
    checkBackupFile(candidate.path, _db.schemaVersion);
    final target = await _databaseFile();
    await _db.closeOnce();
    try {
      if (target.existsSync()) {
        target.copySync(p.join(target.parent.path, safetyCopyFileName));
      }
      for (final suffix in ['-wal', '-shm', '-journal']) {
        final side = File('${target.path}$suffix');
        if (side.existsSync()) side.deleteSync();
      }
      File(candidate.path).copySync(target.path);
    } on FileSystemException catch (_, stackTrace) {
      Error.throwWithStackTrace(
        const DatabaseFailure(
          'Could not restore the backup. Your previous data is kept in '
          '$safetyCopyFileName.',
          code: 'backup.restoreFailed',
          args: {'fileName': safetyCopyFileName},
        ),
        stackTrace,
      );
    }
  }
}

/// Checks that [path] is a readable LifeOS database that this app can open
/// (schema version 1 to [currentVersion]) and returns its version. Throws
/// `ValidationFailure` otherwise.
int checkBackupFile(String path, int currentVersion) {
  const notLifeOs = ValidationFailure(
    'This file is not a LifeOS backup.',
    code: 'backup.notLifeOs',
  );
  final sqlite.Database db;
  try {
    db = sqlite.sqlite3.open(path, mode: sqlite.OpenMode.readOnly);
  } on sqlite.SqliteException {
    throw notLifeOs;
  }
  try {
    final check = db.select('PRAGMA quick_check').first.values.first;
    if (check != 'ok') {
      throw const ValidationFailure(
        'This backup file is damaged.',
        code: 'backup.damaged',
      );
    }
    final version = db.select('PRAGMA user_version').first.values.first as int;
    final tables = db
        .select("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((row) => row['name'] as String)
        .toSet();
    if (version < 1 || !tables.containsAll(_requiredTables)) throw notLifeOs;
    if (version > currentVersion) {
      throw const ValidationFailure(
        'This backup is from a newer version of LifeOS. Update the app '
        'first.',
        code: 'backup.newerVersion',
      );
    }
    return version;
  } on sqlite.SqliteException {
    throw notLifeOs;
  } finally {
    db.close();
  }
}
