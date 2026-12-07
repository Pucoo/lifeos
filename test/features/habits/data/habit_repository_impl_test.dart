import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart' as db;
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/core/time/local_date_range.dart';
import 'package:lifeos/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:lifeos/features/habits/data/repositories/habit_repository_impl.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';
import 'package:lifeos/features/habits/domain/repositories/habit_repository.dart';

final _created = DateTime.utc(2026, 3, 1, 8);

Habit _habit(
  String id, {
  String? name,
  String? description,
  Set<int> weekdays = const {1, 3, 5},
  bool isActive = true,
}) => Habit(
  id: id,
  name: name ?? 'Habit $id',
  description: description,
  weekdays: weekdays,
  isActive: isActive,
  createdAt: _created,
  updatedAt: _created,
);

HabitLog _log(
  String id,
  String habitId,
  DateTime date, [
  HabitLogStatus status = HabitLogStatus.completed,
]) => HabitLog(
  id: id,
  habitId: habitId,
  date: date,
  status: status,
  loggedAt: DateTime.utc(2026, 3, 9, 7),
);

/// A data source whose every call fails with [error].
class _FailingDataSource implements HabitLocalDataSource {
  _FailingDataSource(this.error);

  final Object error;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #watchActiveHabits) {
      return Stream<List<HabitWithDays>>.error(error);
    }
    if (invocation.memberName == #watchLogs) {
      return Stream<List<db.HabitLog>>.error(error);
    }
    return Future<Never>.error(error);
  }
}

