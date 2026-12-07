import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/dashboard/domain/entities/today_progress.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';

// Tuesday 10 March 2026.
final _today = DateTime(2026, 3, 10, 15);

Task _task(String id, TaskStatus status) => Task(
  id: id,
  title: 'Task $id',
  priority: TaskPriority.medium,
  status: status,
  dueDate: DateTime(2026, 3, 10),
  createdAt: DateTime.utc(2026, 3, 1),
  updatedAt: DateTime.utc(2026, 3, 1),
);

Habit _habit(
  String id, {
  Set<int> weekdays = const {2},
  DateTime? createdAt,
  bool isActive = true,
}) => Habit(
  id: id,
  name: 'Habit $id',
  weekdays: weekdays,
  isActive: isActive,
  createdAt: createdAt ?? DateTime(2026, 3, 2, 8).toUtc(),
  updatedAt: DateTime.utc(2026, 3, 2),
);

HabitLog _log(String habitId, DateTime date, HabitLogStatus status) => HabitLog(
  id: '$habitId-${date.day}',
  habitId: habitId,
  date: date,
  status: status,
  loggedAt: DateTime.utc(2026, 3, 9),
);

TodayProgress _progress({
  List<Task> tasks = const [],
  List<Habit> habits = const [],
  List<HabitLog> logs = const [],
}) => calculateTodayProgress(
  tasksDueToday: tasks,
  habits: habits,
  logs: logs,
  today: _today,
);

void main() {
  test('nothing planned has no ratio', () {
    final progress = _progress();
    expect(progress, const TodayProgress(completed: 0, total: 0));
    expect(progress.ratio, isNull);
  });

  group('tasks', () {
    test('done tasks are completed, open tasks are not', () {
      final progress = _progress(
        tasks: [
          _task('a', TaskStatus.done),
          _task('b', TaskStatus.todo),
          _task('c', TaskStatus.inProgress),
        ],
      );
      expect(progress, const TodayProgress(completed: 1, total: 3));
      expect(progress.ratio, closeTo(1 / 3, 1e-9));
    });

    test('archived tasks are left out', () {
      final progress = _progress(
        tasks: [_task('a', TaskStatus.archived), _task('b', TaskStatus.done)],
      );
      expect(progress, const TodayProgress(completed: 1, total: 1));
    });
  });

  group('habits', () {
    test('a habit scheduled today counts, completed when logged', () {
      final progress = _progress(
        habits: [_habit('a'), _habit('b')],
        logs: [_log('a', DateTime(2026, 3, 10), HabitLogStatus.completed)],
      );
      expect(progress, const TodayProgress(completed: 1, total: 2));
    });

    test('a habit skipped today is left out of both numbers', () {
      final progress = _progress(
        habits: [_habit('a'), _habit('b')],
        logs: [_log('a', DateTime(2026, 3, 10), HabitLogStatus.skipped)],
      );
      expect(progress, const TodayProgress(completed: 0, total: 1));
    });

    test('everything skipped means nothing planned', () {
      final progress = _progress(
        habits: [_habit('a')],
        logs: [_log('a', DateTime(2026, 3, 10), HabitLogStatus.skipped)],
      );
      expect(progress.total, 0);
      expect(progress.ratio, isNull);
    });

    test('habits not scheduled today do not count', () {
      final progress = _progress(
        habits: [
          _habit('a', weekdays: {1, 3}),
        ],
      );
      expect(progress.total, 0);
    });

    test('inactive habits and habits created after today do not count', () {
      final progress = _progress(
        habits: [
          _habit('a', isActive: false),
          _habit('b', createdAt: DateTime(2026, 3, 11, 8).toUtc()),
        ],
      );
      expect(progress.total, 0);
    });

    test('a habit created today counts', () {
      final progress = _progress(
        habits: [_habit('a', createdAt: DateTime(2026, 3, 10, 7).toUtc())],
      );
      expect(progress.total, 1);
    });

    test('logs of other days and other habits are ignored', () {
      final progress = _progress(
        habits: [_habit('a')],
        logs: [
          _log('a', DateTime(2026, 3, 9), HabitLogStatus.completed),
          _log('other', DateTime(2026, 3, 10), HabitLogStatus.completed),
        ],
      );
      expect(progress, const TodayProgress(completed: 0, total: 1));
    });
  });

  test('tasks and habits add up', () {
    final progress = _progress(
      tasks: [_task('a', TaskStatus.done), _task('b', TaskStatus.todo)],
      habits: [_habit('h'), _habit('s')],
      logs: [
        _log('h', DateTime(2026, 3, 10), HabitLogStatus.completed),
        _log('s', DateTime(2026, 3, 10), HabitLogStatus.skipped),
      ],
    );
    expect(progress, const TodayProgress(completed: 2, total: 3));
    expect(progress.ratio, closeTo(2 / 3, 1e-9));
  });
}
