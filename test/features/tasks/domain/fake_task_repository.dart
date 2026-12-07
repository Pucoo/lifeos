import 'dart:async';

import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/core/time/local_day.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';
import 'package:lifeos/features/tasks/domain/entities/task_rules.dart';
import 'package:lifeos/features/tasks/domain/repositories/task_repository.dart';

/// In-memory [TaskRepository] for use case tests. Follows the contract:
/// content updates never touch status or completion time.
class FakeTaskRepository implements TaskRepository {
  final Map<String, Task> tasks = {};
  final List<TaskStatusUpdate> statusUpdates = [];
  final _changes = StreamController<void>.broadcast();

  void seed(Task task) => tasks[task.id] = task;

  List<Task> _sorted(Iterable<Task> source) =>
      source.toList()..sort(compareTasksByDefaultOrder);

  Stream<List<Task>> _watch(List<Task> Function() query) async* {
    yield query();
    await for (final _ in _changes.stream) {
      yield query();
    }
  }

  @override
  Stream<List<Task>> watchTasks({TaskStatus? status}) => _watch(
    () => _sorted(
      tasks.values.where(
        (t) => status == null ? !t.isArchived : t.status == status,
      ),
    ),
  );

  @override
  Stream<List<Task>> watchTasksForDate(LocalDayRange day) => _watch(
    () => _sorted(
      tasks.values.where(
        (t) => !t.isArchived && t.dueDate != null && day.contains(t.dueDate!),
      ),
    ),
  );

  @override
  Stream<List<Task>> watchTasksCompletedIn(LocalDayRange range) => _watch(
    () =>
        tasks.values
            .where(
              (t) =>
                  (t.status == TaskStatus.done || t.isArchived) &&
                  t.completedAt != null &&
                  range.contains(t.completedAt!),
            )
            .toList()
          ..sort(compareTasksByCompletion),
  );

  @override
  Future<Task> getTask(String id) async {
    final task = tasks[id];
    if (task == null) throw const NotFoundFailure('Task not found.');
    return task;
  }

  @override
  Future<List<String>> getUsedAreas() async =>
      (tasks.values.map((t) => t.area).whereType<String>().toSet().toList()
        ..sort());

  @override
  Future<void> createTask(Task task) async {
    tasks[task.id] = task;
    _changes.add(null);
  }

  @override
  Future<void> updateTask(Task task) async {
    final existing = await getTask(task.id);
    tasks[task.id] = Task(
      id: existing.id,
      title: task.title,
      description: task.description,
      priority: task.priority,
      area: task.area,
      status: existing.status,
      dueDate: task.dueDate,
      completedAt: existing.completedAt,
      createdAt: existing.createdAt,
      updatedAt: task.updatedAt,
    );
    _changes.add(null);
  }

  @override
  Future<void> updateStatus(TaskStatusUpdate update) async {
    final existing = await getTask(update.id);
    if (existing.status != update.expectedStatus) {
      throw const ValidationFailure('Task changed.');
    }
    statusUpdates.add(update);
    tasks[update.id] = Task(
      id: existing.id,
      title: existing.title,
      description: existing.description,
      priority: existing.priority,
      area: existing.area,
      status: update.status,
      dueDate: existing.dueDate,
      completedAt: update.completedAt,
      createdAt: existing.createdAt,
      updatedAt: update.updatedAt,
    );
    _changes.add(null);
  }
}
