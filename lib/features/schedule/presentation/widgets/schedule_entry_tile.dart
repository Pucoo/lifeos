import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/schedule_entry.dart';
import 'schedule_formatting.dart';

/// One event in a list. Tapping opens the edit screen.
class ScheduleEntryTile extends StatelessWidget {
  const ScheduleEntryTile({super.key, required this.entry});

  final ScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final description = entry.description;
    final time = formatTimeRange(
      context,
      entry.startMinuteOfDay,
      entry.endMinuteOfDay,
    );
    return ListTile(
      leading: Icon(
        entry.isRecurring ? Icons.repeat : Icons.event,
        semanticLabel: entry.isRecurring
            ? l10n.scheduleWeeklyEventLabel
            : l10n.scheduleOneTimeEventLabel,
      ),
      title: Text(entry.title),
      subtitle: Text(
        description == null ? time : '$time\n$description',
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: description != null,
      onTap: () => context.push(AppRoutes.editSchedule(entry.id)),
    );
  }
}
