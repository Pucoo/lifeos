import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock.dart';
import '../entities/task.dart';
import '../entities/task_input.dart';
import '../repositories/task_repository.dart';

/// Edits a task's content (requirement 2.2). Status and completion time are
/// never changed here. Archived tasks are read-only.
class UpdateTask {
  const UpdateTask(this._repository, this._clock);

  final TaskRepository _repository;
  final Clock _clock;

  /// Throws `NotFoundFailure` if the task does not exist and
  /// `ValidationFailure` for invalid input or an archived task.
  Future<Task> call(String id, TaskInput input) async {
    final existing = await _repository.getTask(id);
    if (existing.isArchived) {
      throw const ValidationFailure(
        'Archived tasks cannot be edited. Restore the task first.',
        code: 'task.archivedNotEditable',
      );
    }
    final content = input.normalized();
    final task = Task(
      id: existing.id,
      title: content.title,
      description: content.description,
      priority: content.priority,
      area: content.area,
      status: existing.status,
      dueDate: content.dueDate,
      completedAt: existing.completedAt,
      createdAt: existing.createdAt,
      updatedAt: _clock().toUtc(),
    );
    await _repository.updateTask(task);
    return task;
  }
}

/// Moves a task to another due date and keeps everything else (Daily
/// Wrap-up "move to tomorrow" and Rolling Review rescheduling). Only open
/// tasks (todo, inProgress) can be moved.
class RescheduleTask {
  const RescheduleTask(this._repository, this._updateTask);

  final TaskRepository _repository;
  final UpdateTask _updateTask;

  /// [dueDate] can be any time on the new due day.
  Future<Task> call(String id, DateTime dueDate) async {
    final task = await _repository.getTask(id);
    if (task.status != TaskStatus.todo &&
        task.status != TaskStatus.inProgress) {
      throw const ValidationFailure(
        'Only open tasks can be rescheduled.',
        code: 'task.onlyOpenReschedulable',
      );
    }
    return _updateTask(
      id,
      TaskInput(
        title: task.title,
        description: task.description,
        priority: task.priority,
        area: task.area,
        dueDate: dueDate,
      ),
    );
  }
}
