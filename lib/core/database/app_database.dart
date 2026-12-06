import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// The LifeOS local database.
///
/// Schema versioning strategy:
/// - Version 1: the MVP schema (Tasks, ScheduleEntries, Habits,
///   HabitScheduleDays, HabitLogs, WeeklyReviews).
/// - Version 2: adds nullable `tasks.completedAtUtcMs`.
/// - Migration tests build old versions from SQL fixtures in
///   `test/fixtures/database/`.
/// - Every future schema change bumps `schemaVersion` and adds a dedicated
///   step in `onUpgrade` (e.g. `m.addColumn`, `m.createTable`). Steps are
///   additive and never drop or rewrite existing user data silently.
/// - `beforeOpen` always enables `PRAGMA foreign_keys = ON`, since Drift's
///   NativeDatabase does not enforce foreign keys by default.
@DriftDatabase(
  tables: [
    Tasks,
    ScheduleEntries,
    Habits,
    HabitScheduleDays,
    HabitLogs,
    WeeklyReviews,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Version 2: nullable tasks.completedAtUtcMs. Additive only:
      // existing rows keep all values and get NULL for the new column.
      // No completion time is backfilled for existing `done` tasks.
      if (from < 2) {
        await m.addColumn(tasks, tasks.completedAtUtcMs);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'lifeos.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
