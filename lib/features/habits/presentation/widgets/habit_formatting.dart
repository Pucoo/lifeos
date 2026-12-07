import 'package:flutter/widgets.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/formatting/weekday_names.dart';
import '../../domain/entities/habit_rules.dart';

/// For example `Mon, Wed, Fri`, or `Every day` when all seven are set.
String formatHabitWeekdays(BuildContext context, Set<int> weekdays) {
  if (weekdays.length == 7) return context.l10n.habitsEveryDay;
  final days = weekdays.toList()..sort();
  return days.map((d) => weekdayShortName(d, context.localeName)).join(', ');
}

/// For example `2 of 3 completed` or `1 of 3 completed, 1 skipped`.
/// `No scheduled days yet this week` when nothing counts yet.
String formatHabitCompletion(BuildContext context, HabitCompletion completion) {
  final l10n = context.l10n;
  if (completion.scheduled == 0) return l10n.habitsNoScheduledDaysYet;
  return completion.skipped == 0
      ? l10n.habitsCompletion(completion.completed, completion.scheduled)
      : l10n.habitsCompletionWithSkipped(
          completion.completed,
          completion.scheduled,
          completion.skipped,
        );
}
