import 'package:flutter/material.dart';

import '../../core/time/local_day.dart';

/// Previous/next week buttons around the week's date range, with a
/// "This week" button when another week is shown.
class WeekHeader extends StatelessWidget {
  const WeekHeader({
    super.key,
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
