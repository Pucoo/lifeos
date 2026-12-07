import 'package:flutter/material.dart';

import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/task.dart';

/// Display label for a canonical lowercase area, e.g. `learning` becomes
/// `Learning`. Display only; never written back (design.md section 6.2).
String formatTaskArea(String area) =>
    area.isEmpty ? area : area[0].toUpperCase() + area.substring(1);

/// A local due date, e.g. `Mon, Mar 9`. The year is added when it differs
/// from the year of [now].
String formatTaskDate(BuildContext context, DateTime date, DateTime now) {
  final text = MaterialLocalizations.of(context).formatMediumDate(date);
  return date.year == now.year ? text : '$text, ${date.year}';
}

/// Localized names for task statuses and priorities.
extension TaskStatusText on TaskStatus {
  String text(AppLocalizations l10n) => switch (this) {
    TaskStatus.todo => l10n.tasksStatusTodo,
    TaskStatus.inProgress => l10n.tasksStatusInProgress,
    TaskStatus.done => l10n.tasksStatusDone,
    TaskStatus.archived => l10n.tasksStatusArchived,
  };
}

extension TaskPriorityText on TaskPriority {
  String text(AppLocalizations l10n) => switch (this) {
    TaskPriority.low => l10n.tasksPriorityLow,
    TaskPriority.medium => l10n.tasksPriorityMedium,
    TaskPriority.high => l10n.tasksPriorityHigh,
  };
}

/// Menu label for moving a task from [from] to [to].
String taskStatusActionLabel(
  AppLocalizations l10n,
  TaskStatus from,
  TaskStatus to,
) {
  if (to == TaskStatus.archived) return l10n.tasksActionArchive;
  if (from == TaskStatus.archived) return l10n.tasksActionRestore;
  return switch (to) {
    TaskStatus.todo => l10n.tasksActionMarkTodo,
    TaskStatus.inProgress => l10n.tasksActionMarkInProgress,
    TaskStatus.done => l10n.tasksActionMarkDone,
    TaskStatus.archived => l10n.tasksActionArchive,
  };
}
