import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';
import 'package:lifeos/features/habits/domain/entities/habit_rules.dart';
import 'package:lifeos/features/review/domain/entities/weekly_statistics.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';

// Week: Monday 9 to Sunday 15 March 2026.
final _week = DateTime(2026, 3, 9);

Task _task(String id, TaskStatus status, DateTime? completedAt) => Task(
  id: id,
  title: 'Task $id',
  priority: TaskPriority.medium,
  status: status,
  completedAt: completedAt,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

Habit _habit(
  String id, {
  String? name,
  Set<int> weekdays = const {1, 3, 5},
  DateTime? createdAt,
  bool isActive = true,
}) => Habit(
  id: id,
  name: name ?? 'Habit $id',
  weekdays: weekdays,
  isActive: isActive,
  createdAt: createdAt ?? DateTime(2026, 1, 5, 8).toUtc(),
  updatedAt: DateTime.utc(2026, 1, 5),
);

HabitLog _log(String habitId, DateTime date, HabitLogStatus status) => HabitLog(
  id: '$habitId-${date.day}',
  habitId: habitId,
  date: date,
  status: status,
  loggedAt: DateTime.utc(2026, 3, 9),
);

WeeklyStatistics _stats({
  List<Task> tasks = const [],
  List<Habit> habits = const [],
  List<HabitLog> logs = const [],
  DateTime? weekStart,
  DateTime? today,
}) => calculateWeeklyStatistics(
  completedTasks: tasks,
  habits: habits,
  logs: logs,
  weekStart: weekStart ?? _week,
  today: today ?? DateTime(2026, 3, 20),
);

void main() {
  group('tasks', () {
    test('counts done and archived tasks that have a completion time', () {
      final stats = _stats(
        tasks: [
          _task('done', TaskStatus.done, DateTime(2026, 3, 10).toUtc()),
          _task('archived', TaskStatus.archived, DateTime(2026, 3, 11).toUtc()),
        ],
      );
      expect(stats.completedTaskCount, 2);
    });

    test('never counts tasks without a completion time', () {
      final stats = _stats(
        tasks: [
          _task('migrated', TaskStatus.done, null),
          _task('migrated-archived', TaskStatus.archived, null),
        ],
      );
      expect(stats.completedTaskCount, 0);
      expect(stats.completedTasks, isEmpty);
    });

    test('does not count open tasks', () {
      final stats = _stats(
        tasks: [
          _task('todo', TaskStatus.todo, DateTime(2026, 3, 10).toUtc()),
          _task('doing', TaskStatus.inProgress, DateTime(2026, 3, 10).toUtc()),
        ],
      );
      expect(stats.completedTaskCount, 0);
    });

    test('lists tasks in completion order', () {
      final stats = _stats(
        tasks: [
          _task('b', TaskStatus.done, DateTime(2026, 3, 12).toUtc()),
          _task('a', TaskStatus.done, DateTime(2026, 3, 10).toUtc()),
        ],
      );
      expect(stats.completedTasks.map((t) => t.id), ['a', 'b']);
    });
  });

  group('habits', () {
    test('a past week counts every scheduled day', () {
      final stats = _stats(
        habits: [_habit('a')],
        logs: [
          _log('a', DateTime(2026, 3, 9), HabitLogStatus.completed),
          _log('a', DateTime(2026, 3, 11), HabitLogStatus.skipped),
        ],
      );
      expect(
        stats.habits.single.completion,
        const HabitCompletion(scheduled: 3, completed: 1, skipped: 1),
      );
      expect(stats.habitTotals.ratio, closeTo(1 / 3, 1e-9));
    });

    test('the current week counts days only up to today', () {
      final stats = _stats(habits: [_habit('a')], today: DateTime(2026, 3, 11));
      expect(stats.habits.single.completion.scheduled, 2);
    });

    test('a future week has nothing scheduled', () {
      final stats = _stats(
        habits: [_habit('a')],
        weekStart: DateTime(2026, 3, 23),
        today: DateTime(2026, 3, 11),
      );
      expect(stats.habits, isEmpty);
      expect(stats.habitTotals.ratio, isNull);
    });

    test('habits with nothing scheduled in the week are left out', () {
      final stats = _stats(
        habits: [
          _habit('a'),
          _habit('weekend', weekdays: {6, 7}),
          _habit('new', createdAt: DateTime(2026, 3, 20, 8).toUtc()),
        ],
      );
      expect(stats.habits.map((h) => h.habit.id), ['a', 'weekend']);
    });

    test('inactive habits are not included', () {
      final stats = _stats(habits: [_habit('a', isActive: false)]);
      expect(stats.habits, isEmpty);
    });

    test('totals add up across habits and habits are ordered by name', () {
      final stats = _stats(
        habits: [
          _habit('1', name: 'Run', weekdays: {1, 2}),
          _habit('2', name: 'Read', weekdays: {1}),
        ],
        logs: [
          _log('1', DateTime(2026, 3, 9), HabitLogStatus.completed),
          _log('2', DateTime(2026, 3, 9), HabitLogStatus.completed),
          _log('1', DateTime(2026, 3, 10), HabitLogStatus.skipped),
        ],
      );
      expect(stats.habits.map((h) => h.habit.name), ['Read', 'Run']);
      expect(
        stats.habitTotals,
        const HabitCompletion(scheduled: 3, completed: 2, skipped: 1),
      );
    });

    test('logs of other weeks are ignored', () {
      final stats = _stats(
        habits: [_habit('a')],
        logs: [_log('a', DateTime(2026, 3, 16), HabitLogStatus.completed)],
      );
      expect(stats.habitTotals.completed, 0);
    });
  });

  test('weekStart is moved to the Monday of its week', () {
    expect(_stats(weekStart: DateTime(2026, 3, 12, 15)).weekStart, _week);
  });
}