void main() {
  late db.AppDatabase database;
  late HabitRepository repository;
  var nextId = 0;

  setUp(() {
    nextId = 0;
    database = db.AppDatabase(NativeDatabase.memory());
    repository = HabitRepositoryImpl(
      HabitLocalDataSource(database),
      newId: () => 'day-${++nextId}',
    );
  });

  tearDown(() async {
    await database.close();
  });

  Future<List<int>> storedWeekdays(String habitId) async {
    final rows = await (database.select(
      database.habitScheduleDays,
    )..where((d) => d.habitId.equals(habitId))).get();
    return rows.map((r) => r.weekday).toList()..sort();
  }

  group('create and read', () {
    test('round-trips a habit with its weekdays', () async {
      await repository.createHabit(
        _habit('a', name: 'Read', description: 'Evening', weekdays: {7, 2, 4}),
      );

      final loaded = await repository.getHabit('a');

      expect(loaded.name, 'Read');
      expect(loaded.description, 'Evening');
      expect(loaded.weekdays, {2, 4, 7});
      expect(loaded.isActive, isTrue);
      expect(loaded.createdAt, _created);
      expect(loaded.updatedAt, _created);
      expect(await storedWeekdays('a'), [2, 4, 7]);
    });

    test('getHabit throws NotFoundFailure for an unknown id', () async {
      await expectLater(
        repository.getHabit('missing'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test(
      'a duplicate id throws DuplicateFailure and keeps one habit',
      () async {
        await repository.createHabit(_habit('a'));
        await expectLater(
          repository.createHabit(_habit('a', weekdays: {2})),
          throwsA(isA<DuplicateFailure>()),
        );
        expect(await storedWeekdays('a'), [1, 3, 5]);
      },
    );
  });

  group('watchHabits', () {
    test('lists active habits with weekdays ordered by name', () async {
      await repository.createHabit(_habit('1', name: 'run', weekdays: {2}));
      await repository.createHabit(_habit('2', name: 'Read', weekdays: {1, 3}));
      await repository.createHabit(_habit('3', name: 'Alpha', weekdays: {7}));
      await repository.createHabit(_habit('4', name: 'Old', isActive: false));

      final habits = await repository.watchHabits().first;

      expect(habits.map((h) => h.name), ['Alpha', 'Read', 'run']);
      expect(habits.map((h) => h.weekdays), [
        {7},
        {1, 3},
        {2},
      ]);
    });

    test('is empty when there are no habits', () async {
      expect(await repository.watchHabits().first, isEmpty);
    });

    test('emits again after a change', () async {
      final emissions = <List<String>>[];
      final subscription = repository.watchHabits().listen(
        (habits) => emissions.add([for (final h in habits) h.id]),
      );
      addTearDown(subscription.cancel);

      await pumpEventQueue();
      await repository.createHabit(_habit('a'));
      await pumpEventQueue();
      await repository.deactivateHabit('a', _created);
      await pumpEventQueue();

      expect(emissions.first, isEmpty);
      expect(emissions, contains(equals(['a'])));
      expect(emissions.last, isEmpty);
    });
  });

  group('update', () {
    test(
      'changes content and replaces weekdays, keeping unchanged rows',
      () async {
        await repository.createHabit(_habit('a', weekdays: {1, 3, 5}));
        final before = await (database.select(
          database.habitScheduleDays,
        )..where((d) => d.weekday.equals(3))).getSingle();

        await repository.updateHabit(
          Habit(
            id: 'a',
            name: 'Changed',
            description: 'New',
            weekdays: {3, 4},
            createdAt: DateTime.utc(2000),
            updatedAt: DateTime.utc(2026, 3, 5),
          ),
        );

        final loaded = await repository.getHabit('a');
        expect(loaded.name, 'Changed');
        expect(loaded.description, 'New');
        expect(loaded.weekdays, {3, 4});
        expect(loaded.createdAt, _created);
        expect(loaded.updatedAt, DateTime.utc(2026, 3, 5));
        expect(await storedWeekdays('a'), [3, 4]);

        final after = await (database.select(
          database.habitScheduleDays,
        )..where((d) => d.weekday.equals(3))).getSingle();
        expect(after.id, before.id);
      },
    );

    test('never reactivates an inactive habit', () async {
      await repository.createHabit(_habit('a'));
      await repository.deactivateHabit('a', _created);

      await repository.updateHabit(_habit('a', name: 'Changed'));

      expect((await repository.getHabit('a')).isActive, isFalse);
    });

    test('an unknown id throws NotFoundFailure and writes nothing', () async {
      await expectLater(
        repository.updateHabit(_habit('missing')),
        throwsA(isA<NotFoundFailure>()),
      );
      expect(await storedWeekdays('missing'), isEmpty);
    });

    test('keeps the logs of a day that is no longer scheduled', () async {
      await repository.createHabit(_habit('a', weekdays: {1}));
      await repository.saveLog(_log('l', 'a', DateTime(2026, 3, 9)));

      await repository.updateHabit(_habit('a', weekdays: {2}));

      final logs = await repository
          .watchLogs(LocalDateRange.week(DateTime(2026, 3, 9)))
          .first;
      expect(logs.map((l) => l.id), ['l']);
    });
  });

  group('deactivate', () {
    test('keeps the habit, its weekdays and its logs', () async {
      await repository.createHabit(_habit('a'));
      await repository.saveLog(_log('l', 'a', DateTime(2026, 3, 9)));

      await repository.deactivateHabit('a', DateTime.utc(2026, 3, 9, 7));

      final loaded = await repository.getHabit('a');
      expect(loaded.isActive, isFalse);
      expect(loaded.weekdays, {1, 3, 5});
      expect(loaded.updatedAt, DateTime.utc(2026, 3, 9, 7));
      expect(
        await repository
            .watchLogs(LocalDateRange.week(DateTime(2026, 3, 9)))
            .first,
        hasLength(1),
      );
    });

    test('an unknown id throws NotFoundFailure', () async {
      await expectLater(
        repository.deactivateHabit('missing', _created),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });

  group('logs', () {
    setUp(() async {
      await repository.createHabit(_habit('a'));
      await repository.createHabit(_habit('b'));
    });

    test('round-trips a log as a local date', () async {
      await repository.saveLog(
        _log('l', 'a', DateTime(2026, 3, 9, 18), HabitLogStatus.skipped),
      );

      final logs = await repository
          .watchLogs(LocalDateRange.week(DateTime(2026, 3, 9)))
          .first;

      expect(logs, hasLength(1));
      expect(logs.single.id, 'l');
      expect(logs.single.habitId, 'a');
      expect(logs.single.date, DateTime(2026, 3, 9));
      expect(logs.single.status, HabitLogStatus.skipped);
      expect(logs.single.loggedAt, DateTime.utc(2026, 3, 9, 7));
      final row = await database.select(database.habitLogs).getSingle();
      expect(row.localDate, '2026-03-09');
      expect(row.status, 'skipped');
    });

    test('saving the same habit and date updates, never duplicates', () async {
      await repository.saveLog(_log('first', 'a', DateTime(2026, 3, 9)));
      await repository.saveLog(
        HabitLog(
          id: 'second',
          habitId: 'a',
          date: DateTime(2026, 3, 9),
          status: HabitLogStatus.skipped,
          loggedAt: DateTime.utc(2026, 3, 9, 20),
        ),
      );

      final rows = await database.select(database.habitLogs).get();
      expect(rows, hasLength(1));
      expect(rows.single.id, 'first');
      expect(rows.single.status, 'skipped');
      expect(
        rows.single.loggedAtUtcMs,
        DateTime.utc(2026, 3, 9, 20).millisecondsSinceEpoch,
      );
    });

    test('two habits can log the same day', () async {
      await repository.saveLog(_log('1', 'a', DateTime(2026, 3, 9)));
      await repository.saveLog(_log('2', 'b', DateTime(2026, 3, 9)));

      expect(await database.select(database.habitLogs).get(), hasLength(2));
    });

    test('watchLogs includes both ends and excludes other dates', () async {
      await repository.saveLog(_log('before', 'a', DateTime(2026, 3, 8)));
      await repository.saveLog(_log('first', 'a', DateTime(2026, 3, 9)));
      await repository.saveLog(_log('last', 'a', DateTime(2026, 3, 15)));
      await repository.saveLog(_log('after', 'a', DateTime(2026, 3, 16)));

      final logs = await repository
          .watchLogs(LocalDateRange.week(DateTime(2026, 3, 9)))
          .first;

      expect(logs.map((l) => l.id).toSet(), {'first', 'last'});
    });

    test('watchLogs compares dates across a month boundary', () async {
      await repository.saveLog(_log('feb', 'a', DateTime(2026, 2, 28)));
      await repository.saveLog(_log('mar', 'a', DateTime(2026, 3, 1)));

      final logs = await repository
          .watchLogs(LocalDateRange.week(DateTime(2026, 2, 23)))
          .first;

      expect(logs.map((l) => l.id).toSet(), {'feb', 'mar'});
    });

    test('deleteLog removes only that habit and date', () async {
      await repository.saveLog(_log('1', 'a', DateTime(2026, 3, 9)));
      await repository.saveLog(_log('2', 'a', DateTime(2026, 3, 11)));
      await repository.saveLog(_log('3', 'b', DateTime(2026, 3, 9)));

      await repository.deleteLog('a', DateTime(2026, 3, 9, 12));

      final rows = await database.select(database.habitLogs).get();
      expect(rows.map((r) => r.id).toSet(), {'2', '3'});
    });

    test('deleteLog does nothing when there is no log', () async {
      await repository.deleteLog('a', DateTime(2026, 3, 9));
      expect(await database.select(database.habitLogs).get(), isEmpty);
    });

    test('a log for an unknown habit is a DatabaseFailure', () async {
      await expectLater(
        repository.saveLog(_log('l', 'missing', DateTime(2026, 3, 9))),
        throwsA(isA<DatabaseFailure>()),
      );
      expect(await database.select(database.habitLogs).get(), isEmpty);
    });
  });

  group('invalid stored data', () {
    test('an unknown log status is a DatabaseFailure', () async {
      await repository.createHabit(_habit('a'));
      await database
          .into(database.habitLogs)
          .insert(
            db.HabitLogsCompanion.insert(
              id: 'bad',
              habitId: 'a',
              localDate: '2026-03-09',
              status: 'mystery',
              loggedAtUtcMs: 1,
            ),
          );

      await expectLater(
        repository.watchLogs(LocalDateRange.week(DateTime(2026, 3, 9))).first,
        throwsA(isA<DatabaseFailure>()),
      );
    });

    test('a bad log date is a DatabaseFailure', () async {
      await repository.createHabit(_habit('a'));
      await database
          .into(database.habitLogs)
          .insert(
            db.HabitLogsCompanion.insert(
              id: 'bad',
              habitId: 'a',
              localDate: '2026-03-09',
              status: 'completed',
              loggedAtUtcMs: 1,
            ),
          );
      await (database.update(database.habitLogs)
            ..where((l) => l.id.equals('bad')))
          .write(const db.HabitLogsCompanion(localDate: Value('2026-02-30')));

      await expectLater(
        repository.watchLogs(LocalDateRange.week(DateTime(2026, 2, 23))).first,
        throwsA(isA<DatabaseFailure>()),
      );
    });

    test('an out-of-range weekday is a DatabaseFailure', () async {
      await repository.createHabit(_habit('a'));
      await database
          .into(database.habitScheduleDays)
          .insert(
            db.HabitScheduleDaysCompanion.insert(
              id: 'bad',
              habitId: 'a',
              weekday: 9,
            ),
          );

      await expectLater(
        repository.getHabit('a'),
        throwsA(isA<DatabaseFailure>()),
      );
    });
  });

  test('unexpected errors are not converted or swallowed', () async {
    final failing = HabitRepositoryImpl(_FailingDataSource(StateError('bug')));
    await expectLater(failing.getHabit('a'), throwsA(isA<StateError>()));
    await expectLater(failing.watchHabits().first, throwsA(isA<StateError>()));
  });
}
