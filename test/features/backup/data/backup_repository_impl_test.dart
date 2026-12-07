import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/backup/data/datasources/backup_file_picker.dart';
import 'package:lifeos/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../../../core/database/schema_test_helpers.dart';

/// Records what is saved and returns [toOpen] when a file is opened.
class _FakePicker implements BackupFilePicker {
  Uint8List? saved;
  String? savedName;
  Uint8List? toOpen;
  bool cancel = false;

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    if (cancel) return false;
    savedName = fileName;
    saved = bytes;
    return true;
  }

  @override
  Future<Uint8List?> open() async => cancel ? null : toOpen;
}

void main() {
  late Directory dir;
  late File dbFile;
  late _FakePicker picker;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('lifeos_backup_');
    dbFile = File('${dir.path}/lifeos.sqlite');
    picker = _FakePicker();
  });

  tearDown(() => dir.deleteSync(recursive: true));

  BackupRepositoryImpl repositoryFor(AppDatabase db) => BackupRepositoryImpl(
    database: db,
    databaseFile: () async => dbFile,
    tempDirectory: () async => Directory('${dir.path}/tmp')..createSync(),
    picker: picker,
  );

  Future<void> addTask(AppDatabase db, String id, String title) => db
      .into(db.tasks)
      .insert(
        TasksCompanion.insert(
          id: id,
          title: title,
          createdAtUtcMs: 1,
          updatedAtUtcMs: 1,
        ),
      );

  test('export, change the data, restore: the exported data is back', () async {
    var db = AppDatabase(NativeDatabase(dbFile));
    await addTask(db, 't1', 'Before backup');
    final exported = await repositoryFor(db).exportDatabase('backup.sqlite');
    expect(exported, isTrue);
    expect(picker.savedName, 'backup.sqlite');

    await addTask(db, 't2', 'After backup');
    picker.toOpen = picker.saved;
    final repository = repositoryFor(db);
    final candidate = await repository.pickBackup();
    expect(candidate!.schemaVersion, db.schemaVersion);
    await repository.restore(candidate);

    db = AppDatabase(NativeDatabase(dbFile));
    addTearDown(db.close);
    final titles = (await db.select(db.tasks).get()).map((t) => t.title);
    expect(titles, ['Before backup']);

    // The data from before the restore is kept as a safety copy.
    final safety = sqlite.sqlite3.open('${dir.path}/$safetyCopyFileName');
    addTearDown(safety.close);
    expect(safety.select('SELECT COUNT(*) AS n FROM tasks').first['n'], 2);
  });

  test('a cancelled export or pick changes nothing', () async {
    final db = AppDatabase(NativeDatabase(dbFile));
    addTearDown(db.closeOnce);
    picker.cancel = true;
    expect(await repositoryFor(db).exportDatabase('backup.sqlite'), isFalse);
    expect(await repositoryFor(db).pickBackup(), isNull);
  });

  test('a file that is not a LifeOS database is rejected', () async {
    final db = AppDatabase(NativeDatabase(dbFile));
    addTearDown(db.closeOnce);
    picker.toOpen = Uint8List.fromList('not a database'.codeUnits);
    await expectLater(
      repositoryFor(db).pickBackup(),
      throwsA(isA<ValidationFailure>()),
    );

    final other = sqlite.sqlite3.open('${dir.path}/other.sqlite')
      ..execute('CREATE TABLE notes (id TEXT)')
      ..execute('PRAGMA user_version = 3');
    other.close();
    picker.toOpen = File('${dir.path}/other.sqlite').readAsBytesSync();
    await expectLater(
      repositoryFor(db).pickBackup(),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('a backup from a newer app version is rejected', () async {
    final db = AppDatabase(NativeDatabase(dbFile));
    addTearDown(db.closeOnce);
    final newer = sqlite.sqlite3.open('${dir.path}/newer.sqlite');
    for (final statement in loadSqlFixture(
      'test/fixtures/database/v2_schema.sql',
    )) {
      newer.execute(statement);
    }
    newer.execute('PRAGMA user_version = 99');
    newer.close();
    picker.toOpen = File('${dir.path}/newer.sqlite').readAsBytesSync();
    await expectLater(
      repositoryFor(db).pickBackup(),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          contains('newer version'),
        ),
      ),
    );
  });

  test('an older backup is accepted and migrated when opened', () async {
    var db = AppDatabase(NativeDatabase(dbFile));
    await addTask(db, 'current', 'Current');
    final old = sqlite.sqlite3.open('${dir.path}/old.sqlite');
    for (final statement in loadSqlFixture(
      'test/fixtures/database/v2_schema.sql',
    )) {
      old.execute(statement);
    }
    old
      ..execute(
        "INSERT INTO tasks (id, title, created_at_utc_ms, updated_at_utc_ms) "
        "VALUES ('old', 'From v2', 1, 1)",
      )
      ..execute('PRAGMA user_version = 2');
    old.close();
    picker.toOpen = File('${dir.path}/old.sqlite').readAsBytesSync();

    final repository = repositoryFor(db);
    final candidate = await repository.pickBackup();
    expect(candidate!.schemaVersion, 2);
    await repository.restore(candidate);

    db = AppDatabase(NativeDatabase(dbFile));
    addTearDown(db.close);
    expect((await db.select(db.tasks).get()).single.title, 'From v2');
    expect(await db.select(db.captures).get(), isEmpty);
  });
}
