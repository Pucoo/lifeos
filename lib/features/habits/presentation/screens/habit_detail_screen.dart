import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_date_range.dart';
import '../../../../core/time/local_day.dart';
import '../../../../l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../../../../shared/formatting/weekday_names.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../../shared/widgets/week_header.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_log.dart';
import '../../domain/entities/habit_rules.dart';
import '../providers/habit_actions.dart';
import '../providers/habit_providers.dart';
import '../widgets/habit_formatting.dart';
import '../../../../shared/theme/app_spacing.dart';

enum _DayMenu { complete, skip, clear }

/// A habit's history, one week at a time (requirement 4.5), with the
/// week's completion (requirement 4.6). Scheduled days that can be logged
/// offer completed, skipped and clear.
class HabitDetailScreen extends ConsumerStatefulWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final String habitId;

  @override
  ConsumerState<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends ConsumerState<HabitDetailScreen> {
  /// The shown week's Monday. Null means the current week.
  DateTime? _weekStart;

  @override
  Widget build(BuildContext context) {
    final habits = ref.watch(habitsProvider);
    final Habit? habit = habits.valueOrNull
        ?.where((h) => h.id == widget.habitId)
        .firstOrNull;

    final Widget body;
    if (habits.hasError) {
      body = ErrorView(
        error: habits.error!,
        onRetry: () => ref.invalidate(habitsProvider),
      );
    } else if (!habits.hasValue) {
      body = const LoadingView();
    } else if (habit == null) {
      body = EmptyView(
        icon: Icons.search_off,
        title: context.l10n.habitsNotFoundTitle,
        message: context.l10n.habitsNotFoundMessage,
      );
    } else {
      body = _HabitWeek(
        habit: habit,
        weekStart: _weekStart,
        onWeekChanged: (weekStart) => setState(() => _weekStart = weekStart),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(habit?.name ?? context.l10n.habitsDetailFallbackTitle),
        actions: [
          if (habit != null)
            IconButton(
              tooltip: context.l10n.commonEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(AppRoutes.editHabit(habit.id)),
            ),
        ],
      ),
      body: body,
    );
  }
}

class _HabitWeek extends ConsumerWidget {
  const _HabitWeek({
    required this.habit,
    required this.weekStart,
    required this.onWeekChanged,
  });

  final Habit habit;

  /// Null means the current week.
  final DateTime? weekStart;
  final ValueChanged<DateTime?> onWeekChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = localDateOnly(ref.watch(clockProvider)());
    final currentWeek = localWeekStart(today);
    final shownWeek = weekStart ?? currentWeek;
    final range = LocalDateRange.week(shownWeek);
    final logs = ref.watch(habitLogsProvider(range));

    return Column(
      children: [
        WeekHeader(
          weekStart: shownWeek,
          isCurrentWeek: shownWeek == currentWeek,
          onPrevious: () => onWeekChanged(addLocalDays(shownWeek, -7)),
          onNext: () => onWeekChanged(addLocalDays(shownWeek, 7)),
          onThisWeek: () => onWeekChanged(null),
        ),
        Expanded(
          child: logs.when(
            loading: () => const LoadingView(),
            error: (error, _) => ErrorView(
              error: error,
              onRetry: () => ref.invalidate(habitLogsProvider(range)),
            ),
            data: (logs) => _WeekDays(
              habit: habit,
              weekStart: shownWeek,
              today: today,
              logs: [
                for (final log in logs)
                  if (log.habitId == habit.id) log,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekDays extends ConsumerWidget {
  const _WeekDays({
    required this.habit,
    required this.weekStart,
    required this.today,
    required this.logs,
  });

  final Habit habit;
  final DateTime weekStart;
  final DateTime today;
  final List<HabitLog> logs;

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
    final l10n = context.l10n;
    final locale = context.localeName;
    final actions = ref.read(habitActionsProvider.notifier);
    final completion = calculateHabitCompletion(
      habit: habit,
      logs: logs,
      weekStart: weekStart,
      today: today,
    );
    final ratio = completion.ratio;
    final statusByDate = {
      for (final log in logs) localDateOnly(log.date): log.status,
    };

    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.m,
          AppSpacing.s,
          AppSpacing.m,
          AppSpacing.s,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formatHabitCompletion(context, completion),
              style: theme.textTheme.titleMedium,
            ),
            if (ratio != null) ...[
              const SizedBox(height: AppSpacing.s),
              LinearProgressIndicator(
                value: ratio,
                semanticsLabel: l10n.habitsWeeklyCompletionSemantic,
              ),
            ],
            if (habit.description != null) ...[
              const SizedBox(height: AppSpacing.s),
              Text(habit.description!, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    ];

    for (var i = 0; i < 7; i++) {
      final day = addLocalDays(weekStart, i);
      if (!habit.isScheduledOn(day)) continue;
      final status = statusByDate[day];
      final canLog = canLogHabitOn(habit, day, today);
      final subtitle = switch (status) {
        HabitLogStatus.completed => l10n.habitsStatusCompleted,
        HabitLogStatus.skipped => l10n.habitsStatusSkipped,
        null when day.isAfter(today) => l10n.habitsStatusUpcoming,
        null when day.isBefore(habit.startDate) =>
          l10n.habitsStatusBeforeCreated,
        null => l10n.habitsStatusNotLogged,
      };
      children.add(
        ListTile(
          leading: Icon(switch (status) {
            HabitLogStatus.completed => Icons.check_circle,
            HabitLogStatus.skipped => Icons.skip_next,
            null => Icons.radio_button_unchecked,
          }),
          title: Text(
            '${weekdayName(day.weekday, locale)}, '
            '${DateFormat.MMMd(locale).format(day)}',
          ),
          subtitle: Text(subtitle),
          trailing: canLog
              ? PopupMenuButton<_DayMenu>(
                  tooltip: l10n.habitsLogActionsTooltip,
                  onSelected: (selected) => _run(context, () {
                    switch (selected) {
                      case _DayMenu.complete:
                        return actions.setLog(
                          habit.id,
                          day,
                          HabitLogStatus.completed,
                        );
                      case _DayMenu.skip:
                        return actions.setLog(
                          habit.id,
                          day,
                          HabitLogStatus.skipped,
                        );
                      case _DayMenu.clear:
                        return actions.clearLog(habit.id, day);
                    }
                  }),
                  itemBuilder: (context) => [
                    if (status != HabitLogStatus.completed)
                      PopupMenuItem(
                        value: _DayMenu.complete,
                        child: Text(l10n.habitsMarkCompleted),
                      ),
                    if (status != HabitLogStatus.skipped)
                      PopupMenuItem(
                        value: _DayMenu.skip,
                        child: Text(l10n.habitsMarkSkipped),
                      ),
                    if (status != null)
                      PopupMenuItem(
                        value: _DayMenu.clear,
                        child: Text(l10n.habitsClear),
                      ),
                  ],
                )
              : null,
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      children: children,
    );
  }
}
