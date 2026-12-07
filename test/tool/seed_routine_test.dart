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
    final exercise = habits.singleWhere((h) => h.name == 'Exercise');
    expect(exercise.weekdays, {1, 3, 5});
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
