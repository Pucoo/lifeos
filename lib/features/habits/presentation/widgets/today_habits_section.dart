import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_date_range.dart';
import '../../../../core/time/local_day.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/habit_rules.dart';
import '../providers/habit_providers.dart';
import 'habit_tile.dart';
import '../../../../shared/theme/app_spacing.dart';

/// Habits scheduled today with their check-in, plus a link to the Habits
/// tab, shown on the Today screen (requirements 1.4 and 1.6).
class TodayHabitsSection extends ConsumerWidget {
  const TodayHabitsSection({super.key});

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
    } else {
      final todays = [
        for (final habit in habits.requireValue)
          if (canLogHabitOn(habit, today, today)) habit,
      ];
      body = todays.isEmpty
          ? Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                AppSpacing.s,
                AppSpacing.m,
                AppSpacing.m,
              ),
              child: Text(context.l10n.habitsNoneScheduledToday),
            )
          : Column(
              children: [
                for (final habit in todays)
                  HabitTile(
                    key: ValueKey(habit.id),
                    habit: habit,
                    logs: [
                      for (final log in logs.requireValue)
                        if (log.habitId == habit.id) log,
                    ],
                    today: today,
                  ),
              ],
            );
    }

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
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.habitsTodaySectionTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.habits),
                  child: Text(context.l10n.habitsViewHabits),
                ),
              ],
            ),
          ),
          body,
        ],
      ),
    );
  }
}
