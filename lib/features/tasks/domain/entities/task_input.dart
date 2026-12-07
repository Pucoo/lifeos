import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import 'task_priority.dart';

/// Maximum title length after trimming. Matches the Drift column check.
const taskTitleMaxLength = 200;

/// Maximum area length after normalization.
const taskAreaMaxLength = 50;

/// Areas offered by the task form. Custom areas are also allowed.
const suggestedTaskAreas = [
  'work',
  'learning',
  'coding',
  'content',
  'health',
  'personal',
];

/// The user-editable content of a task, as entered in the form.
///
/// Use [normalized] before saving. It applies the rules in design.md
/// section 6.2 and throws [ValidationFailure] for invalid input.
class TaskInput {
  const TaskInput({
    required this.title,
    this.description,
    this.priority = TaskPriority.medium,
    this.area,
    this.dueDate,
  });

  final String title;
  final String? description;
  final TaskPriority priority;
  final String? area;

  /// Any time on the due day. Only the local calendar date is kept.
  final DateTime? dueDate;

  /// Returns the normalized input, or throws [ValidationFailure].
  TaskInput normalized() {
    final dueDate = this.dueDate;
    return TaskInput(
      title: normalizeTaskTitle(title),
      description: normalizeTaskDescription(description),
      priority: priority,
      area: normalizeTaskArea(area),
      dueDate: dueDate == null ? null : localDateOnly(dueDate),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TaskInput &&
      other.title == title &&
      other.description == description &&
      other.priority == priority &&
      other.area == area &&
      other.dueDate == dueDate;

  @override
  int get hashCode => Object.hash(title, description, priority, area, dueDate);
}

/// Trims the title. Rejects empty titles and titles over
/// [taskTitleMaxLength] characters. Internal whitespace and case are kept.
String normalizeTaskTitle(String raw) {
  final title = raw.trim();
  if (title.isEmpty) {
    throw const ValidationFailure(
      'Title is required.',
      code: 'task.titleRequired',
    );
  }
  if (title.length > taskTitleMaxLength) {
    throw const ValidationFailure(
      'Title must be at most $taskTitleMaxLength characters.',
      code: 'task.titleTooLong',
      args: {'max': taskTitleMaxLength},
    );
  }
  return title;
}

/// Trims the description. Empty becomes null.
String? normalizeTaskDescription(String? raw) {
  final description = raw?.trim();
  return (description == null || description.isEmpty) ? null : description;
}

/// Trims and lowercases the area. Empty becomes null. Internal spaces are
/// kept. Rejects areas over [taskAreaMaxLength] characters.
String? normalizeTaskArea(String? raw) {
  final area = raw?.trim().toLowerCase();
  if (area == null || area.isEmpty) return null;
  if (area.length > taskAreaMaxLength) {
    throw const ValidationFailure(
      'Area must be at most $taskAreaMaxLength characters.',
      code: 'task.areaTooLong',
      args: {'max': taskAreaMaxLength},
    );
  }
  return area;
}
