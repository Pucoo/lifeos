// Seeds the weekly routine (tool/seed_routine_data.dart) into a LifeOS
// SQLite file.
//
// Usage:
//   dart run tool/seed_routine.dart <path-to-lifeos.sqlite>
//       [--dry-run] [--replace-previous-seed]
//
// The database must already exist at the current schema version, so open the
// app once first. Ids are deterministic (UUID v5 of the content), so running
// the script again never creates duplicates and never touches rows you
// edited. Rows you deleted come back on the next run.
//
// --replace-previous-seed deactivates (never deletes) the schedule entries
// and habits that the first version of this seed inserted
// (tool/seed_routine_legacy.dart). Habit logs are kept. Without the flag,
// old seed rows are left alone and the script reports how many are active.
//
// Applying it to an Android debug build (debuggable apps only):
//   adb shell am force-stop com.lifeos.lifeos
//   adb exec-out run-as com.lifeos.lifeos cat app_flutter/lifeos.sqlite > /tmp/lifeos.sqlite
//   dart run tool/seed_routine.dart /tmp/lifeos.sqlite
//   adb exec-in run-as com.lifeos.lifeos sh -c 'cat > app_flutter/lifeos.sqlite' < /tmp/lifeos.sqlite
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';

import 'seed_routine_data.dart';
import 'seed_routine_legacy.dart';

/// Must match `AppDatabase.schemaVersion`.
const expectedSchemaVersion = 3;

const _namespace = '6f1c2f0e-6a4b-4d0e-9f3a-5e1b7c2d8a90';
const _uuid = Uuid();

/// Prefix of the current seed's id keys. The legacy seed used no prefix.
/// Keeping them apart means an unchanged block (for example Football) gets a
/// new id, so deactivating legacy rows never hits a current row.
const _version = 'v2';

/// How many rows were (or, in a dry run, would be) inserted or deactivated.
class SeedResult {
  const SeedResult({
    required this.scheduleEntries,
    required this.habits,
    required this.habitDays,
    this.legacyDeactivated = 0,
    this.legacyActive = 0,
  });

  final int scheduleEntries;
  final int habits;
  final int habitDays;

  /// Legacy seed rows (schedule entries and habits) deactivated by
  /// `replacePrevious`.
  final int legacyDeactivated;

  /// Legacy seed rows still active after the run.
  final int legacyActive;
}

