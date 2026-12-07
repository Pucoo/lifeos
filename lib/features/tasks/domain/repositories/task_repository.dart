import '../../../../core/time/local_day.dart';
import '../entities/task.dart';

/// A status change to store, computed by the domain (design.md 6.3).
class TaskStatusUpdate {
  const TaskStatusUpdate({
    required this.id,
    required this.expectedStatus,
    required this.status,
    required this.completedAt,
    required this.updatedAt,
  });

  final String id;

  /// The status the change was validated against. The write only happens if
  /// the stored status still equals it.
  final TaskStatus expectedStatus;
  final TaskStatus status;
  final DateTime? completedAt;
  final DateTime updatedAt;
}

/// Task persistence contract (design.md section 7).
///
/// Business rules (validation, status transitions, completion time) live in
/// the use cases. Implementations only store and load data, and throw
/// `Failure`s from `core/failures/failure.dart`:
/// - `NotFoundFailure` when a target task does not exist.
/// - `DatabaseFailure` when the database fails.
abstract interface class TaskRepository {
  /// Tasks in default order. With no [status], archived tasks are excluded.
  Stream<List<Task>> watchTasks({TaskStatus? status});

  /// Non-archived tasks due within [day], in default order.
  Stream<List<Task>> watchTasksForDate(LocalDayRange day);

  /// Tasks whose completion time is inside [range], in completion order
  /// (design.md section 6.3): status done, or archived with a completion
  /// time. Tasks with no completion time are never returned.
  Stream<List<Task>> watchTasksCompletedIn(LocalDayRange range);

  /// Throws `NotFoundFailure` if there is no task with [id].
  Future<Task> getTask(String id);

  /// Distinct areas used by any task, sorted.
  Future<List<String>> getUsedAreas();

  Future<void> createTask(Task task);

  /// Stores content fields (title, description, priority, area, due date)
  /// and `updatedAt`. Never changes status or completion time.
  Future<void> updateTask(Task task);

  /// Stores a status change. Throws `NotFoundFailure` if the task does not
  /// exist and `ValidationFailure` if its status is no longer
  /// [TaskStatusUpdate.expectedStatus].
  Future<void> updateStatus(TaskStatusUpdate update);
}
