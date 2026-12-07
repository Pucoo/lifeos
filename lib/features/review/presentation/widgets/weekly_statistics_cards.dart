import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../habits/domain/entities/habit_rules.dart';
import '../../domain/entities/weekly_statistics.dart';
import '../../../../shared/theme/app_spacing.dart';

String _completionText(BuildContext context, HabitCompletion completion) {
  final l10n = context.l10n;
  return completion.skipped == 0
      ? l10n.reviewCompletion(completion.completed, completion.scheduled)
      : l10n.reviewCompletionSkipped(
          completion.completed,
          completion.scheduled,
          completion.skipped,
        );
}

/// Tasks completed in the week (requirement 5.1).
class CompletedTasksCard extends StatelessWidget {
  const CompletedTasksCard({super.key, required this.statistics});

  final WeeklyStatistics statistics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);
    final tasks = statistics.completedTasks;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.s,
            ),
            child: Text(
              tasks.isEmpty
                  ? l10n.reviewTasksCompletedTitle
                  : l10n.reviewTasksCompletedCount(tasks.length),
              style: theme.textTheme.titleMedium,
            ),
          ),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                0,
                AppSpacing.m,
                AppSpacing.m,
              ),
              child: Text(l10n.reviewNoTasksCompleted),
            )
          else
            for (final task in tasks)
              ListTile(
                key: ValueKey(task.id),
                leading: const Icon(Icons.check_circle_outline),
                title: Text(task.title),
                subtitle: Text(
                  localizations.formatMediumDate(task.completedAt!.toLocal()),
                ),
              ),
        ],
      ),
    );
  }
}

/// Habit completion in the week (requirement 5.2).
class HabitStatisticsCard extends StatelessWidget {
  const HabitStatisticsCard({super.key, required this.statistics});

  final WeeklyStatistics statistics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final habits = statistics.habits;
    final totals = statistics.habitTotals;
    final ratio = totals.ratio;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.s,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.reviewHabitsTitle,
                  style: theme.textTheme.titleMedium,
                ),
                if (ratio != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(_completionText(context, totals)),
                  const SizedBox(height: AppSpacing.s),
                  LinearProgressIndicator(
                    value: ratio,
                    semanticsLabel: l10n.reviewHabitCompletionSemantics,
                  ),
                ],
              ],
            ),
          ),
          if (habits.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                0,
                AppSpacing.m,
                AppSpacing.m,
              ),
              child: Text(l10n.reviewNoHabitsThisWeek),
            )
          else
            for (final summary in habits)
              ListTile(
                key: ValueKey(summary.habit.id),
                title: Text(summary.habit.name),
                subtitle: Text(_completionText(context, summary.completion)),
              ),
        ],
      ),
    );
  }
}
