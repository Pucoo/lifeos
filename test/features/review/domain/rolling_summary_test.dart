import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/habits/domain/entities/habit_log.dart';
import 'package:lifeos/features/review/domain/entities/rolling_summary.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';

final _created = DateTime.utc(2026, 1, 1);

Task _task(
  String id, {
  TaskStatus status = TaskStatus.todo,
  DateTime? due,
  DateTime? completedAt,
}) => Task(
  id: id,
  title: id,
  priority: TaskPriority.medium,
  status: status,
  dueDate: due,
  completedAt: completedAt,
  createdAt: _created,
  updatedAt: _created,
);

void main() {
  // Tuesday 10 March 2026.
  final today = DateTime(2026, 3, 10, 21);

  test('the period ends today and covers the given number of days', () {
    final period = rollingPeriod(today, 3);
    expect(period.first, DateTime(2026, 3, 8));
    expect(period.last, DateTime(2026, 3, 10));
  });

  test('splits open tasks into overdue and still open', () {
    final summary = calculateRollingSummary(
      days: 3,
      today: today,
      completedInPeriod: [
        _task(
          'done-late',
          status: TaskStatus.done,
          completedAt: DateTime.utc(2026, 3, 10, 12),
        ),
        _task(
          'done-early',
          status: TaskStatus.done,
          completedAt: DateTime.utc(2026, 3, 8, 12),
        ),
      ],
      activeTasks: [
        _task('overdue', due: DateTime(2026, 3, 9)),
        _task('today', due: DateTime(2026, 3, 10)),
        _task('no-date'),
        _task('done', status: TaskStatus.done, due: DateTime(2026, 3, 1)),
        _task(
          'started',
          status: TaskStatus.inProgress,
          due: DateTime(2026, 2, 1),
        ),
      ],
      habits: const [],
      logs: const [],
    );
    expect(summary.done.map((t) => t.id), ['done-early', 'done-late']);
    expect(summary.overdue.map((t) => t.id), ['started', 'overdue']);
    expect(summary.open.map((t) => t.id), ['today', 'no-date']);
  });

  test('counts habit days in the period from the habit start date', () {
    final habit = Habit(
      id: 'english',
      name: 'English',
      weekdays: {1, 2, 3, 4, 5},
      createdAt: DateTime(2026, 3, 9, 7).toUtc(),
      updatedAt: _created,
    );
    HabitLog log(String id, DateTime date, HabitLogStatus status) => HabitLog(
      id: id,
      habitId: 'english',
      date: date,
      status: status,
      loggedAt: _created,
    );
    final summary = calculateRollingSummary(
      days: 3,
      today: today,
      completedInPeriod: const [],
      activeTasks: const [],
      habits: [habit],
      logs: [
        log('l1', DateTime(2026, 3, 9), HabitLogStatus.completed),
        log('l2', DateTime(2026, 3, 10), HabitLogStatus.skipped),
        log('l3', DateTime(2026, 3, 1), HabitLogStatus.completed),
      ],
    );
    // Sunday 8th is not scheduled; Monday 9th and Tuesday 10th are.
    final item = summary.habits.single;
    expect(item.scheduled, 2);
    expect(item.completed, 1);
    expect(item.skipped, 1);
  });
}
