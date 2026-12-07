import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/tables.dart' as storage;
import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/task.dart';

/// Converts between Drift task rows and domain [Task]s.
///
/// Stored strings (`tables.dart`) never change. A row with an unknown
/// status or priority is reported as a [DatabaseFailure] instead of being
/// guessed.
abstract final class TaskMapper {
  static const _statusToStorage = {
    TaskStatus.todo: storage.TaskStatus.todo,
    TaskStatus.inProgress: storage.TaskStatus.inProgress,
    TaskStatus.done: storage.TaskStatus.done,
    TaskStatus.archived: storage.TaskStatus.archived,
  };

  static const _priorityToStorage = {
    TaskPriority.low: storage.TaskPriority.low,
    TaskPriority.medium: storage.TaskPriority.medium,
    TaskPriority.high: storage.TaskPriority.high,
  };

  static String statusToStorage(TaskStatus status) => _statusToStorage[status]!;

  static String priorityToStorage(TaskPriority priority) =>
      _priorityToStorage[priority]!;

  static TaskStatus statusFromStorage(String value) {
    for (final entry in _statusToStorage.entries) {
      if (entry.value == value) return entry.key;
    }
    throw const DatabaseFailure(
      'A saved task has an unknown status.',
      code: 'task.storedStatusInvalid',
    );
  }

  static TaskPriority priorityFromStorage(String value) {
    for (final entry in _priorityToStorage.entries) {
      if (entry.value == value) return entry.key;
    }
    throw const DatabaseFailure(
      'A saved task has an unknown priority.',
      code: 'task.storedPriorityInvalid',
    );
  }

  /// A due date is stored as the UTC milliseconds of its local midnight
  /// (design.md section 5.1).
  static int? dueDateToStorage(DateTime? dueDate) =>
      dueDate == null ? null : localDateOnly(dueDate).millisecondsSinceEpoch;

  /// Any stored instant is read back as its local calendar date.
  static DateTime? dueDateFromStorage(int? ms) => ms == null
      ? null
      : localDateOnly(DateTime.fromMillisecondsSinceEpoch(ms));

  static int instantToStorage(DateTime instant) =>
      instant.toUtc().millisecondsSinceEpoch;

  static DateTime instantFromStorage(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static Task fromRow(db.Task row) {
    final completedAt = row.completedAtUtcMs;
    return Task(
      id: row.id,
      title: row.title,
      description: row.description,
      priority: priorityFromStorage(row.priority),
      area: row.area,
      status: statusFromStorage(row.status),
      dueDate: dueDateFromStorage(row.dueDateUtcMs),
      completedAt: completedAt == null ? null : instantFromStorage(completedAt),
      createdAt: instantFromStorage(row.createdAtUtcMs),
      updatedAt: instantFromStorage(row.updatedAtUtcMs),
    );
  }

  /// A full row for inserting [task].
  static db.TasksCompanion toInsert(Task task) {
    final completedAt = task.completedAt;
    return db.TasksCompanion.insert(
      id: task.id,
      title: task.title,
      description: Value(task.description),
      priority: Value(priorityToStorage(task.priority)),
      area: Value(task.area),
      status: Value(statusToStorage(task.status)),
      dueDateUtcMs: Value(dueDateToStorage(task.dueDate)),
      completedAtUtcMs: Value(
        completedAt == null ? null : instantToStorage(completedAt),
      ),
      createdAtUtcMs: instantToStorage(task.createdAt),
      updatedAtUtcMs: instantToStorage(task.updatedAt),
    );
  }

  /// Content fields and updatedAt only. Status and completion time are
  /// absent, so they are never written by a content update.
  static db.TasksCompanion toContentUpdate(Task task) => db.TasksCompanion(
    title: Value(task.title),
    description: Value(task.description),
    priority: Value(priorityToStorage(task.priority)),
    area: Value(task.area),
    dueDateUtcMs: Value(dueDateToStorage(task.dueDate)),
    updatedAtUtcMs: Value(instantToStorage(task.updatedAt)),
  );

  /// Status, completion time and updatedAt only.
  static db.TasksCompanion toStatusUpdate({
    required TaskStatus status,
    required DateTime? completedAt,
    required DateTime updatedAt,
  }) => db.TasksCompanion(
    status: Value(statusToStorage(status)),
    completedAtUtcMs: Value(
      completedAt == null ? null : instantToStorage(completedAt),
    ),
    updatedAtUtcMs: Value(instantToStorage(updatedAt)),
  );
}
