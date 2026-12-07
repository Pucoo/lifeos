import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart';
import 'package:lifeos/core/database/tables.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

int _nowMs() => DateTime.now().toUtc().millisecondsSinceEpoch;

void main() {
  late AppDatabase db;

  setUp(() {
    // A fresh in-memory database per test: fast, isolated, and it exercises
    // the same beforeOpen/foreign-key setup as the real app database.
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Tasks (requirement 2.6: task changes persist locally)', () {
    test('creates and reads a task', () async {
      final id = _uuid.v4();
      final now = _nowMs();
      await db
          .into(db.tasks)
          .insert(
            TasksCompanion.insert(
              id: id,
              title: 'Write project report',
              createdAtUtcMs: now,
              updatedAtUtcMs: now,
            ),
          );

      final rows = await db.select(db.tasks).get();
      expect(rows, hasLength(1));
      expect(rows.single.title, 'Write project report');
      expect(rows.single.status, TaskStatus.todo);
      expect(rows.single.priority, TaskPriority.medium);
    });

    test('updates status and archives a task', () async {
      final id = _uuid.v4();
      final now = _nowMs();
      await db
          .into(db.tasks)
          .insert(
            TasksCompanion.insert(
              id: id,
              title: 'Review PR',
              createdAtUtcMs: now,
              updatedAtUtcMs: now,
            ),
          );

      await (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(status: const Value(TaskStatus.inProgress)),
      );
      var task = await (db.select(
        db.tasks,
      )..where((t) => t.id.equals(id))).getSingle();
      expect(task.status, TaskStatus.inProgress);

      await (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(status: const Value(TaskStatus.archived)),
      );
      task = await (db.select(
        db.tasks,
      )..where((t) => t.id.equals(id))).getSingle();
      expect(task.status, TaskStatus.archived);
    });
  });

  group('ScheduleEntries (requirement 3.5: end after start)', () {
    test('stores a weekly recurring entry', () async {
      final id = _uuid.v4();
      final now = _nowMs();
      await db
          .into(db.scheduleEntries)
          .insert(
            ScheduleEntriesCompanion.insert(
              id: id,
              title: 'Gym',
              dayOfWeek: const Value(1),
              startMinuteOfDay: 6 * 60,
              endMinuteOfDay: 7 * 60,
              isRecurring: true,
              createdAtUtcMs: now,
              updatedAtUtcMs: now,
            ),
          );

      final entry = await (db.select(
        db.scheduleEntries,
      )..where((e) => e.id.equals(id))).getSingle();
      expect(entry.isRecurring, isTrue);
      expect(entry.dayOfWeek, 1);
      expect(entry.endMinuteOfDay > entry.startMinuteOfDay, isTrue);
    });

    test('stores a one-time entry with a specific local date', () async {
      final id = _uuid.v4();
      final now = _nowMs();
      await db
          .into(db.scheduleEntries)
          .insert(
            ScheduleEntriesCompanion.insert(
              id: id,
              title: 'Dentist appointment',
              specificDateLocal: const Value('2026-02-10'),
              startMinuteOfDay: 9 * 60,
              endMinuteOfDay: 9 * 60 + 30,
              isRecurring: false,
              createdAtUtcMs: now,
              updatedAtUtcMs: now,
            ),
          );

      final entry = await (db.select(
        db.scheduleEntries,
      )..where((e) => e.id.equals(id))).getSingle();
      expect(entry.isRecurring, isFalse);
      expect(entry.specificDateLocal, '2026-02-10');
    });
  });

  group(
    'Habits and habit schedule days (requirement 4.2 + unique constraint)',
    () {
      test('links a habit to scheduled weekdays', () async {
        final habitId = _uuid.v4();
        final now = _nowMs();
        await db
            .into(db.habits)
            .insert(
              HabitsCompanion.insert(
                id: habitId,
                name: 'Read 20 minutes',
                createdAtUtcMs: now,
                updatedAtUtcMs: now,
              ),
            );

        await db
            .into(db.habitScheduleDays)
            .insert(
              HabitScheduleDaysCompanion.insert(
                id: _uuid.v4(),
                habitId: habitId,
                weekday: 1,
              ),
            );

        final days = await (db.select(
          db.habitScheduleDays,
        )..where((d) => d.habitId.equals(habitId))).get();
        expect(days, hasLength(1));
        expect(days.single.weekday, 1);
      });

      test(
        'rejects a duplicate (habitId, weekday) pair (unique constraint)',
        () async {
          final habitId = _uuid.v4();
          final now = _nowMs();
          await db
              .into(db.habits)
              .insert(
                HabitsCompanion.insert(
                  id: habitId,
                  name: 'Meditate',
                  createdAtUtcMs: now,
                  updatedAtUtcMs: now,
                ),
              );

          await db
              .into(db.habitScheduleDays)
              .insert(
                HabitScheduleDaysCompanion.insert(
                  id: _uuid.v4(),
                  habitId: habitId,
                  weekday: 3,
                ),
              );

          expect(
            () => db
                .into(db.habitScheduleDays)
                .insert(
                  HabitScheduleDaysCompanion.insert(
                    id: _uuid.v4(),
                    habitId: habitId,
                    weekday: 3,
                  ),
                ),
            throwsA(isA<Exception>()),
          );
        },
      );

      test(
        'rejects a habit schedule day referencing a non-existent habit (foreign key)',
        () async {
          expect(
            () => db
                .into(db.habitScheduleDays)
                .insert(
                  HabitScheduleDaysCompanion.insert(
                    id: _uuid.v4(),
                    habitId: _uuid.v4(),
                    weekday: 1,
                  ),
                ),
            throwsA(isA<Exception>()),
          );
        },
      );

      test(
        'deletes schedule days when the parent habit is deleted (cascade)',
        () async {
          final habitId = _uuid.v4();
          final now = _nowMs();
          await db
              .into(db.habits)
              .insert(
                HabitsCompanion.insert(
                  id: habitId,
                  name: 'Stretch',
                  createdAtUtcMs: now,
                  updatedAtUtcMs: now,
                ),
              );
          await db
              .into(db.habitScheduleDays)
              .insert(
                HabitScheduleDaysCompanion.insert(
                  id: _uuid.v4(),
                  habitId: habitId,
                  weekday: 2,
                ),
              );

          await (db.delete(db.habits)..where((h) => h.id.equals(habitId))).go();

          final days = await (db.select(
            db.habitScheduleDays,
          )..where((d) => d.habitId.equals(habitId))).get();
          expect(days, isEmpty);
        },
      );
    },
  );

  group('HabitLogs (requirement 4.4: no duplicate logs per habit/date)', () {
    late String habitId;

    setUp(() async {
      habitId = _uuid.v4();
      final now = _nowMs();
      await db
          .into(db.habits)
          .insert(
            HabitsCompanion.insert(
              id: habitId,
              name: 'Drink water',
              createdAtUtcMs: now,
              updatedAtUtcMs: now,
            ),
          );
    });

    test('logs a completion for a local date', () async {
      await db
          .into(db.habitLogs)
          .insert(
            HabitLogsCompanion.insert(
              id: _uuid.v4(),
              habitId: habitId,
              localDate: '2026-02-10',
              status: HabitLogStatus.completed,
              loggedAtUtcMs: _nowMs(),
            ),
          );

      final logs = await (db.select(
        db.habitLogs,
      )..where((l) => l.habitId.equals(habitId))).get();
      expect(logs, hasLength(1));
      expect(logs.single.status, HabitLogStatus.completed);
    });

    test('rejects a second log for the same habit and date', () async {
      await db
          .into(db.habitLogs)
          .insert(
            HabitLogsCompanion.insert(
              id: _uuid.v4(),
              habitId: habitId,
              localDate: '2026-02-11',
              status: HabitLogStatus.completed,
              loggedAtUtcMs: _nowMs(),
            ),
          );

      expect(
        () => db
            .into(db.habitLogs)
            .insert(
              HabitLogsCompanion.insert(
                id: _uuid.v4(),
                habitId: habitId,
                localDate: '2026-02-11',
                status: HabitLogStatus.skipped,
                loggedAtUtcMs: _nowMs(),
              ),
            ),
        throwsA(isA<Exception>()),
      );
    });

    test('allows logs for the same habit on different dates', () async {
      await db
          .into(db.habitLogs)
          .insert(
            HabitLogsCompanion.insert(
              id: _uuid.v4(),
              habitId: habitId,
              localDate: '2026-02-12',
              status: HabitLogStatus.completed,
              loggedAtUtcMs: _nowMs(),
            ),
          );
      await db
          .into(db.habitLogs)
          .insert(
            HabitLogsCompanion.insert(
              id: _uuid.v4(),
              habitId: habitId,
              localDate: '2026-02-13',
              status: HabitLogStatus.skipped,
              loggedAtUtcMs: _nowMs(),
            ),
          );

      final logs = await (db.select(
        db.habitLogs,
      )..where((l) => l.habitId.equals(habitId))).get();
      expect(logs, hasLength(2));
    });
  });

  group('WeeklyReviews (requirement 5.4 + unique weekStart)', () {
    test('creates a weekly review with notes', () async {
      final id = _uuid.v4();
      final now = _nowMs();
      await db
          .into(db.weeklyReviews)
          .insert(
            WeeklyReviewsCompanion.insert(
              id: id,
              weekStartLocal: '2026-02-09',
              notes: const Value('Good week overall.'),
              createdAtUtcMs: now,
              updatedAtUtcMs: now,
            ),
          );

      final review = await (db.select(
        db.weeklyReviews,
      )..where((r) => r.id.equals(id))).getSingle();
      expect(review.notes, 'Good week overall.');
    });

    test('rejects a second review for the same weekStartLocal', () async {
      final now = _nowMs();
      await db
          .into(db.weeklyReviews)
          .insert(
            WeeklyReviewsCompanion.insert(
              id: _uuid.v4(),
              weekStartLocal: '2026-02-16',
              createdAtUtcMs: now,
              updatedAtUtcMs: now,
            ),
          );

      expect(
        () => db
            .into(db.weeklyReviews)
            .insert(
              WeeklyReviewsCompanion.insert(
                id: _uuid.v4(),
                weekStartLocal: '2026-02-16',
                createdAtUtcMs: now,
                updatedAtUtcMs: now,
              ),
            ),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('Schema', () {
    test('opens at the current schema version with all tables', () async {
      expect(db.schemaVersion, 3);
      // A simple smoke check that every declared table is queryable, i.e.
      // onCreate ran m.createAll() successfully for the full schema.
      await db.select(db.tasks).get();
      await db.select(db.scheduleEntries).get();
      await db.select(db.habits).get();
      await db.select(db.habitScheduleDays).get();
      await db.select(db.habitLogs).get();
      await db.select(db.weeklyReviews).get();
      await db.select(db.captures).get();
      await db.select(db.dailyNotes).get();
      await db.select(db.dailyPriorities).get();
      await db.select(db.appSettings).get();
    });
  });
}
