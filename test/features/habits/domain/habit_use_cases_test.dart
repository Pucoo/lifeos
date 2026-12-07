import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/core/time/local_date_range.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_input.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';
import 'package:lifeos/features/habits/domain/usecases/create_habit.dart';
import 'package:lifeos/features/habits/domain/usecases/deactivate_habit.dart';
import 'package:lifeos/features/habits/domain/usecases/log_habit.dart';
import 'package:lifeos/features/habits/domain/usecases/read_habits.dart';
import 'package:lifeos/features/habits/domain/usecases/update_habit.dart';

import 'fake_habit_repository.dart';

final _throwsValidation = throwsA(isA<ValidationFailure>());
final _throwsNotFound = throwsA(isA<NotFoundFailure>());

// Created Monday 2 March 2026, scheduled Monday, Wednesday and Friday.
Habit _habit({
  String id = 'h',
  Set<int> weekdays = const {1, 3, 5},
  bool isActive = true,
}) => Habit(
  id: id,
  name: 'Habit $id',
  weekdays: weekdays,
  isActive: isActive,
  createdAt: DateTime(2026, 3, 2, 8).toUtc(),
  updatedAt: DateTime(2026, 3, 2, 8).toUtc(),
);

void main() {
  late FakeHabitRepository repository;
  late DateTime now;
  DateTime clock() => now;
  var nextId = 0;
  String newId() => 'id-${++nextId}';

  setUp(() {
    repository = FakeHabitRepository();
    // Wednesday 11 March 2026.
    now = DateTime(2026, 3, 11, 10);
    nextId = 0;
  });

  group('CreateHabit', () {
    test('stores a normalized active habit', () async {
      final habit = await CreateHabit(repository, clock, () => 'id-1')(
        const HabitInput(name: '  Read ', description: ' ', weekdays: {1, 2}),
      );

      expect(habit.id, 'id-1');
      expect(habit.name, 'Read');
      expect(habit.description, isNull);
      expect(habit.weekdays, {1, 2});
      expect(habit.isActive, isTrue);
      expect(habit.createdAt, now.toUtc());
      expect(repository.habits['id-1'], same(habit));
    });

    test('rejects invalid input and stores nothing', () async {
      final create = CreateHabit(repository, clock, () => 'id-1');
      await expectLater(
        create(const HabitInput(name: 'Read', weekdays: {})),
        _throwsValidation,
      );
      await expectLater(
        create(const HabitInput(name: ' ', weekdays: {1})),
        _throwsValidation,
      );
      expect(repository.habits, isEmpty);
    });
  });

  group('UpdateHabit', () {
    test('changes content and weekdays, keeps createdAt', () async {
      repository.seed(_habit());
      now = DateTime(2026, 3, 12, 9);

      final updated = await UpdateHabit(repository, clock)(
        'h',
        const HabitInput(name: ' Run ', weekdays: {2, 4}),
      );

      expect(updated.name, 'Run');
      expect(updated.weekdays, {2, 4});
      expect(updated.createdAt, DateTime(2026, 3, 2, 8).toUtc());
      expect(updated.updatedAt, now.toUtc());
      expect(repository.habits['h']!.isActive, isTrue);
    });

    test('does not change existing logs', () async {
      repository
        ..seed(_habit())
        ..seedLog(
          HabitLog(
            id: 'l',
            habitId: 'h',
            date: DateTime(2026, 3, 9),
            status: HabitLogStatus.completed,
            loggedAt: DateTime.utc(2026, 3, 9),
          ),
        );

      await UpdateHabit(repository, clock)(
        'h',
        const HabitInput(name: 'Habit', weekdays: {2}),
      );

      expect(repository.logs, hasLength(1));
      expect(repository.logs['l']!.status, HabitLogStatus.completed);
    });

    test('rejects invalid input and leaves the habit unchanged', () async {
      final original = _habit();
      repository.seed(original);
      await expectLater(
        UpdateHabit(repository, clock)(
          'h',
          const HabitInput(name: 'Run', weekdays: {}),
        ),
        _throwsValidation,
      );
      expect(repository.habits['h'], same(original));
    });

    test('rejects an inactive habit', () async {
      repository.seed(_habit(isActive: false));
      await expectLater(
        UpdateHabit(repository, clock)(
          'h',
          const HabitInput(name: 'Run', weekdays: {1}),
        ),
        _throwsValidation,
      );
    });

    test('throws NotFoundFailure for an unknown id', () async {
      await expectLater(
        UpdateHabit(repository, clock)(
          'missing',
          const HabitInput(name: 'Run', weekdays: {1}),
        ),
        _throwsNotFound,
      );
    });
  });

  group('DeactivateHabit', () {
    test('marks the habit inactive and keeps its data and logs', () async {
      repository
        ..seed(_habit())
        ..seedLog(
          HabitLog(
            id: 'l',
            habitId: 'h',
            date: DateTime(2026, 3, 9),
            status: HabitLogStatus.completed,
            loggedAt: DateTime.utc(2026, 3, 9),
          ),
        );

      await DeactivateHabit(repository, clock)('h');

      final stored = repository.habits['h']!;
      expect(stored.isActive, isFalse);
      expect(stored.weekdays, {1, 3, 5});
      expect(stored.updatedAt, now.toUtc());
      expect(repository.logs, hasLength(1));
    });

    test('throws NotFoundFailure for an unknown id', () async {
      await expectLater(
        DeactivateHabit(repository, clock)('missing'),
        _throwsNotFound,
      );
    });
  });

  group('SetHabitLog', () {
    late SetHabitLog setLog;

    setUp(() {
      repository.seed(_habit());
      setLog = SetHabitLog(repository, clock, newId);
    });

    test('logs today as completed', () async {
      final log = await setLog(
        'h',
        DateTime(2026, 3, 11, 22),
        HabitLogStatus.completed,
      );

      expect(log.habitId, 'h');
      expect(log.date, DateTime(2026, 3, 11));
      expect(log.status, HabitLogStatus.completed);
      expect(log.loggedAt, now.toUtc());
      expect(repository.logs.values.single.date, DateTime(2026, 3, 11));
    });

    test('logs a past scheduled day as skipped', () async {
      await setLog('h', DateTime(2026, 3, 9), HabitLogStatus.skipped);
      expect(repository.logs.values.single.status, HabitLogStatus.skipped);
    });

    test('logging the same day again updates the log, no duplicate', () async {
      final first = await setLog(
        'h',
        DateTime(2026, 3, 11),
        HabitLogStatus.skipped,
      );
      now = DateTime(2026, 3, 11, 20);
      await setLog('h', DateTime(2026, 3, 11, 5), HabitLogStatus.completed);

      expect(repository.logs, hasLength(1));
      final stored = repository.logs.values.single;
      expect(stored.id, first.id);
      expect(stored.status, HabitLogStatus.completed);
      expect(stored.loggedAt, now.toUtc());
    });

    test('rejects a future date', () async {
      await expectLater(
        setLog('h', DateTime(2026, 3, 13), HabitLogStatus.completed),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            'You can only log today or earlier.',
          ),
        ),
      );
      expect(repository.logs, isEmpty);
    });

    test('rejects a day the habit is not scheduled on', () async {
      await expectLater(
        setLog('h', DateTime(2026, 3, 10), HabitLogStatus.completed),
        _throwsValidation,
      );
      expect(repository.logs, isEmpty);
    });

    test('rejects a day before the habit was created', () async {
      // Monday 23 February is before the creation day, 2 March.
      await expectLater(
        setLog('h', DateTime(2026, 2, 23), HabitLogStatus.completed),
        _throwsValidation,
      );
    });

    test('accepts the creation day', () async {
      await setLog('h', DateTime(2026, 3, 2), HabitLogStatus.completed);
      expect(repository.logs, hasLength(1));
    });

    test('rejects an inactive habit', () async {
      repository.seed(_habit(id: 'gone', isActive: false));
      await expectLater(
        setLog('gone', DateTime(2026, 3, 11), HabitLogStatus.completed),
        _throwsValidation,
      );
    });

    test('throws NotFoundFailure for an unknown habit', () async {
      await expectLater(
        setLog('missing', DateTime(2026, 3, 11), HabitLogStatus.completed),
        _throwsNotFound,
      );
    });
  });

  group('ClearHabitLog', () {
    late ClearHabitLog clearLog;

    setUp(() {
      repository.seed(_habit());
      clearLog = ClearHabitLog(repository);
    });

    test('removes the log of that day only', () async {
      final setLog = SetHabitLog(repository, clock, newId);
      await setLog('h', DateTime(2026, 3, 9), HabitLogStatus.completed);
      await setLog('h', DateTime(2026, 3, 11), HabitLogStatus.completed);

      await clearLog('h', DateTime(2026, 3, 11, 14));

      expect(repository.logs.values.map((l) => l.date), [DateTime(2026, 3, 9)]);
    });

    test('does nothing when there is no log', () async {
      await clearLog('h', DateTime(2026, 3, 11));
      expect(repository.logs, isEmpty);
    });

    test('rejects an inactive habit and an unknown habit', () async {
      repository.seed(_habit(id: 'gone', isActive: false));
      await expectLater(
        clearLog('gone', DateTime(2026, 3, 11)),
        _throwsValidation,
      );
      await expectLater(
        clearLog('missing', DateTime(2026, 3, 11)),
        _throwsNotFound,
      );
    });
  });

  group('reading', () {
    test('WatchHabits lists active habits ordered by name', () async {
      repository
        ..seed(_habit(id: 'b'))
        ..seed(_habit(id: 'a'))
        ..seed(_habit(id: 'gone', isActive: false));

      final habits = await WatchHabits(repository)().first;

      expect(habits.map((h) => h.id), ['a', 'b']);
    });

    test('GetHabit returns the habit or NotFoundFailure', () async {
      repository.seed(_habit());
      expect((await GetHabit(repository)('h')).id, 'h');
      await expectLater(GetHabit(repository)('missing'), _throwsNotFound);
    });

    test('WatchHabitLogs returns logs inside the range', () async {
      repository.seed(_habit());
      final setLog = SetHabitLog(repository, clock, newId);
      await setLog('h', DateTime(2026, 3, 9), HabitLogStatus.completed);
      await setLog('h', DateTime(2026, 3, 11), HabitLogStatus.skipped);

      final logs = await WatchHabitLogs(repository)(
        LocalDateRange(DateTime(2026, 3, 10), DateTime(2026, 3, 15)),
      ).first;

      expect(logs.map((l) => l.date), [DateTime(2026, 3, 11)]);
    });
  });
}
