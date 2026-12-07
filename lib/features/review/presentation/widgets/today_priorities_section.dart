import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_day.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../tasks/presentation/widgets/task_tile.dart';
import '../providers/daily_providers.dart';

/// The priorities picked in yesterday's Daily Wrap-up, shown first on Today
/// (requirement 6.4). Hidden when there are none. Loading and errors stay
/// quiet here; the task section below shows task errors.
class TodayPrioritiesSection extends ConsumerWidget {
  const TodayPrioritiesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = localDateOnly(ref.watch(clockProvider)());
    final tasks = ref.watch(priorityTasksProvider(today)).valueOrNull;
    if (tasks == null || tasks.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                AppSpacing.m,
                AppSpacing.m,
                0,
              ),
              child: Text(
                context.l10n.reviewTodayPriorities,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final task in tasks)
              TaskTile(key: ValueKey('today-priority-${task.id}'), task: task),
          ],
        ),
      ),
    );
  }
}
