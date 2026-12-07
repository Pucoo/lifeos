import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_date_range.dart';
import '../../../../core/time/local_day.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/state_views.dart';
import '../providers/habit_providers.dart';
import '../widgets/habit_tile.dart';
import '../../../../shared/theme/app_spacing.dart';

/// Active habits with today's check-in and this week's completion
/// (requirements 4.1, 4.3, 4.6).
class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = localDateOnly(ref.watch(clockProvider)());
    final range = LocalDateRange.week(localWeekStart(today));
    final habits = ref.watch(habitsProvider);
    final logs = ref.watch(habitLogsProvider(range));

    void retry() {
      ref.invalidate(habitsProvider);
      ref.invalidate(habitLogsProvider(range));
    }

    final Widget body;
    if (habits.hasError) {
      body = ErrorView(error: habits.error!, onRetry: retry);
    } else if (logs.hasError) {
      body = ErrorView(error: logs.error!, onRetry: retry);
    } else if (!habits.hasValue || !logs.hasValue) {
      body = const LoadingView();
    } else if (habits.requireValue.isEmpty) {
      body = EmptyView(
        icon: Icons.self_improvement,
        title: context.l10n.habitsEmptyTitle,
        message: context.l10n.habitsEmptyMessage,
      );
    } else {
      final allLogs = logs.requireValue;
      body = ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.fabClearance),
        children: [
          for (final habit in habits.requireValue)
            HabitTile(
              key: ValueKey(habit.id),
              habit: habit,
              logs: [
                for (final log in allLogs)
                  if (log.habitId == habit.id) log,
              ],
              today: today,
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.habitsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newHabit),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.habitsNewHabit),
      ),
      body: body,
    );
  }
}