/// Minutes since midnight for an "HH:mm" string.
int parseMinuteOfDay(String time) {
  final parts = time.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

String _id(String key) => _uuid.v5(_namespace, key);

String _entryKey(int weekday, SeedScheduleEntry e) =>
    'schedule|$weekday|${e.start}|${e.end}|${e.title}';

/// Ids of the schedule entries the current seed inserts.
Iterable<String> currentScheduleIds() => [
  for (final e in seedScheduleEntries)
    for (final weekday in e.weekdays) _id('$_version|${_entryKey(weekday, e)}'),
];

/// Ids of the habits the current seed inserts.
Iterable<String> currentHabitIds() => [
  for (final h in seedHabits) _id('$_version|habit|${h.name}'),
];

/// Ids of the schedule entries the legacy seed inserted.
Iterable<String> legacyScheduleIds() => [
  for (final e in legacySeedScheduleEntries)
    for (final weekday in e.weekdays) _id(_entryKey(weekday, e)),
];

/// Ids of the habits the legacy seed inserted.
Iterable<String> legacyHabitIds() => [
  for (final h in legacySeedHabits) _id('habit|${h.name}'),
];

/// Inserts the seed data into [db] inside one transaction. When [dryRun] is
/// true the transaction is rolled back, so nothing is stored. When
/// [replacePrevious] is true, active legacy seed rows are deactivated.
SeedResult seedRoutine(
  Database db, {
  DateTime Function() now = DateTime.now,
  bool dryRun = false,
  bool replacePrevious = false,
}) {
  final version = db.select('PRAGMA user_version').first.values.first as int;
  if (version != expectedSchemaVersion) {
    throw StateError(
      'Database schema version is $version, expected '
      '$expectedSchemaVersion. Open the current app once first.',
    );
  }

  final nowMs = now().toUtc().millisecondsSinceEpoch;
  var scheduleEntries = 0;
  var habits = 0;
  var habitDays = 0;
  var legacyDeactivated = 0;
  var legacyActive = 0;

  db.execute('PRAGMA foreign_keys = ON');
  db.execute('BEGIN');
  try {
    final insertEntry = db.prepare('''
      INSERT OR IGNORE INTO schedule_entries
        (id, title, description, day_of_week, specific_date_local,
         start_minute_of_day, end_minute_of_day, is_recurring, is_active,
         created_at_utc_ms, updated_at_utc_ms)
      VALUES (?, ?, ?, ?, NULL, ?, ?, 1, 1, ?, ?)
    ''');
    final insertHabit = db.prepare('''
      INSERT OR IGNORE INTO habits
        (id, name, description, is_active, created_at_utc_ms, updated_at_utc_ms)
      VALUES (?, ?, ?, 1, ?, ?)
    ''');
    final insertDay = db.prepare('''
      INSERT OR IGNORE INTO habit_schedule_days (id, habit_id, weekday)
      VALUES (?, ?, ?)
    ''');

    for (final entry in seedScheduleEntries) {
      for (final weekday in entry.weekdays) {
        insertEntry.execute([
          _id('$_version|${_entryKey(weekday, entry)}'),
          entry.title,
          entry.description,
          weekday,
          parseMinuteOfDay(entry.start),
          parseMinuteOfDay(entry.end),
          nowMs,
          nowMs,
        ]);
        scheduleEntries += db.updatedRows;
      }
    }

    for (final habit in seedHabits) {
      final habitId = _id('$_version|habit|${habit.name}');
      insertHabit.execute([
        habitId,
        habit.name,
        habit.description,
        nowMs,
        nowMs,
      ]);
      habits += db.updatedRows;
      for (final weekday in habit.weekdays) {
        insertDay.execute([
          _id('$_version|habit-day|${habit.name}|$weekday'),
          habitId,
          weekday,
        ]);
        habitDays += db.updatedRows;
      }
    }

    insertEntry.close();
    insertHabit.close();
    insertDay.close();

    for (final (table, ids) in [
      ('schedule_entries', legacyScheduleIds()),
      ('habits', legacyHabitIds()),
    ]) {
      final deactivate = db.prepare(
        'UPDATE $table SET is_active = 0, updated_at_utc_ms = ? '
        'WHERE id = ? AND is_active = 1',
      );
      final isActive = db.prepare(
        'SELECT 1 FROM $table WHERE id = ? AND is_active = 1',
      );
      for (final id in ids) {
        if (replacePrevious) {
          deactivate.execute([nowMs, id]);
          legacyDeactivated += db.updatedRows;
        } else if (isActive.select([id]).isNotEmpty) {
          legacyActive++;
        }
      }
      deactivate.close();
      isActive.close();
    }

    db.execute(dryRun ? 'ROLLBACK' : 'COMMIT');
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
  return SeedResult(
    scheduleEntries: scheduleEntries,
    habits: habits,
    habitDays: habitDays,
    legacyDeactivated: legacyDeactivated,
    legacyActive: legacyActive,
  );
}

void main(List<String> args) {
  final dryRun = args.contains('--dry-run');
  final replacePrevious = args.contains('--replace-previous-seed');
  final paths = args.where((a) => !a.startsWith('--')).toList();
  if (paths.length != 1) {
    stderr.writeln(
      'Usage: dart run tool/seed_routine.dart <path-to-lifeos.sqlite> '
      '[--dry-run] [--replace-previous-seed]',
    );
    exit(64);
  }
  final file = File(paths.single);
  if (!file.existsSync()) {
    stderr.writeln('File not found: ${file.path}');
    exit(66);
  }

  final db = sqlite3.open(file.path);
  try {
    final result = seedRoutine(
      db,
      dryRun: dryRun,
      replacePrevious: replacePrevious,
    );
    stdout.writeln(
      '${dryRun ? 'Dry run, nothing written. Would insert' : 'Inserted'}: '
      '${result.scheduleEntries} schedule entries, ${result.habits} habits, '
      '${result.habitDays} habit days.',
    );
    if (replacePrevious) {
      stdout.writeln(
        '${dryRun ? 'Would deactivate' : 'Deactivated'} '
        '${result.legacyDeactivated} rows from the previous seed.',
      );
    } else if (result.legacyActive > 0) {
      stdout.writeln(
        '${result.legacyActive} rows from the previous seed are still '
        'active. Run again with --replace-previous-seed to deactivate them.',
      );
    }
  } on StateError catch (e) {
    stderr.writeln(e.message);
    exit(1);
  } finally {
    db.close();
  }
}
