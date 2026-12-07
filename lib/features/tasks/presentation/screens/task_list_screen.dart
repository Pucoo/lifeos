import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';
import '../widgets/task_formatting.dart';
import '../widgets/task_tile.dart';
import '../../../../shared/theme/app_spacing.dart';

/// List filters. Active shows every non-archived task (the default).
enum TaskListFilter {
  active(null),
  todo(TaskStatus.todo),
  inProgress(TaskStatus.inProgress),
  done(TaskStatus.done),
  archived(TaskStatus.archived);

  const TaskListFilter(this.status);

  final TaskStatus? status;

  String text(AppLocalizations l10n) =>
      status?.text(l10n) ?? l10n.tasksFilterActive;
}

/// All tasks, reached from Today's "View All Tasks" (design.md section 3).
class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  TaskListFilter _filter = TaskListFilter.active;

  @override
  Widget build(BuildContext context) {
    final provider = tasksProvider(_filter.status);
    final tasks = ref.watch(provider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.tasksTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.tasksQuickCaptureTooltip,
            icon: const Icon(Icons.bolt_outlined),
            onPressed: () => context.push(AppRoutes.capture),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newTask),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.tasksNewTask),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.s,
            ),
            child: Row(
              children: [
                for (final filter in TaskListFilter.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: ChoiceChip(
                      label: Text(filter.text(context.l10n)),
                      selected: filter == _filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: tasks.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                error: error,
                onRetry: () => ref.invalidate(provider),
              ),
              data: (tasks) => tasks.isEmpty
                  ? _EmptyTasks(filter: _filter)
                  : ListView.builder(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.fabClearance,
                      ),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) => TaskTile(
                        key: ValueKey(tasks[index].id),
                        task: tasks[index],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.filter});

  final TaskListFilter filter;

  @override
  Widget build(BuildContext context) {
    if (filter == TaskListFilter.active) {
      return EmptyView(
        icon: Icons.task_alt,
        title: context.l10n.tasksEmptyTitle,
        message: context.l10n.tasksEmptyMessage,
      );
    }
    return EmptyView(
      icon: Icons.inbox_outlined,
      title: context.l10n.tasksEmptyFiltered(
        filter.text(context.l10n).toLowerCase(),
      ),
    );
  }
}
