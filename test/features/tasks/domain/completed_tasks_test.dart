import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';
import 'package:lifeos/features/tasks/domain/entities/task_rules.dart';
import 'package:lifeos/features/tasks/domain/usecases/read_tasks.dart';

import 'fake_task_repository.dart';

Task _task(String id, {TaskStatus? status, DateTime? completedAt}) => Task(
  id: id,
  title: 'Task $id',
  priority: TaskPriority.medium,
  status: status ?? TaskStatus.done,
  completedAt: completedAt,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

void main() {
  group('compareTasksByCompletion', () {
    test('orders by completion time, missing times last, then id', () {
      final tasks = [
        _task('d'),
        _task('b', completedAt: DateTime.utc(2026, 3, 10, 9)),
        _task('c', completedAt: DateTime.utc(2026, 3, 11)),
        _task('a', completedAt: DateTime.utc(2026, 3, 10, 9)),
        _task('e'),
      ]..sort(compareTasksByCompletion);
      expect(tasks.map((t) => t.id), ['a', 'b', 'c', 'd', 'e']);
    });
  });

  group('WatchCompletedTasks', () {
    test('returns the tasks completed in that local week', () async {
      final repository = FakeTaskRepository()
        ..seed(_task('in', completedAt: DateTime(2026, 3, 12).toUtc()))
        ..seed(_task('out', completedAt: DateTime(2026, 3, 16).toUtc()))
        ..seed(_task('none'))
        ..seed(
          _task(
            'open',
            status: TaskStatus.todo,
            completedAt: DateTime(2026, 3, 12).toUtc(),
          ),
        );

      final tasks = await WatchCompletedTasks(repository)(
        DateTime(2026, 3, 9),
      ).first;

      expect(tasks.map((t) => t.id), ['in']);
    });
  });
}
