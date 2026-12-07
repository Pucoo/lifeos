import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_log.dart';
import '../../domain/entities/habit_rules.dart';
import '../providers/habit_actions.dart';
import 'habit_dialogs.dart';
import 'habit_formatting.dart';
import '../../../../shared/theme/app_spacing.dart';

enum _HabitMenu { complete, skip, clear, edit, remove }

/// One habit in the Habits list: today's checkbox, schedule and weekly
/// completion, and a menu (requirement 4.3).
class HabitTile extends ConsumerWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.logs,
    required this.today,
  });

  final Habit habit;

  /// This week's logs of [habit].
  final List<HabitLog> logs;

  /// The local date of today.
  final DateTime today;

  HabitLogStatus? get _todayStatus {
    for (final log in logs) {
      if (localDateOnly(log.date) == today) return log.status;
    }
    return null;
  }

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
    final actions = ref.read(habitActionsProvider.notifier);
    final status = _todayStatus;
    final canLogToday = canLogHabitOn(habit, today, today);
    final completion = calculateHabitCompletion(
      habit: habit,
      logs: logs,
      weekStart: localWeekStart(today),
      today: today,
    );
    final parts = [
      formatHabitWeekdays(context, habit.weekdays),
      if (status == HabitLogStatus.skipped) context.l10n.habitsSkippedToday,
      formatHabitCompletion(context, completion),
    ];

    return ListTile(
      leading: canLogToday
          ? Checkbox(
              tristate: true,
              // A skipped day shows as a dash.
              value: switch (status) {
                HabitLogStatus.completed => true,
                HabitLogStatus.skipped => null,
                null => false,
              },
              semanticLabel: status == HabitLogStatus.completed
                  ? context.l10n.habitsClearForTodaySemantic(habit.name)
                  : context.l10n.habitsMarkCompletedTodaySemantic(habit.name),
              onChanged: (_) => _run(
                context,
                () => status == HabitLogStatus.completed
                    ? actions.clearLog(habit.id, today)
                    : actions.setLog(habit.id, today, HabitLogStatus.completed),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Icon(
                Icons.event_busy_outlined,
                semanticLabel: context.l10n.habitsNotScheduledTodaySemantic,
              ),
            ),
      title: Text(habit.name),
      subtitle: Text(parts.join(' · ')),
      trailing: PopupMenuButton<_HabitMenu>(
        tooltip: context.l10n.habitsActionsTooltip,
        onSelected: (selected) =>
            _onMenuSelected(context, ref, actions, selected),
        itemBuilder: (context) => [
          if (canLogToday && status != HabitLogStatus.completed)
            PopupMenuItem(
              value: _HabitMenu.complete,
              child: Text(context.l10n.habitsMarkCompleted),
            ),
          if (canLogToday && status != HabitLogStatus.skipped)
            PopupMenuItem(
              value: _HabitMenu.skip,
              child: Text(context.l10n.habitsSkipToday),
            ),
          if (canLogToday && status != null)
            PopupMenuItem(
              value: _HabitMenu.clear,
              child: Text(context.l10n.habitsClearTodayLog),
            ),
          PopupMenuItem(
            value: _HabitMenu.edit,
            child: Text(context.l10n.commonEdit),
          ),
          PopupMenuItem(
            value: _HabitMenu.remove,
            child: Text(context.l10n.habitsRemove),
          ),
        ],
      ),
      onTap: () => context.push(AppRoutes.habitDetail(habit.id)),
    );
  }

  Future<void> _onMenuSelected(
    BuildContext context,
    WidgetRef ref,
    HabitActions actions,
    _HabitMenu selected,
  ) async {
    switch (selected) {
      case _HabitMenu.complete:
        await _run(
          context,
          () => actions.setLog(habit.id, today, HabitLogStatus.completed),
        );
      case _HabitMenu.skip:
        await _run(
          context,
          () => actions.setLog(habit.id, today, HabitLogStatus.skipped),
        );
      case _HabitMenu.clear:
        await _run(context, () => actions.clearLog(habit.id, today));
      case _HabitMenu.edit:
        await context.push(AppRoutes.editHabit(habit.id));
      case _HabitMenu.remove:
        if (!await confirmRemoveHabit(context) || !context.mounted) return;
        await _run(context, () => actions.deactivate(habit.id));
    }
  }
}
