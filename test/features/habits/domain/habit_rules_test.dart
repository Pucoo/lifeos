import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';
import 'package:lifeos/features/habits/domain/entities/habit_rules.dart';

// Week: Monday 9 March to Sunday 15 March 2026. Tuesday 10 March is "today".
final _weekStart = DateTime(2026, 3, 9);
final _tuesday = DateTime(2026, 3, 10);

Habit _habit({
  String id = 'h',
  String? name,
  Set<int> weekdays = const {1, 3, 5},
  DateTime? createdAt,
  bool isActive = true,
}) => Habit(
  id: id,
  name: name ?? 'Habit $id',
  weekdays: weekdays,
  isActive: isActive,
  createdAt: createdAt ?? DateTime(2026, 1, 1, 8).toUtc(),
  updatedAt: DateTime(2026, 1, 1, 8).toUtc(),
);

HabitLog _log(DateTime date, HabitLogStatus status, {String habitId = 'h'}) =>
    HabitLog(
      id: '$habitId-${date.toIso8601String()}',
      habitId: habitId,
      date: date,
      status: status,
      loggedAt: DateTime.utc(2026, 3, 9),
    );

HabitCompletion _completion(Habit habit, List<HabitLog> logs, DateTime today) =>
    calculateHabitCompletion(
      habit: habit,
      logs: logs,
      weekStart: _weekStart,
      today: today,
    );

void main() {
  group('Habit', () {
    test('isScheduledOn checks the weekday of the local day', () {
      final habit = _habit(weekdays: {DateTime.monday, DateTime.sunday});
      expect(habit.isScheduledOn(DateTime(2026, 3, 9, 23)), isTrue);
      expect(habit.isScheduledOn(DateTime(2026, 3, 15)), isTrue);
      expect(habit.isScheduledOn(DateTime(2026, 3, 10)), isFalse);
    });

    test('startDate is the local date of creation', () {
      final habit = _habit(createdAt: DateTime(2026, 3, 4, 23, 30).toUtc());
      expect(habit.startDate, DateTime(2026, 3, 4));
    });

    test('weekdays cannot be changed from outside', () {
      expect(() => _habit().weekdays.add(2), throwsUnsupportedError);
    });
  });

  group('compareHabits', () {
    test('orders by name ignoring case, then id', () {
      final habits = [
        _habit(id: '3', name: 'run'),
        _habit(id: '2', name: 'Read'),
        _habit(id: '1', name: 'read'),
        _habit(id: '4', name: 'Alpha'),
      ]..sort(compareHabits);
      expect(habits.map((h) => h.id), ['4', '1', '2', '3']);
    });
  });

  group('canLogHabitOn', () {
    final habit = _habit(
      weekdays: {DateTime.monday, DateTime.wednesday},
      createdAt: DateTime(2026, 3, 2, 8).toUtc(),
    );

    test('allows a scheduled day up to today, from the start date', () {
      final today = DateTime(2026, 3, 11);
      expect(canLogHabitOn(habit, DateTime(2026, 3, 11), today), isTrue);
      expect(canLogHabitOn(habit, DateTime(2026, 3, 9), today), isTrue);
      expect(canLogHabitOn(habit, DateTime(2026, 3, 2), today), isTrue);
    });

    test('rejects an unscheduled weekday', () {
      expect(
        canLogHabitOn(habit, DateTime(2026, 3, 10), DateTime(2026, 3, 11)),
        isFalse,
      );
    });

    test('rejects a future day', () {
      expect(
        canLogHabitOn(habit, DateTime(2026, 3, 16), DateTime(2026, 3, 11)),
        isFalse,
      );
    });

    test('rejects a day before the start date', () {
      expect(
        canLogHabitOn(habit, DateTime(2026, 2, 25), DateTime(2026, 3, 11)),
        isFalse,
      );
    });

    test('rejects an inactive habit', () {
      expect(
        canLogHabitOn(
          _habit(isActive: false, weekdays: {3}),
          DateTime(2026, 3, 11),
          DateTime(2026, 3, 11),
        ),
        isFalse,
      );
    });
  });

  group('calculateHabitCompletion', () {
    test('counts scheduled days up to and including today', () {
      // Mon, Wed, Fri scheduled. On Wednesday: Monday and Wednesday count.
      final result = _completion(_habit(), [
        _log(DateTime(2026, 3, 9), HabitLogStatus.completed),
      ], DateTime(2026, 3, 11));
      expect(
        result,
        const HabitCompletion(scheduled: 2, completed: 1, skipped: 0),
      );
      expect(result.ratio, 0.5);
    });

    test('a full week counts every scheduled day', () {
      final result = _completion(_habit(), [
        _log(DateTime(2026, 3, 9), HabitLogStatus.completed),
        _log(DateTime(2026, 3, 11), HabitLogStatus.completed),
        _log(DateTime(2026, 3, 13), HabitLogStatus.completed),
      ], DateTime(2026, 3, 20));
      expect(
        result,
        const HabitCompletion(scheduled: 3, completed: 3, skipped: 0),
      );
      expect(result.ratio, 1);
    });

    test('a skipped day counts as scheduled but not completed', () {
      final result = _completion(_habit(), [
        _log(DateTime(2026, 3, 9), HabitLogStatus.skipped),
        _log(DateTime(2026, 3, 11), HabitLogStatus.completed),
      ], DateTime(2026, 3, 11));
      expect(
        result,
        const HabitCompletion(scheduled: 2, completed: 1, skipped: 1),
      );
    });

    test('no scheduled day yet means no ratio', () {
      // Only Wednesday is scheduled and today is Tuesday.
      final result = _completion(_habit(weekdays: {3}), [], _tuesday);
      expect(
        result,
        const HabitCompletion(scheduled: 0, completed: 0, skipped: 0),
      );
      expect(result.ratio, isNull);
    });

    test('days before the habit was created are not counted', () {
      // Created Wednesday 11 March: Monday does not count against it.
      final habit = _habit(createdAt: DateTime(2026, 3, 11, 9).toUtc());
      final result = _completion(habit, [], DateTime(2026, 3, 13));
      expect(
        result,
        const HabitCompletion(scheduled: 2, completed: 0, skipped: 0),
      );
    });

    test('the creation day itself is counted', () {
      final habit = _habit(createdAt: DateTime(2026, 3, 9, 20).toUtc());
      final result = _completion(habit, [], DateTime(2026, 3, 9));
      expect(result.scheduled, 1);
    });

    test('a week before the habit existed has nothing scheduled', () {
      final habit = _habit(createdAt: DateTime(2026, 3, 20).toUtc());
      final result = _completion(habit, [], DateTime(2026, 3, 15));
      expect(result.scheduled, 0);
      expect(result.ratio, isNull);
    });

    test('ignores logs of other habits and on uncounted days', () {
      final result = _completion(_habit(), [
        _log(DateTime(2026, 3, 9), HabitLogStatus.completed, habitId: 'other'),
        // Tuesday is not scheduled.
        _log(DateTime(2026, 3, 10), HabitLogStatus.completed),
        // Friday is after today.
        _log(DateTime(2026, 3, 13), HabitLogStatus.completed),
      ], DateTime(2026, 3, 11));
      expect(
        result,
        const HabitCompletion(scheduled: 2, completed: 0, skipped: 0),
      );
    });

    test('a log time of day does not matter', () {
      final result = _completion(_habit(), [
        _log(DateTime(2026, 3, 9, 22), HabitLogStatus.completed),
      ], DateTime(2026, 3, 9));
      expect(result.completed, 1);
    });
  });
}
