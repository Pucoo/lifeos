import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'database_file.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The LifeOS local database.
///
/// Schema versioning strategy:
/// - Version 1: the MVP schema (Tasks, ScheduleEntries, Habits,
///   HabitScheduleDays, HabitLogs, WeeklyReviews).
/// - Version 2: adds nullable `tasks.completedAtUtcMs`.
/// - Version 3: adds Captures, DailyNotes, DailyPriorities, AppSettings and
///   nullable `schedule_entries.reminderOffsetMinutes`.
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
    Captures,
    DailyNotes,
    DailyPriorities,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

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
      // Version 3: new tables plus nullable
      // schedule_entries.reminderOffsetMinutes. Additive only: existing
      // entries get NULL (no reminder) and no row is rewritten.
      if (from < 3) {
        await m.addColumn(
          scheduleEntries,
          scheduleEntries.reminderOffsetMinutes,
        );
        await m.createTable(captures);
        await m.createTable(dailyNotes);
        await m.createTable(dailyPriorities);
        await m.createTable(appSettings);
        await m.createIndex(idxCapturesStatus);
        await m.createIndex(idxDailyPrioritiesLocalDate);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void>? _closing;

  /// Closes the database once. Later calls return the same future, so the
  /// provider's dispose and a restore can both close it safely.
  Future<void> closeOnce() => _closing ??= close();

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final file = await lifeosDatabaseFile();
      return NativeDatabase.createInBackground(file);
    });
  }
}
