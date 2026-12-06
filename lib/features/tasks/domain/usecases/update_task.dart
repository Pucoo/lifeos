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
