import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart' as db;
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/schedule/data/datasources/schedule_local_datasource.dart';
import 'package:lifeos/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/schedule/domain/repositories/schedule_repository.dart';

final _created = DateTime.utc(2026, 3, 1, 8);

ScheduleEntry _recurring(
  String id, {
  String? title,
  String? description,
  int weekday = DateTime.tuesday,
  int start = 540,
  int end = 600,
  bool isActive = true,
}) => ScheduleEntry(
  id: id,
  title: title ?? 'Entry $id',
  description: description,
  kind: ScheduleKind.recurring,
  weekday: weekday,
  startMinuteOfDay: start,
  endMinuteOfDay: end,
  isActive: isActive,
  createdAt: _created,
  updatedAt: _created,
);

ScheduleEntry _oneTime(
  String id, {
  String? title,
  required DateTime date,
  int start = 540,
  int end = 600,
  bool isActive = true,
}) => ScheduleEntry(
  id: id,
  title: title ?? 'Entry $id',
  kind: ScheduleKind.oneTime,
  date: date,
  startMinuteOfDay: start,
  endMinuteOfDay: end,
  isActive: isActive,
  createdAt: _created,
  updatedAt: _created,
);

/// A data source whose every call fails with [error].
class _FailingDataSource implements ScheduleLocalDataSource {
  _FailingDataSource(this.error);

  final Object error;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #watchForDate ||
        invocation.memberName == #watchBetween) {
      return Stream<List<db.ScheduleEntry>>.error(error);
    }
    return Future<Never>.error(error);
  }
}

