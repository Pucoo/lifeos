import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_rules.dart';
import '../providers/task_actions.dart';
import 'task_formatting.dart';
import '../../../../shared/theme/app_spacing.dart';

/// One task in a list: a completion checkbox, details, and a menu that
/// only offers valid status changes (requirement 2.5).
class TaskTile extends ConsumerWidget {
  const TaskTile({super.key, required this.task});

  final Task task;

  bool get _isDone => task.status == TaskStatus.done;

  Future<void> _run(
    BuildContext context,
    Future<Failure?> Function() action,
  ) async {
    final failure = await action();
    if (failure != null && context.mounted) {
      showFailureSnackBar(context, failure);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final actions = ref.read(taskActionsProvider.notifier);
    final now = ref.watch(clockProvider)();
    final overdue = isTaskOverdue(task, now);
    final subtitle = _subtitle(context, now, overdue);

    return ListTile(
      leading: task.isArchived
          ? const Padding(
              padding: EdgeInsets.all(AppSpacing.sm),
              child: Icon(Icons.archive_outlined),
            )
          : Checkbox(
              value: _isDone,
              semanticLabel: _isDone
                  ? context.l10n.tasksCheckboxMarkTodo(task.title)
                  : context.l10n.tasksCheckboxMarkDone(task.title),
              onChanged: (_) => _run(
                context,
                () => actions.changeStatus(
                  task.id,
                  _isDone ? TaskStatus.todo : TaskStatus.done,
                ),
              ),
            ),
      title: Text(
        task.title,
        style: _isDone
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: overdue ? TextStyle(color: theme.colorScheme.error) : null,
            ),
      trailing: PopupMenuButton<_TileAction>(
        tooltip: context.l10n.tasksActionsTooltip,
        onSelected: (selected) => _onMenuSelected(context, actions, selected),
        itemBuilder: (context) => [
          if (!task.isArchived)
            PopupMenuItem(
              value: const _EditAction(),
              child: Text(context.l10n.commonEdit),
            ),
          for (final status in TaskStatus.values)
            if (taskStatusTransitions[task.status]!.contains(status))
              PopupMenuItem(
                value: _StatusAction(status),
                child: Text(
                  taskStatusActionLabel(context.l10n, task.status, status),
                ),
              ),
        ],
      ),
      onTap: task.isArchived
          ? null
          : () => context.push(AppRoutes.editTask(task.id)),
    );
  }

  void _onMenuSelected(
    BuildContext context,
    TaskActions actions,
    _TileAction selected,
  ) {
    switch (selected) {
      case _EditAction():
        context.push(AppRoutes.editTask(task.id));
      case _StatusAction(:final status):
        if (task.isArchived) {
          _run(context, () => actions.restore(task.id));
        } else if (status == TaskStatus.archived) {
          _run(context, () => actions.archive(task.id));
        } else {
          _run(context, () => actions.changeStatus(task.id, status));
        }
    }
  }

  String? _subtitle(BuildContext context, DateTime now, bool overdue) {
    final l10n = context.l10n;
    final dueDate = task.dueDate;
    final area = task.area;
    final parts = [
      if (task.status == TaskStatus.inProgress ||
          task.status == TaskStatus.archived)
        task.status.text(l10n),
      if (area != null) formatTaskArea(area),
      if (dueDate != null)
        overdue
            ? l10n.tasksOverdueOn(formatTaskDate(context, dueDate, now))
            : l10n.tasksDueOn(formatTaskDate(context, dueDate, now)),
      if (task.priority != TaskPriority.medium)
        l10n.tasksPriorityLabel(task.priority.text(l10n)),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

sealed class _TileAction {
  const _TileAction();
}

final class _EditAction extends _TileAction {
  const _EditAction();

  @override
  bool operator ==(Object other) => other is _EditAction;

  @override
  int get hashCode => 0;
}

final class _StatusAction extends _TileAction {
  const _StatusAction(this.status);

  final TaskStatus status;

  @override
  bool operator ==(Object other) =>
      other is _StatusAction && other.status == status;

  @override
  int get hashCode => status.hashCode;
}
