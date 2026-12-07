import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart' as db;
import 'package:lifeos/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:lifeos/features/habits/data/repositories/habit_repository_impl.dart';
import 'package:lifeos/features/schedule/data/datasources/schedule_local_datasource.dart';
import 'package:lifeos/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../tool/seed_routine.dart';
import '../../tool/seed_routine_data.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('lifeos_seed_');
    file = File('${dir.path}/lifeos.sqlite');
    // A real, freshly created app database.
    final app = db.AppDatabase(NativeDatabase(file));
    await app.customSelect('SELECT 1').get();
    await app.close();
  });

  tearDown(() => dir.deleteSync(recursive: true));

  int count(Database raw, String table) =>
      raw.select('SELECT COUNT(*) FROM $table').first.values.first as int;

  final expectedEntries = seedScheduleEntries.fold<int>(
    0,
    (sum, e) => sum + e.weekdays.length,
  );
  final expectedDays = seedHabits.fold<int>(
    0,
    (sum, h) => sum + h.weekdays.length,
  );

  test('seed data is valid', () {
    for (final e in seedScheduleEntries) {
      final start = parseMinuteOfDay(e.start);
      final end = parseMinuteOfDay(e.end);
      expect(start, inInclusiveRange(0, 1439), reason: e.title);
      expect(end, inInclusiveRange(0, 1439), reason: e.title);
      expect(end, greaterThan(start), reason: e.title);
      expect(e.title.trim(), isNotEmpty);
      expect(e.title.length, lessThanOrEqualTo(200));
      expect(e.weekdays, everyElement(inInclusiveRange(1, 7)));
    }
    for (final h in seedHabits) {
      expect(h.name.trim(), isNotEmpty);
      expect(h.weekdays, isNotEmpty);
      expect(h.weekdays, everyElement(inInclusiveRange(1, 7)));
    }
  });

  test('inserts everything and the app repositories can read it', () async {
    final raw = sqlite3.open(file.path);
    final result = seedRoutine(raw, now: () => DateTime.utc(2026, 3, 1));
    expect(result.scheduleEntries, expectedEntries);
    expect(result.habits, seedHabits.length);
    expect(result.habitDays, expectedDays);
    raw.close();

    final app = db.AppDatabase(NativeDatabase(file));
    addTearDown(app.close);
    final schedule = ScheduleRepositoryImpl(ScheduleLocalDataSource(app));
    final monday = await schedule
        .watchScheduleForDate(DateTime(2026, 3, 9))
        .first;
    expect(monday.map((e) => e.title), contains('Football'));
    expect(monday.map((e) => e.title), isNot(contains('Badminton')));

    final habits = await HabitRepositoryImpl(
      HabitLocalDataSource(app),
    ).watchHabits().first;
    expect(habits.length, seedHabits.length);
    final mealPrep = habits.singleWhere((h) => h.name == 'Daily meal prep');
    expect(mealPrep.weekdays, {1, 2, 3, 4, 5, 7});
  });

  test('each weekday has no overlapping blocks within 06:00-23:00', () {
    for (var weekday = 1; weekday <= 7; weekday++) {
      final day =
          seedScheduleEntries
              .where((e) => e.weekdays.contains(weekday))
              .toList()
            ..sort(
              (a, b) => parseMinuteOfDay(
                a.start,
              ).compareTo(parseMinuteOfDay(b.start)),
            );
      expect(day, isNotEmpty, reason: 'weekday $weekday');
      expect(
        parseMinuteOfDay(day.first.start),
        greaterThanOrEqualTo(6 * 60),
        reason: 'weekday $weekday',
      );
      expect(
        parseMinuteOfDay(day.last.end),
        lessThanOrEqualTo(23 * 60),
        reason: 'weekday $weekday',
      );
      for (var i = 1; i < day.length; i++) {
        expect(
          parseMinuteOfDay(day[i].start),
          greaterThanOrEqualTo(parseMinuteOfDay(day[i - 1].end)),
          reason: 'weekday $weekday: ${day[i - 1].title} / ${day[i].title}',
        );
      }
    }
  });

  test('matches the fixed points of the approved schedule', () {
    bool has(int weekday, String start, String end, String title) =>
        seedScheduleEntries.any(
          (e) =>
              e.weekdays.contains(weekday) &&
              e.start == start &&
              e.end == end &&
              e.title == title,
        );
    expect(has(1, '18:00', '19:30', 'Football'), isTrue);
    expect(has(3, '17:30', '19:30', 'Badminton'), isTrue);
    expect(has(2, '19:30', '20:45', 'Coding / LifeOS'), isTrue);
    expect(has(4, '19:30', '20:45', 'Content: TikTok / YouTube'), isTrue);
    expect(has(7, '19:15', '20:00', 'Weekly Review'), isTrue);
    for (final weekday in [1, 2, 3, 4, 5]) {
      expect(has(weekday, '06:30', '07:00', 'English'), isTrue);
      expect(has(weekday, '22:30', '23:00', 'Get ready for bed'), isTrue);
    }
  });

  test('current seed ids never collide with legacy seed ids', () {
    final legacy = {...legacyScheduleIds(), ...legacyHabitIds()};
    expect(currentScheduleIds().where(legacy.contains), isEmpty);
    expect(currentHabitIds().where(legacy.contains), isEmpty);
  });

  group('previous seed', () {
    // Simulates a database seeded with the legacy seed: rows with the
    // legacy ids, plus one habit log that must survive.
    void insertLegacy(Database raw) {
      final entry = raw.prepare('''
        INSERT INTO schedule_entries
          (id, title, day_of_week, start_minute_of_day, end_minute_of_day,
           is_recurring, is_active, created_at_utc_ms, updated_at_utc_ms)
        VALUES (?, 'old', 1, 0, 1, 1, 1, 0, 0)
      ''');
      for (final id in legacyScheduleIds()) {
        entry.execute([id]);
      }
      entry.close();
      final habit = raw.prepare('''
        INSERT INTO habits
          (id, name, is_active, created_at_utc_ms, updated_at_utc_ms)
        VALUES (?, 'old', 1, 0, 0)
      ''');
      for (final id in legacyHabitIds()) {
        habit.execute([id]);
      }
      habit.close();
      raw.execute(
        "INSERT INTO habit_logs (id, habit_id, local_date, status, "
        "logged_at_utc_ms) VALUES ('log-1', ?, '2026-03-02', 'completed', 0)",
        [legacyHabitIds().first],
      );
    }

    int activeOld(Database raw) =>
        raw
                .select(
                  "SELECT COUNT(*) FROM schedule_entries "
                  "WHERE title = 'old' AND is_active = 1",
                )
                .first
                .values
                .first
            as int;

    final legacyRows =
        legacyScheduleIds().toSet().length + legacyHabitIds().toSet().length;

    test('without the flag it is left alone and reported', () {
      final raw = sqlite3.open(file.path);
      addTearDown(raw.close);
      insertLegacy(raw);
      final result = seedRoutine(raw);
      expect(result.legacyActive, legacyRows);
      expect(result.legacyDeactivated, 0);
      expect(activeOld(raw), legacyScheduleIds().toSet().length);
    });

    test('--replace-previous-seed deactivates it and keeps logs', () {
      final raw = sqlite3.open(file.path);
      addTearDown(raw.close);
      insertLegacy(raw);
      final result = seedRoutine(raw, replacePrevious: true);
      expect(result.legacyDeactivated, legacyRows);
      expect(activeOld(raw), 0);
      expect(count(raw, 'habit_logs'), 1);
      expect(
        count(raw, 'schedule_entries'),
        legacyScheduleIds().toSet().length + expectedEntries,
      );
      final again = seedRoutine(raw, replacePrevious: true);
      expect(again.legacyDeactivated, 0);
    });

    test('dry run with the flag changes nothing', () {
      final raw = sqlite3.open(file.path);
      addTearDown(raw.close);
      insertLegacy(raw);
      final result = seedRoutine(raw, replacePrevious: true, dryRun: true);
      expect(result.legacyDeactivated, legacyRows);
      expect(activeOld(raw), legacyScheduleIds().toSet().length);
    });
  });

  test('running twice inserts nothing the second time', () {
    final raw = sqlite3.open(file.path);
    addTearDown(raw.close);
    seedRoutine(raw);
    final second = seedRoutine(raw);
    expect(second.scheduleEntries, 0);
    expect(second.habits, 0);
    expect(second.habitDays, 0);
    expect(count(raw, 'schedule_entries'), expectedEntries);
    expect(count(raw, 'habits'), seedHabits.length);
  });

  test('dry run reports counts but stores nothing', () {
    final raw = sqlite3.open(file.path);
    addTearDown(raw.close);
    final result = seedRoutine(raw, dryRun: true);
    expect(result.scheduleEntries, expectedEntries);
    expect(count(raw, 'schedule_entries'), 0);
    expect(count(raw, 'habits'), 0);
  });

  test('refuses a database with another schema version', () {
    final raw = sqlite3.open(file.path)..execute('PRAGMA user_version = 1');
    addTearDown(raw.close);
    expect(() => seedRoutine(raw), throwsStateError);
  });
}
