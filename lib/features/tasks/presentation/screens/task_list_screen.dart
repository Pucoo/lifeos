import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';
import '../widgets/task_tile.dart';
import '../../../../shared/theme/app_spacing.dart';

/// List filters. Active shows every non-archived task (the default).
enum TaskListFilter {
  active('Active', null),
  todo('To do', TaskStatus.todo),
  inProgress('In progress', TaskStatus.inProgress),
  done('Done', TaskStatus.done),
  archived('Archived', TaskStatus.archived);

  const TaskListFilter(this.label, this.status);

  final String label;
  final TaskStatus? status;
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
        title: const Text('Tasks'),
        actions: [
          IconButton(
            tooltip: 'Quick capture',
            icon: const Icon(Icons.bolt_outlined),
            onPressed: () => context.push(AppRoutes.capture),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newTask),
        icon: const Icon(Icons.add),
        label: const Text('New task'),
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
                      label: Text(filter.label),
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
      return const EmptyView(
        icon: Icons.task_alt,
        title: 'No tasks yet',
        message: 'Tap "New task" to add one.',
      );
    }
    return EmptyView(
      icon: Icons.inbox_outlined,
      title: 'No ${filter.label.toLowerCase()} tasks',
    );
  }
}
