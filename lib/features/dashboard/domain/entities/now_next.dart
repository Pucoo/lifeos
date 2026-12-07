import '../../../schedule/domain/entities/schedule_entry.dart';

/// Whether the entry is happening now or is the next one today.
enum NowNextKind { now, next }

/// The schedule entry to show in Today's "Now / Next" block (1.0 spec,
/// requirement 4.2).
class NowNext {
  const NowNext(this.entry, this.kind);

  final ScheduleEntry entry;
  final NowNextKind kind;

  @override
  bool operator ==(Object other) =>
      other is NowNext && other.entry.id == entry.id && other.kind == kind;

  @override
  int get hashCode => Object.hash(entry.id, kind);
}

/// The entry of [todayEntries] running at [now] (`start <= now < end`), or
/// else the next one to start today, or null when nothing is left.
///
/// When several entries run at once, the one that started last wins: it is
/// the most specific (for example "Football" inside a long "Free time").
NowNext? findNowOrNext(List<ScheduleEntry> todayEntries, DateTime now) {
  final minute = now.hour * 60 + now.minute;
  ScheduleEntry? current;
  ScheduleEntry? next;
  for (final entry in todayEntries) {
    final start = entry.startMinuteOfDay;
    if (start <= minute && minute < entry.endMinuteOfDay) {
      if (current == null || start > current.startMinuteOfDay) {
        current = entry;
      }
    } else if (start > minute) {
      if (next == null || start < next.startMinuteOfDay) next = entry;
    }
  }
  if (current != null) return NowNext(current, NowNextKind.now);
  if (next != null) return NowNext(next, NowNextKind.next);
  return null;
}
