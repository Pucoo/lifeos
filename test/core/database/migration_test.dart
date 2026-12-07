// Migration tests from schema version 1 to the current version (design.md
// section 4.2 and 10). Version 2 to 3 is in migration_v2_test.dart.
//
// Old databases are built from the hand-built SQL fixture
// test/fixtures/database/v1_schema.sql with PRAGMA user_version = 1, so
// opening an AppDatabase on them runs the real onUpgrade code.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart';
import 'package:lifeos/core/database/tables.dart';

import 'schema_test_helpers.dart';

const _v1Fixture = 'test/fixtures/database/v1_schema.sql';

/// One v1 task row in every status, with every column populated in at least
/// one row and nullable columns left NULL in others.
const _v1Tasks = <Map<String, Object?>>[
  {
    'id': 'task-todo',
    'title': 'Plan sprint',
    'description': 'Pick the next stories',
    'priority': 'high',
    'area': 'work',
    'status': 'todo',
    'due_date_utc_ms': 1767225600000,
    'created_at_utc_ms': 1767000000000,
    'updated_at_utc_ms': 1767000000001,
  },
  {
    'id': 'task-in-progress',
    'title': 'Learn Drift migrations',
    'description': null,
    'priority': 'medium',
    'area': 'learning',
    'status': 'inProgress',
    'due_date_utc_ms': null,
    'created_at_utc_ms': 1767000000002,
    'updated_at_utc_ms': 1767000000003,
  },
  {
    'id': 'task-done',
    'title': 'Ship v1',
    'description': 'Released before completedAt existed',
    'priority': 'low',
    'area': null,
    'status': 'done',
    'due_date_utc_ms': 1767312000000,
    'created_at_utc_ms': 1767000000004,
    'updated_at_utc_ms': 1767000000005,
  },
  {
    'id': 'task-archived',
    'title': 'Old idea',
    'description': null,
    'priority': 'medium',
    'area': 'personal',
    'status': 'archived',
    'due_date_utc_ms': null,
    'created_at_utc_ms': 1767000000006,
    'updated_at_utc_ms': 1767000000007,
  },
];

String _sqlLiteral(Object? value) => switch (value) {
  null => 'NULL',
  int v => '$v',
  String v => "'${v.replaceAll("'", "''")}'",
  _ => throw ArgumentError('Unsupported value $value'),
};

String _insert(String table, Map<String, Object?> row) {
  final columns = row.keys.map((c) => '"$c"').join(', ');
  final values = row.values.map(_sqlLiteral).join(', ');
  return 'INSERT INTO "$table" ($columns) VALUES ($values)';
}

/// v1 rows in the other tables, so the upgrade is checked against a
/// database that uses foreign keys and unique constraints.
final _v1OtherRows = <String>[
  for (final task in _v1Tasks) _insert('tasks', task),
  _insert('habits', {
    'id': 'habit-1',
    'name': 'Read',
    'description': null,
    'is_active': 1,
    'created_at_utc_ms': 1767000000010,
    'updated_at_utc_ms': 1767000000010,
  }),
  _insert('habit_schedule_days', {
    'id': 'hsd-1',
    'habit_id': 'habit-1',
    'weekday': 1,
  }),
  _insert('habit_logs', {
    'id': 'log-1',
    'habit_id': 'habit-1',
    'local_date': '2026-01-05',
    'status': 'completed',
    'logged_at_utc_ms': 1767600000000,
  }),
  _insert('weekly_reviews', {
    'id': 'review-1',
    'week_start_local': '2026-01-05',
    'notes': 'Good week',
    'created_at_utc_ms': 1767600000000,
    'updated_at_utc_ms': 1767600000000,
  }),
  _insert('schedule_entries', {
    'id': 'entry-1',
    'title': 'Gym',
    'description': null,
    'day_of_week': 2,
    'specific_date_local': null,
    'start_minute_of_day': 420,
    'end_minute_of_day': 480,
    'is_recurring': 1,
    'is_active': 1,
    'created_at_utc_ms': 1767000000020,
    'updated_at_utc_ms': 1767000000020,
  }),
];

AppDatabase _openUpgradedV1() => AppDatabase(
  fixtureDatabase(fixturePath: _v1Fixture, userVersion: 1, seed: _v1OtherRows),
);

