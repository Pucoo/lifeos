import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock.dart';
import '../entities/task.dart';
import '../entities/task_rules.dart';
import '../repositories/task_repository.dart';

/// Changes a task's status following the allowed transitions and
/// completion time rules (design.md section 6.3, requirements 2.5, 2.7, 2.8).
class ChangeTaskStatus {
  const ChangeTaskStatus(this._repository, this._clock);

  final TaskRepository _repository;
  final Clock _clock;

  /// Throws `NotFoundFailure` if the task does not exist and
  /// `ValidationFailure` for a same-status or disallowed transition.
  Future<Task> call(String id, TaskStatus status) async {
    final existing = await _repository.getTask(id);
    return _apply(existing, status);
  }

  Future<Task> _apply(Task existing, TaskStatus status) async {
    final from = existing.status;
    if (from == status) {
      throw ValidationFailure(
        'This task is already ${status.label}.',
        code: 'task.alreadyInStatus',
        args: {'status': status.name},
      );
    }
    if (!canChangeTaskStatus(from, status)) {
      throw ValidationFailure(
        'A task cannot move from ${from.label} to ${status.label}.',
        code: 'task.statusChangeNotAllowed',
        args: {'from': from.name, 'to': status.name},
      );
    }

    final now = _clock().toUtc();
    final completedAt = completedAtAfterTransition(
      to: status,
      current: existing.completedAt,
      nowUtc: now,
    );
    await _repository.updateStatus(
      TaskStatusUpdate(
        id: existing.id,
        expectedStatus: from,
        status: status,
        completedAt: completedAt,
        updatedAt: now,
      ),
    );
    return Task(
      id: existing.id,
      title: existing.title,
      description: existing.description,
      priority: existing.priority,
      area: existing.area,
      status: status,
      dueDate: existing.dueDate,
      completedAt: completedAt,
      createdAt: existing.createdAt,
      updatedAt: now,
    );
  }
}

/// Archives a task without deleting it (requirement 2.2).
class ArchiveTask {
  const ArchiveTask(this._changeStatus);

  final ChangeTaskStatus _changeStatus;

  Future<Task> call(String id) => _changeStatus(id, TaskStatus.archived);
}

/// Restores an archived task to todo (requirement 2.9).
class RestoreTask {
  const RestoreTask(this._repository, this._changeStatus);

  final TaskRepository _repository;
  final ChangeTaskStatus _changeStatus;

  /// Throws `ValidationFailure` if the task is not archived.
  Future<Task> call(String id) async {
    final existing = await _repository.getTask(id);
    if (!existing.isArchived) {
      throw const ValidationFailure(
        'Only archived tasks can be restored.',
        code: 'task.onlyArchivedRestorable',
      );
    }
    return _changeStatus._apply(existing, TaskStatus.todo);
  }
}
