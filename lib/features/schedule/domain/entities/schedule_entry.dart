import '../../../../core/time/local_day.dart';

/// Whether an entry repeats every week or happens once.
enum ScheduleKind { recurring, oneTime }

/// Allowed reminder offsets in minutes before the start.
const reminderOffsets = [0, 5, 10, 15];

/// A schedule event (design.md section 11.1). Immutable, with no Flutter or
/// Drift imports.
///
/// A recurring entry has a [weekday] (ISO, Monday = 1 ... Sunday = 7) and no
/// [date]. A one-time entry has a local [date] and no [weekday]. Times are
/// minutes of day in local time (0-1439).
class ScheduleEntry {
  const ScheduleEntry({
    required this.id,
    required this.title,
    this.description,
    required this.kind,
    this.weekday,
    this.date,
    required this.startMinuteOfDay,
    required this.endMinuteOfDay,
    this.reminderOffsetMinutes,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? description;
  final ScheduleKind kind;
  final int? weekday;

  /// Local calendar date at local midnight, for one-time entries.
  final DateTime? date;
  final int startMinuteOfDay;
  final int endMinuteOfDay;

  /// Minutes before the start to remind (one of [reminderOffsets]), or null
  /// for no reminder (1.0 spec, requirement 8.1).
  final int? reminderOffsetMinutes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isRecurring => kind == ScheduleKind.recurring;

  /// Whether this entry takes place on the local calendar day of [day].
  /// Ignores [isActive].
  bool occursOn(DateTime day) {
    final local = localDateOnly(day);
    return switch (kind) {
      ScheduleKind.recurring => weekday == local.weekday,
      ScheduleKind.oneTime => date != null && localDateOnly(date!) == local,
    };
  }
}
