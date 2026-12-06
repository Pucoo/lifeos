import 'task_priority.dart';
import 'task_status.dart';

export 'task_priority.dart';
export 'task_status.dart';

/// An immutable user task (design.md section 6.1).
///
/// - [dueDate] is a local calendar date at local midnight, or null.
/// - [completedAt], [createdAt] and [updatedAt] are UTC instants.
/// - [completedAt] is null for tasks completed before schema version 2.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    this.area,
    required this.status,
    this.dueDate,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? description;
  final TaskPriority priority;

  /// Canonical lowercase area, or null.
  final String? area;
  final TaskStatus status;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isArchived => status == TaskStatus.archived;

  @override
  bool operator ==(Object other) =>
      other is Task &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.priority == priority &&
      other.area == area &&
      other.status == status &&
      other.dueDate == dueDate &&
      other.completedAt == completedAt &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    priority,
    area,
    status,
    dueDate,
    completedAt,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'Task(id: $id, title: $title, status: ${status.name}, '
      'priority: ${priority.name}, area: $area, dueDate: $dueDate, '
      'completedAt: $completedAt)';
}
