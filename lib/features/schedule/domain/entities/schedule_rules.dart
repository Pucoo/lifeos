import 'schedule_entry.dart';

/// Stable display order (design.md section 11.3): start time, then end
/// time, then title (case-insensitive), then id.
int compareScheduleEntries(ScheduleEntry a, ScheduleEntry b) {
  final byStart = a.startMinuteOfDay.compareTo(b.startMinuteOfDay);
  if (byStart != 0) return byStart;
  final byEnd = a.endMinuteOfDay.compareTo(b.endMinuteOfDay);
  if (byEnd != 0) return byEnd;
  final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
  if (byTitle != 0) return byTitle;
  return a.id.compareTo(b.id);
}

/// Active entries from [entries] that take place on the local day of [day],
/// in display order.
List<ScheduleEntry> entriesForDay(
  Iterable<ScheduleEntry> entries,
  DateTime day,
) =>
    entries.where((e) => e.isActive && e.occursOn(day)).toList()
      ..sort(compareScheduleEntries);
