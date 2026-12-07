import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/time/local_day.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/schedule_entry.dart';
import '../../domain/entities/schedule_rules.dart';
import '../providers/schedule_providers.dart';
import '../widgets/schedule_entry_tile.dart';
import '../widgets/schedule_formatting.dart';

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
          _WeekHeader(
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

class _WeekHeader extends StatelessWidget {
  const _WeekHeader({
    required this.weekStart,
    required this.isCurrentWeek,
    required this.onPrevious,
    required this.onNext,
    required this.onThisWeek,
  });

  final DateTime weekStart;
  final bool isCurrentWeek;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onThisWeek;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final range =
        '${localizations.formatShortMonthDay(weekStart)} – '
        '${localizations.formatShortMonthDay(addLocalDays(weekStart, 6))}';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous week',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              range,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (!isCurrentWeek)
            TextButton(onPressed: onThisWeek, child: const Text('This week')),
          IconButton(
            tooltip: 'Next week',
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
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
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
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
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
      padding: const EdgeInsets.only(bottom: 88),
      children: children,
    );
  }
}