void main() {
  late db.AppDatabase database;
  late ScheduleRepository repository;

  setUp(() {
    database = db.AppDatabase(NativeDatabase.memory());
    repository = ScheduleRepositoryImpl(ScheduleLocalDataSource(database));
  });

  tearDown(() async {
    await database.close();
  });

  group('create and read', () {
    test('round-trips a recurring entry', () async {
      final entry = _recurring(
        'a',
        title: 'Standup',
        description: 'Room 4',
        weekday: DateTime.friday,
        start: 0,
        end: 1439,
      );

      await repository.createEntry(entry);
      final loaded = await repository.getEntry('a');

      expect(loaded.title, 'Standup');
      expect(loaded.description, 'Room 4');
      expect(loaded.kind, ScheduleKind.recurring);
      expect(loaded.weekday, DateTime.friday);
      expect(loaded.date, isNull);
      expect(loaded.startMinuteOfDay, 0);
      expect(loaded.endMinuteOfDay, 1439);
      expect(loaded.isActive, isTrue);
      expect(loaded.createdAt, _created);
      expect(loaded.updatedAt, _created);
    });

    test('round-trips a one-time entry as a local date', () async {
      await repository.createEntry(
        _oneTime('a', date: DateTime(2026, 3, 5, 18)),
      );

      final loaded = await repository.getEntry('a');
      expect(loaded.kind, ScheduleKind.oneTime);
      expect(loaded.date, DateTime(2026, 3, 5));
      expect(loaded.weekday, isNull);

      final row = await (database.select(
        database.scheduleEntries,
      )..where((e) => e.id.equals('a'))).getSingle();
      expect(row.specificDateLocal, '2026-03-05');
      expect(row.dayOfWeek, isNull);
      expect(row.isRecurring, isFalse);
    });

    test('getEntry throws NotFoundFailure for an unknown id', () async {
      await expectLater(
        repository.getEntry('missing'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('a duplicate id throws DuplicateFailure', () async {
      await repository.createEntry(_recurring('a'));
      await expectLater(
        repository.createEntry(_recurring('a')),
        throwsA(isA<DuplicateFailure>()),
      );
    });
  });

  group('update and deactivate', () {
    test('updateEntry changes content and never reactivates', () async {
      await repository.createEntry(_recurring('a'));
      await repository.deactivateEntry('a', DateTime.utc(2026, 3, 2));

      await repository.updateEntry(
        _oneTime(
          'a',
          title: 'Changed',
          date: DateTime(2026, 4, 1),
          start: 100,
          end: 200,
        ),
      );

      final loaded = await repository.getEntry('a');
      expect(loaded.title, 'Changed');
      expect(loaded.kind, ScheduleKind.oneTime);
      expect(loaded.date, DateTime(2026, 4, 1));
      expect(loaded.weekday, isNull);
      expect(loaded.startMinuteOfDay, 100);
      expect(loaded.endMinuteOfDay, 200);
      expect(loaded.isActive, isFalse);
      expect(loaded.createdAt, _created);
    });

    test('updateEntry from one-time to recurring clears the date', () async {
      await repository.createEntry(_oneTime('a', date: DateTime(2026, 3, 5)));

      await repository.updateEntry(_recurring('a', weekday: DateTime.sunday));

      final loaded = await repository.getEntry('a');
      expect(loaded.kind, ScheduleKind.recurring);
      expect(loaded.weekday, DateTime.sunday);
      expect(loaded.date, isNull);
    });

    test('deactivateEntry keeps the row and sets updatedAt', () async {
      await repository.createEntry(_recurring('a'));

      await repository.deactivateEntry('a', DateTime.utc(2026, 3, 9, 7));

      final loaded = await repository.getEntry('a');
      expect(loaded.isActive, isFalse);
      expect(loaded.title, 'Entry a');
      expect(loaded.updatedAt, DateTime.utc(2026, 3, 9, 7));
    });

    test('unknown ids throw NotFoundFailure', () async {
      await expectLater(
        repository.updateEntry(_recurring('missing')),
        throwsA(isA<NotFoundFailure>()),
      );
      await expectLater(
        repository.deactivateEntry('missing', _created),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });

  group('watchScheduleForDate', () {
    test('returns recurring and one-time entries in start order', () async {
      await repository.createEntry(
        _recurring('late', weekday: DateTime.tuesday, start: 900, end: 960),
      );
      await repository.createEntry(
        _oneTime('once', date: DateTime(2026, 3, 10), start: 600, end: 660),
      );
      await repository.createEntry(
        _recurring('early', weekday: DateTime.tuesday, start: 480, end: 540),
      );
      await repository.createEntry(_recurring('wed', weekday: 3));
      await repository.createEntry(
        _oneTime('other-date', date: DateTime(2026, 3, 17)),
      );

      final entries = await repository
          .watchScheduleForDate(DateTime(2026, 3, 10, 21))
          .first;

      expect(entries.map((e) => e.id), ['early', 'once', 'late']);
    });

    test('a recurring entry shows on its weekday in every week', () async {
      await repository.createEntry(_recurring('a', weekday: DateTime.monday));

      for (final day in [
        DateTime(2026, 3, 9),
        DateTime(2026, 3, 16),
        DateTime(2027, 1, 4),
      ]) {
        final entries = await repository.watchScheduleForDate(day).first;
        expect(entries.map((e) => e.id), ['a'], reason: '$day');
      }
      expect(
        await repository.watchScheduleForDate(DateTime(2026, 3, 10)).first,
        isEmpty,
      );
    });

    test('excludes inactive entries', () async {
      await repository.createEntry(_recurring('a'));
      await repository.createEntry(_recurring('b', isActive: false));
      await repository.createEntry(
        _oneTime('c', date: DateTime(2026, 3, 10), isActive: false),
      );

      final entries = await repository
          .watchScheduleForDate(DateTime(2026, 3, 10))
          .first;

      expect(entries.map((e) => e.id), ['a']);
    });

    test('emits again after a change', () async {
      final emissions = <List<String>>[];
      final subscription = repository
          .watchScheduleForDate(DateTime(2026, 3, 10))
          .listen((entries) => emissions.add([for (final e in entries) e.id]));
      addTearDown(subscription.cancel);

      await pumpEventQueue();
      await repository.createEntry(_recurring('a'));
      await pumpEventQueue();
      await repository.deactivateEntry('a', _created);
      await pumpEventQueue();

      expect(emissions.first, isEmpty);
      expect(emissions, contains(equals(['a'])));
      expect(emissions.last, isEmpty);
    });
  });

  group('watchWeeklySchedule', () {
    test(
      'includes recurring entries and one-time entries of the week',
      () async {
        await repository.createEntry(_recurring('weekly'));
        await repository.createEntry(
          _oneTime('monday', date: DateTime(2026, 3, 9)),
        );
        await repository.createEntry(
          _oneTime('sunday', date: DateTime(2026, 3, 15)),
        );
        await repository.createEntry(
          _oneTime('before', date: DateTime(2026, 3, 8)),
        );
        await repository.createEntry(
          _oneTime('after', date: DateTime(2026, 3, 16)),
        );
        await repository.createEntry(
          _oneTime('removed', date: DateTime(2026, 3, 11), isActive: false),
        );

        final entries = await repository
            .watchWeeklySchedule(DateTime(2026, 3, 9))
            .first;

        expect(entries.map((e) => e.id).toSet(), {
          'weekly',
          'monday',
          'sunday',
        });
      },
    );

    test('compares dates across a month boundary', () async {
      await repository.createEntry(
        _oneTime('feb', date: DateTime(2026, 2, 28)),
      );
      await repository.createEntry(_oneTime('mar', date: DateTime(2026, 3, 1)));

      // Week Monday 23 February to Sunday 1 March 2026.
      final entries = await repository
          .watchWeeklySchedule(DateTime(2026, 2, 23))
          .first;

      expect(entries.map((e) => e.id).toSet(), {'feb', 'mar'});
    });
  });

  group('errors', () {
    test(
      'a stored recurring row without a weekday is a DatabaseFailure',
      () async {
        await database
            .into(database.scheduleEntries)
            .insert(
              db.ScheduleEntriesCompanion.insert(
                id: 'bad',
                title: 'Broken',
                startMinuteOfDay: 1,
                endMinuteOfDay: 2,
                isRecurring: true,
                createdAtUtcMs: 1,
                updatedAtUtcMs: 1,
              ),
            );

        await expectLater(
          repository.getEntry('bad'),
          throwsA(isA<DatabaseFailure>()),
        );
      },
    );

    test(
      'a stored one-time row with a bad date is a DatabaseFailure',
      () async {
        await database
            .into(database.scheduleEntries)
            .insert(
              db.ScheduleEntriesCompanion.insert(
                id: 'bad',
                title: 'Broken',
                specificDateLocal: const Value('2026-02-30'),
                startMinuteOfDay: 1,
                endMinuteOfDay: 2,
                isRecurring: false,
                createdAtUtcMs: 1,
                updatedAtUtcMs: 1,
              ),
            );

        await expectLater(
          repository.getEntry('bad'),
          throwsA(isA<DatabaseFailure>()),
        );
      },
    );

    test('unexpected errors are not converted or swallowed', () async {
      final failing = ScheduleRepositoryImpl(
        _FailingDataSource(StateError('bug')),
      );
      await expectLater(failing.getEntry('a'), throwsA(isA<StateError>()));
      await expectLater(
        failing.watchScheduleForDate(DateTime(2026, 3, 10)).first,
        throwsA(isA<StateError>()),
      );
    });
  });
}
