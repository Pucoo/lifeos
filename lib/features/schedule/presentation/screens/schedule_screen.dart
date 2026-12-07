import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_day.dart';
import '../../../../shared/formatting/weekday_names.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../../shared/widgets/week_header.dart';
import '../../domain/entities/schedule_entry.dart';
import '../../domain/entities/schedule_rules.dart';
import '../providers/schedule_providers.dart';
import '../widgets/schedule_entry_tile.dart';
import '../../../../shared/theme/app_spacing.dart';

/// The weekly schedule (Monday to Sunday) with week navigation. Events are
/// shown per day in chronological order (requirement 3.4).
class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  /// The shown week's Monday. Null means the current week.
  DateTime? _weekStart;

  void _shiftWeek(DateTime current, int weeks) =>
      setState(() => _weekStart = addLocalDays(current, 7 * weeks));

  @override
  Widget build(BuildContext context) {
    final today = localDateOnly(ref.watch(clockProvider)());
    final currentWeek = localWeekStart(today);
    final weekStart = _weekStart ?? currentWeek;
    final provider = weeklyScheduleProvider(weekStart);
    final entries = ref.watch(provider);

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newSchedule),
        icon: const Icon(Icons.add),
        label: const Text('New event'),
      ),
      body: Column(
        children: [
          WeekHeader(
            weekStart: weekStart,
            isCurrentWeek: weekStart == currentWeek,
            onPrevious: () => _shiftWeek(weekStart, -1),
            onNext: () => _shiftWeek(weekStart, 1),
            onThisWeek: () => setState(() => _weekStart = null),
          ),
          Expanded(
            child: entries.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                error: error,
                onRetry: () => ref.invalidate(provider),
              ),
              data: (entries) => entries.isEmpty
                  ? const EmptyView(
                      icon: Icons.calendar_month_outlined,
                      title: 'No events this week',
                      message: 'Tap "New event" to add one.',
                    )
                  : _WeekList(
                      weekStart: weekStart,
                      today: today,
                      entries: entries,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekList extends StatelessWidget {
  const _WeekList({
    required this.weekStart,
    required this.today,
    required this.entries,
  });

  final DateTime weekStart;
  final DateTime today;
  final List<ScheduleEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final children = <Widget>[];
    for (var i = 0; i < 7; i++) {
      final day = addLocalDays(weekStart, i);
      final isToday = day == today;
      final dayEntries = entriesForDay(entries, day);
      children.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            AppSpacing.m,
            AppSpacing.m,
            AppSpacing.xs,
          ),
          child: Text(
            '${weekdayName(day.weekday)}, '
            '${localizations.formatShortMonthDay(day)}'
            '${isToday ? ' (today)' : ''}',
            style: theme.textTheme.titleSmall?.copyWith(
              color: isToday ? theme.colorScheme.primary : null,
            ),
          ),
        ),
      );
      if (dayEntries.isEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            child: Text(
              'No events',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
        );
      } else {
        for (final entry in dayEntries) {
          children.add(ScheduleEntryTile(entry: entry));
        }
      }
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.fabClearance),
      children: children,
    );
  }
}
