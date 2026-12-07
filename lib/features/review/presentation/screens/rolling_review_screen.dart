import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_day.dart';
import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../capture/domain/entities/capture.dart';
import '../../../capture/presentation/providers/capture_providers.dart';
import '../../../capture/presentation/screens/inbox_screen.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/providers/task_actions.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../domain/entities/rolling_summary.dart';
import '../providers/daily_providers.dart';
import '../widgets/review_section_card.dart';

/// How many open tasks are listed before "View all tasks".
const _openTasksShown = 5;

/// The Rolling Review (`/rolling-review`, 1.0 spec section 7): the last few
/// days at a glance, with captures and overdue tasks to process directly.
class RollingReviewScreen extends ConsumerWidget {
  const RollingReviewScreen({super.key});

  void _retry(WidgetRef ref) {
    ref.invalidate(settingsProvider);
    ref.invalidate(tasksProvider(null));
    ref.invalidate(habitsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(rollingSummaryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reviewRollingTitle)),
      body: summary.when(
        loading: () => const LoadingView(),
        error: (error, _) =>
            ErrorView(error: error, onRetry: () => _retry(ref)),
        data: (summary) => _Summary(summary: summary),
      ),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.summary});

  final RollingSummary summary;

  Future<void> _reschedule(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final today = localDateOnly(ref.read(clockProvider)());
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final picked = await showDatePicker(
      context: context,
      initialDate: addLocalDays(today, 1),
      firstDate: today,
      lastDate: DateTime(today.year + 5),
    );
    if (picked == null) return;
    final failure = await ref
        .read(taskActionsProvider.notifier)
        .reschedule(task.id, picked);
    if (!context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            failure == null
                ? l10n.reviewRescheduled
                : context.failureMessage(failure),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);
    final period = summary.period;
    final inbox = ref.watch(capturesProvider(CaptureStatus.inbox));
    final days = period.last.difference(period.first).inDays + 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.s,
        AppSpacing.m,
        AppSpacing.l,
      ),
      children: [
        Text(
          l10n.reviewRollingPeriod(
            days,
            localizations.formatMediumDate(period.first),
            localizations.formatMediumDate(period.last),
          ),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.m),
        ReviewSectionCard(
          title: l10n.reviewRollingDoneTitle,
          child: summary.done.isEmpty
              ? Text(l10n.reviewRollingNothingDone)
              : Column(
                  children: [
                    for (final task in summary.done)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.check_circle_outline),
                        title: Text(task.title),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.m),
        ReviewSectionCard(
          title: l10n.reviewEarlierTitle,
          subtitle: l10n.reviewEarlierSubtitle,
          child: summary.overdue.isEmpty
              ? Text(l10n.reviewEarlierEmpty)
              : Column(
                  children: [
                    for (final task in summary.overdue)
                      ListTile(
                        key: ValueKey('overdue-${task.id}'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(task.title),
                        subtitle: Text(
                          l10n.reviewDueOn(
                            localizations.formatMediumDate(task.dueDate!),
                          ),
                        ),
                        trailing: TextButton(
                          onPressed: () => _reschedule(context, ref, task),
                          child: Text(l10n.reviewReschedule),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.m),
        ReviewSectionCard(
          title: l10n.reviewStillOpenTitle,
          subtitle: l10n.reviewOpenCount(summary.open.length),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final task in summary.open.take(_openTasksShown))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(task.title),
                  subtitle: task.dueDate == null
                      ? null
                      : Text(
                          l10n.reviewDueOn(
                            localizations.formatMediumDate(task.dueDate!),
                          ),
                        ),
                ),
              TextButton(
                onPressed: () => context.push(AppRoutes.tasks),
                child: Text(l10n.reviewViewAllTasks),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        ReviewSectionCard(
          title: l10n.captureInboxTitle,
          child: inbox.when(
            loading: () => const LoadingView(),
            error: (error, _) => ErrorView(
              error: error,
              onRetry: () =>
                  ref.invalidate(capturesProvider(CaptureStatus.inbox)),
            ),
            data: (captures) => captures.isEmpty
                ? Text(l10n.reviewInboxEmpty)
                : Column(
                    children: [
                      for (final capture in captures)
                        CaptureTile(
                          key: ValueKey(capture.id),
                          capture: capture,
                        ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        ReviewSectionCard(
          title: l10n.reviewHabitsTitle,
          child: summary.habits.isEmpty
              ? Text(l10n.reviewNoActiveHabits)
              : Column(
                  children: [
                    for (final item in summary.habits)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.habit.name),
                        subtitle: Text(_habitText(context, item)),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

String _habitText(BuildContext context, HabitPeriodSummary item) {
  final l10n = context.l10n;
  if (item.scheduled == 0) return l10n.reviewHabitNotScheduled;
  return item.skipped == 0
      ? l10n.reviewHabitProgress(item.completed, item.scheduled)
      : l10n.reviewHabitProgressSkipped(
          item.completed,
          item.scheduled,
          item.skipped,
        );
}
