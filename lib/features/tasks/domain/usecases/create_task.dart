import '../../../../core/time/clock.dart';
import '../entities/task.dart';
import '../entities/task_input.dart';
import '../repositories/task_repository.dart';

/// Generates a new unique task id (UUID v4 in the app).
typedef TaskIdGenerator = String Function();

/// Creates a task with status todo (requirement 2.1).
class CreateTask {
  const CreateTask(this._repository, this._clock, this._newId);

  final TaskRepository _repository;
  final Clock _clock;
  final TaskIdGenerator _newId;

  /// Throws `ValidationFailure` for invalid input.
  Future<Task> call(TaskInput input) async {
    final content = input.normalized();
    final now = _clock().toUtc();
    final task = Task(
      id: _newId(),
      title: content.title,
      description: content.description,
      priority: content.priority,
      area: content.area,
      status: TaskStatus.todo,
      dueDate: content.dueDate,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.createTask(task);
    return task;
  }
}
