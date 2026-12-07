// Migration tests for schema version 2 -> 3 (1.0 polish design section 11).
//
// The old database is built from test/fixtures/database/v2_schema.sql with
// PRAGMA user_version = 2, so opening an AppDatabase on it runs the real
// onUpgrade code.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart';
import 'package:lifeos/core/database/tables.dart';

import 'schema_test_helpers.dart';

const _v2Fixture = 'test/fixtures/database/v2_schema.sql';

const _v2Rows = <String>[
  "INSERT INTO tasks (id, title, description, priority, area, status, "
      "due_date_utc_ms, created_at_utc_ms, updated_at_utc_ms, "
      "completed_at_utc_ms) VALUES ('task-1', 'Write report', NULL, 'high', "
      "'work', 'done', 1767225600000, 1767000000000, 1767000000001, "
      "1767100000000)",
  "INSERT INTO tasks (id, title, status, created_at_utc_ms, "
      "updated_at_utc_ms) VALUES ('task-2', 'Plan week', 'todo', "
      "1767000000002, 1767000000003)",
  "INSERT INTO schedule_entries (id, title, description, day_of_week, "
      "specific_date_local, start_minute_of_day, end_minute_of_day, "
      "is_recurring, is_active, created_at_utc_ms, updated_at_utc_ms) "
      "VALUES ('entry-1', 'Football', NULL, 1, NULL, 1080, 1170, 1, 1, "
      "1767000000020, 1767000000021)",
  "INSERT INTO schedule_entries (id, title, description, day_of_week, "
      "specific_date_local, start_minute_of_day, end_minute_of_day, "
      "is_recurring, is_active, created_at_utc_ms, updated_at_utc_ms) "
      "VALUES ('entry-2', 'Dentist', 'Bring card', NULL, '2026-03-12', 600, "
      "660, 0, 0, 1767000000022, 1767000000023)",
  "INSERT INTO habits (id, name, description, is_active, created_at_utc_ms, "
      "updated_at_utc_ms) VALUES ('habit-1', 'English', NULL, 1, "
      "1767000000030, 1767000000030)",
  "INSERT INTO habit_schedule_days (id, habit_id, weekday) VALUES "
      "('hsd-1', 'habit-1', 1)",
  "INSERT INTO habit_logs (id, habit_id, local_date, status, "
      "logged_at_utc_ms) VALUES ('log-1', 'habit-1', '2026-03-02', "
      "'completed', 1767000000040)",
  "INSERT INTO weekly_reviews (id, week_start_local, notes, "
      "created_at_utc_ms, updated_at_utc_ms) VALUES ('review-1', "
      "'2026-03-02', 'Calm week', 1767000000050, 1767000000050)",
];

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(
      fixtureDatabase(fixturePath: _v2Fixture, userVersion: 2, seed: _v2Rows),
    );
  });

  tearDown(() => db.close());

  group('Migration v2 -> v3', () {
    test('upgrades user_version to 3', () async {
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.single, 3);
    });

    test('keeps every existing row and column value', () async {
      final tasks = await db
          .customSelect('SELECT * FROM tasks ORDER BY id')
          .get();
      expect(tasks.map((r) => r.data['id']), ['task-1', 'task-2']);
      expect(tasks.first.data['completed_at_utc_ms'], 1767100000000);
      expect(tasks.first.data['area'], 'work');

      final entries = await db
          .customSelect(
            'SELECT id, title, description, day_of_week, specific_date_local, '
            'start_minute_of_day, end_minute_of_day, is_recurring, is_active, '
            'created_at_utc_ms, updated_at_utc_ms FROM schedule_entries '
            'ORDER BY id',
          )
          .get();
      expect(entries.map((r) => r.data).toList(), [
        {
          'id': 'entry-1',
          'title': 'Football',
          'description': null,
          'day_of_week': 1,
          'specific_date_local': null,
          'start_minute_of_day': 1080,
          'end_minute_of_day': 1170,
          'is_recurring': 1,
          'is_active': 1,
          'created_at_utc_ms': 1767000000020,
          'updated_at_utc_ms': 1767000000021,
        },
        {
          'id': 'entry-2',
          'title': 'Dentist',
          'description': 'Bring card',
          'day_of_week': null,
          'specific_date_local': '2026-03-12',
          'start_minute_of_day': 600,
          'end_minute_of_day': 660,
          'is_recurring': 0,
          'is_active': 0,
          'created_at_utc_ms': 1767000000022,
          'updated_at_utc_ms': 1767000000023,
        },
      ]);

      expect(await db.select(db.habits).get(), hasLength(1));
      expect(await db.select(db.habitScheduleDays).get(), hasLength(1));
      expect(await db.select(db.habitLogs).get(), hasLength(1));
      final review = await db.select(db.weeklyReviews).getSingle();
      expect(review.notes, 'Calm week');
    });

    test('existing schedule entries have no reminder', () async {
      final entries = await db.select(db.scheduleEntries).get();
      expect(entries.map((e) => e.reminderOffsetMinutes), everyElement(isNull));
    });

    test('new tables are empty and writable', () async {
      expect(await db.select(db.captures).get(), isEmpty);
      expect(await db.select(db.dailyNotes).get(), isEmpty);
      expect(await db.select(db.dailyPriorities).get(), isEmpty);
      expect(await db.select(db.appSettings).get(), isEmpty);

      await db
          .into(db.captures)
          .insert(
            CapturesCompanion.insert(
              id: 'c-1',
              content: 'Ask about the invoice',
              createdAtUtcMs: 1,
              updatedAtUtcMs: 1,
            ),
          );
      final capture = await db.select(db.captures).getSingle();
      expect(capture.status, CaptureStatus.inbox);

      await db
          .into(db.dailyNotes)
          .insert(
            DailyNotesCompanion.insert(
              id: 'n-1',
              localDate: '2026-03-10',
              createdAtUtcMs: 1,
              updatedAtUtcMs: 1,
            ),
          );
      await db
          .into(db.appSettings)
          .insert(
            AppSettingsCompanion.insert(
              name: 'themeMode',
              value: 'dark',
              updatedAtUtcMs: 1,
            ),
          );
      expect(await db.select(db.dailyNotes).get(), hasLength(1));
      expect(await db.select(db.appSettings).get(), hasLength(1));
    });

    test('daily priorities enforce their keys and follow the task', () async {
      Future<void> insert(String id, String taskId, int position) => db
          .into(db.dailyPriorities)
          .insert(
            DailyPrioritiesCompanion.insert(
              id: id,
              localDate: '2026-03-11',
              taskId: taskId,
              position: position,
            ),
          );

      await insert('p-1', 'task-2', 1);
      await expectLater(
        insert('p-2', 'task-2', 2),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        insert('p-3', 'task-1', 1),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        insert('p-4', 'missing-task', 2),
        throwsA(isA<SqliteException>()),
      );

      await (db.delete(db.tasks)..where((t) => t.id.equals('task-2'))).go();
      expect(await db.select(db.dailyPriorities).get(), isEmpty);
    });

    test('keeps foreign keys on and old unique keys working', () async {
      final pragma = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(pragma.data.values.single, 1);
      await expectLater(
        db
            .into(db.habitLogs)
            .insert(
              HabitLogsCompanion.insert(
                id: 'log-dup',
                habitId: 'habit-1',
                localDate: '2026-03-02',
                status: HabitLogStatus.skipped,
                loggedAtUtcMs: 1,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('produces the same schema as a fresh v3 database', () async {
      final fresh = AppDatabase(NativeDatabase.memory());
      addTearDown(fresh.close);
      expect(await describeSchema(db), await describeSchema(fresh));
    });
  });
}
