import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';
import 'package:lifeos/features/tasks/domain/entities/task_rules.dart';

Task _task({
  required String id,
  TaskStatus status = TaskStatus.todo,
  TaskPriority priority = TaskPriority.medium,
  DateTime? dueDate,
  DateTime? createdAt,
}) => Task(
  id: id,
  title: id,
  priority: priority,
  status: status,
  dueDate: dueDate,
  createdAt: createdAt ?? DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

void main() {
  group('Status transitions (design.md 6.3)', () {
    const allowed = {
      (TaskStatus.todo, TaskStatus.inProgress),
      (TaskStatus.todo, TaskStatus.done),
      (TaskStatus.todo, TaskStatus.archived),
      (TaskStatus.inProgress, TaskStatus.todo),
      (TaskStatus.inProgress, TaskStatus.done),
      (TaskStatus.inProgress, TaskStatus.archived),
      (TaskStatus.done, TaskStatus.todo),
      (TaskStatus.done, TaskStatus.inProgress),
      (TaskStatus.done, TaskStatus.archived),
      (TaskStatus.archived, TaskStatus.todo),
    };

    for (final from in TaskStatus.values) {
      for (final to in TaskStatus.values) {
        final expected = allowed.contains((from, to));
        test('${from.name} -> ${to.name} is '
            '${expected ? 'allowed' : 'rejected'}', () {
          expect(canChangeTaskStatus(from, to), expected);
        });
      }
    }
  });

  group('Completion time (design.md 6.3)', () {
    final now = DateTime.utc(2026, 3, 1, 12);
    final earlier = DateTime.utc(2026, 2, 1);

    test('completing sets now', () {
      for (final from in [TaskStatus.todo, TaskStatus.inProgress]) {
        expect(
          completedAtAfterTransition(
            to: TaskStatus.done,
            current: null,
            nowUtc: now,
          ),
          now,
          reason: from.name,
        );
      }
    });

    test('reopening a done task clears it', () {
      for (final to in [TaskStatus.todo, TaskStatus.inProgress]) {
        expect(
          completedAtAfterTransition(to: to, current: earlier, nowUtc: now),
          isNull,
        );
      }
    });

    test('archiving keeps the current value', () {
      expect(
        completedAtAfterTransition(
          to: TaskStatus.archived,
          current: earlier,
          nowUtc: now,
        ),
        earlier,
      );
      expect(
        completedAtAfterTransition(
          to: TaskStatus.archived,
          current: null,
          nowUtc: now,
        ),
        isNull,
      );
    });

    test('restoring an archived task clears it', () {
      expect(
        completedAtAfterTransition(
          to: TaskStatus.todo,
          current: earlier,
          nowUtc: now,
        ),
        isNull,
      );
    });
  });

  group('Overdue', () {
    final now = DateTime(2026, 3, 10, 9);

    test('open tasks due before today are overdue', () {
      final due = DateTime(2026, 3, 9);
      expect(isTaskOverdue(_task(id: 'a', dueDate: due), now), isTrue);
      expect(
        isTaskOverdue(
          _task(id: 'b', dueDate: due, status: TaskStatus.inProgress),
          now,
        ),
        isTrue,
      );
    });

    test('tasks due today, without a due date, done or archived are not', () {
      expect(
        isTaskOverdue(_task(id: 'a', dueDate: DateTime(2026, 3, 10)), now),
        isFalse,
      );
      expect(isTaskOverdue(_task(id: 'b'), now), isFalse);
      for (final status in [TaskStatus.done, TaskStatus.archived]) {
        expect(
          isTaskOverdue(
            _task(id: 'c', dueDate: DateTime(2026, 3, 1), status: status),
            now,
          ),
          isFalse,
        );
      }
    });
  });

  test('default order: due date (none last), priority high first, '
      'then oldest first', () {
    final tasks = [
      _task(id: 'no-due-high', priority: TaskPriority.high),
      _task(
        id: 'due-2-low',
        dueDate: DateTime(2026, 1, 2),
        priority: TaskPriority.low,
      ),
      _task(
        id: 'due-1-low',
        dueDate: DateTime(2026, 1, 1),
        priority: TaskPriority.low,
      ),
      _task(
        id: 'due-2-high-new',
        dueDate: DateTime(2026, 1, 2),
        priority: TaskPriority.high,
        createdAt: DateTime.utc(2026, 1, 5),
      ),
      _task(
        id: 'due-2-high-old',
        dueDate: DateTime(2026, 1, 2),
        priority: TaskPriority.high,
        createdAt: DateTime.utc(2026, 1, 4),
      ),
      _task(id: 'no-due-low', priority: TaskPriority.low),
    ]..sort(compareTasksByDefaultOrder);

    expect(tasks.map((t) => t.id), [
      'due-1-low',
      'due-2-high-old',
      'due-2-high-new',
      'due-2-low',
      'no-due-high',
      'no-due-low',
    ]);
  });
}