void main() {
  late AppDatabase db;

  setUp(() {
    db = _openUpgradedV1();
  });

  tearDown(() async {
    await db.close();
  });

  group('Migration v1 -> v2', () {
    test('upgrades user_version to the current version', () async {
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.single, db.schemaVersion);
    });

    test('keeps existing tasks in all four statuses', () async {
      final tasks = await db.select(db.tasks).get();
      expect(tasks.map((t) => t.status).toSet(), {
        TaskStatus.todo,
        TaskStatus.inProgress,
        TaskStatus.done,
        TaskStatus.archived,
      });
      expect(tasks, hasLength(_v1Tasks.length));
    });

    test('leaves every existing task column unchanged', () async {
      final rows = await db
          .customSelect(
            'SELECT id, title, description, priority, area, status, '
            'due_date_utc_ms, created_at_utc_ms, updated_at_utc_ms '
            'FROM tasks ORDER BY id',
          )
          .get();
      final expected = [..._v1Tasks]
        ..sort((a, b) => (a['id']! as String).compareTo(b['id']! as String));
      expect(rows.map((r) => r.data).toList(), expected);
    });

    test('sets completedAtUtcMs to null for every existing task, '
        'including done tasks', () async {
      final tasks = await db.select(db.tasks).get();
      expect(tasks.map((t) => t.completedAtUtcMs), everyElement(isNull));

      final done = tasks.singleWhere((t) => t.id == 'task-done');
      expect(done.status, TaskStatus.done);
      expect(done.completedAtUtcMs, isNull);
    });

    test('keeps rows in the other tables', () async {
      expect(await db.select(db.habits).get(), hasLength(1));
      expect(await db.select(db.habitScheduleDays).get(), hasLength(1));
      expect(await db.select(db.habitLogs).get(), hasLength(1));
      expect(await db.select(db.weeklyReviews).get(), hasLength(1));
      expect(await db.select(db.scheduleEntries).get(), hasLength(1));
    });

    test('writes and reads a non-null completion timestamp', () async {
      const completedAt = 1767700000000;
      await (db.update(db.tasks)..where((t) => t.id.equals('task-done'))).write(
        const TasksCompanion(completedAtUtcMs: Value(completedAt)),
      );

      await db
          .into(db.tasks)
          .insert(
            TasksCompanion.insert(
              id: 'task-new',
              title: 'Created after upgrade',
              status: const Value(TaskStatus.done),
              createdAtUtcMs: 1767700000001,
              updatedAtUtcMs: 1767700000001,
              completedAtUtcMs: const Value(1767700000002),
            ),
          );

      final updated = await (db.select(
        db.tasks,
      )..where((t) => t.id.equals('task-done'))).getSingle();
      final inserted = await (db.select(
        db.tasks,
      )..where((t) => t.id.equals('task-new'))).getSingle();
      expect(updated.completedAtUtcMs, completedAt);
      expect(updated.title, 'Ship v1');
      expect(inserted.completedAtUtcMs, 1767700000002);
      expect(inserted.priority, TaskPriority.medium);
    });

    test('keeps foreign keys enabled and enforced', () async {
      final pragma = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(pragma.data.values.single, 1);

      await expectLater(
        db
            .into(db.habitLogs)
            .insert(
              HabitLogsCompanion.insert(
                id: 'log-orphan',
                habitId: 'missing-habit',
                localDate: '2026-01-06',
                status: HabitLogStatus.completed,
                loggedAtUtcMs: 1767700000000,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );

      // ON DELETE CASCADE still removes children of a migrated habit.
      await (db.delete(db.habits)..where((h) => h.id.equals('habit-1'))).go();
      expect(await db.select(db.habitScheduleDays).get(), isEmpty);
      expect(await db.select(db.habitLogs).get(), isEmpty);
    });

    test('keeps existing unique constraints', () async {
      await expectLater(
        db
            .into(db.habitScheduleDays)
            .insert(
              HabitScheduleDaysCompanion.insert(
                id: 'hsd-dup',
                habitId: 'habit-1',
                weekday: 1,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        db
            .into(db.habitLogs)
            .insert(
              HabitLogsCompanion.insert(
                id: 'log-dup',
                habitId: 'habit-1',
                localDate: '2026-01-05',
                status: HabitLogStatus.skipped,
                loggedAtUtcMs: 1767700000000,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        db
            .into(db.weeklyReviews)
            .insert(
              WeeklyReviewsCompanion.insert(
                id: 'review-dup',
                weekStartLocal: '2026-01-05',
                createdAtUtcMs: 1767700000000,
                updatedAtUtcMs: 1767700000000,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        db
            .into(db.tasks)
            .insert(
              TasksCompanion.insert(
                id: 'task-todo',
                title: 'Duplicate primary key',
                createdAtUtcMs: 1767700000000,
                updatedAtUtcMs: 1767700000000,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('produces the same schema as a fresh database', () async {
      final fresh = AppDatabase(NativeDatabase.memory());
      addTearDown(fresh.close);

      // Columns, defaults, nullability, primary and foreign keys, unique
      // and non-unique indexes, CHECK clauses (in the CREATE statements)
      // and index definitions must all match.
      final freshSchema = await describeSchema(fresh);
      final upgradedSchema = await describeSchema(db);
      expect(upgradedSchema, freshSchema);
    });
  });
}
