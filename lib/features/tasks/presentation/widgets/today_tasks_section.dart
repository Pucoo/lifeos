import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/widgets/state_views.dart';
import '../providers/task_providers.dart';
import 'task_tile.dart';
import '../../../../shared/theme/app_spacing.dart';

/// Tasks due today plus the "View All Tasks" action, shown on the Today
/// screen (requirements 1.3, 1.6 and 1.7).
class TodayTasksSection extends ConsumerWidget {
  const TodayTasksSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksDueTodayProvider);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              AppSpacing.s,
              AppSpacing.s,
              0,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  "Today's tasks",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () => context.push(AppRoutes.tasks),
                  child: const Text('View All Tasks'),
                ),
              ],
            ),
          ),
          tasks.when(
            loading: () => const LoadingView(),
            error: (error, _) => ErrorView(
              error: error,
              onRetry: () => ref.invalidate(tasksDueTodayProvider),
            ),
            data: (tasks) => tasks.isEmpty
                ? const Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.m,
                      AppSpacing.s,
                      AppSpacing.m,
                      AppSpacing.m,
                    ),
                    child: Text('No tasks due today.'),
                  )
                : Column(
                    children: [for (final task in tasks) TaskTile(task: task)],
                  ),
          ),
        ],
      ),
    );
  }
}
