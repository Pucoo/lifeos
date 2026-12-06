import 'package:flutter/material.dart';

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

/// Menu label for moving a task from [from] to [to].
String taskStatusActionLabel(TaskStatus from, TaskStatus to) {
  if (to == TaskStatus.archived) return 'Archive';
  if (from == TaskStatus.archived) return 'Restore';
  return 'Mark as ${to.label}';
}
