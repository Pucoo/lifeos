import '../../../../core/failures/failure.dart';
import '../../../../core/time/local_day.dart';
import 'schedule_entry.dart';

/// Maximum title length after trimming. Matches the Drift column check.
const scheduleTitleMaxLength = 200;

/// Minutes in a day. Valid minutes of day are `0 .. minutesPerDay - 1`.
const minutesPerDay = 24 * 60;

/// The user-editable content of a schedule entry, as entered in the form.
///
/// Use [normalized] before saving. It applies the rules in design.md
/// section 11.2 and throws [ValidationFailure] for invalid input.
class ScheduleInput {
  const ScheduleInput({
    required this.title,
    this.description,
    required this.kind,
    this.weekday,
    this.date,
    required this.startMinuteOfDay,
    required this.endMinuteOfDay,
    this.reminderOffsetMinutes,
  });

  final String title;
  final String? description;
  final ScheduleKind kind;

  /// ISO weekday 1-7. Required for recurring entries, absent otherwise.
  final int? weekday;

  /// Any time on the event day. Required for one-time entries, absent
  /// otherwise. Only the local calendar date is kept.
  final DateTime? date;
  final int startMinuteOfDay;
  final int endMinuteOfDay;

  /// One of [reminderOffsets], or null for no reminder.
  final int? reminderOffsetMinutes;

  /// Returns the normalized input, or throws [ValidationFailure].
  ScheduleInput normalized() {
    final title = normalizeScheduleTitle(this.title);
    final description = normalizeScheduleDescription(this.description);
    validateScheduleTimes(startMinuteOfDay, endMinuteOfDay);
    final reminder = reminderOffsetMinutes;
    if (reminder != null && !reminderOffsets.contains(reminder)) {
      throw const ValidationFailure(
        'Remind at the start or 5, 10 or 15 minutes before.',
        code: 'schedule.reminderOffsetInvalid',
      );
    }

    final weekday = this.weekday;
    final date = this.date;
    switch (kind) {
      case ScheduleKind.recurring:
        if (weekday == null || weekday < 1 || weekday > 7) {
          throw const ValidationFailure(
            'Choose a day of the week.',
            code: 'schedule.weekdayRequired',
          );
        }
        if (date != null) {
          throw const ValidationFailure(
            'A weekly event cannot also have a date.',
            code: 'schedule.weeklyWithDate',
          );
        }
      case ScheduleKind.oneTime:
        if (date == null) {
          throw const ValidationFailure(
            'Choose a date.',
            code: 'schedule.dateRequired',
          );
        }
        if (weekday != null) {
          throw const ValidationFailure(
            'A one-time event cannot also have a weekday.',
            code: 'schedule.oneTimeWithWeekday',
          );
        }
    }

    return ScheduleInput(
      title: title,
      description: description,
      kind: kind,
      weekday: weekday,
      date: date == null ? null : localDateOnly(date),
      startMinuteOfDay: startMinuteOfDay,
      endMinuteOfDay: endMinuteOfDay,
      reminderOffsetMinutes: reminder,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ScheduleInput &&
      other.reminderOffsetMinutes == reminderOffsetMinutes &&
      other.title == title &&
      other.description == description &&
      other.kind == kind &&
      other.weekday == weekday &&
      other.date == date &&
      other.startMinuteOfDay == startMinuteOfDay &&
      other.endMinuteOfDay == endMinuteOfDay;

  @override
  int get hashCode => Object.hash(
    title,
    description,
    kind,
    weekday,
    date,
    startMinuteOfDay,
    endMinuteOfDay,
    reminderOffsetMinutes,
  );
}

/// Trims the title. Rejects empty titles and titles over
/// [scheduleTitleMaxLength] characters. Internal whitespace and case are
/// kept.
String normalizeScheduleTitle(String raw) {
  final title = raw.trim();
  if (title.isEmpty) {
    throw const ValidationFailure(
      'Title is required.',
      code: 'schedule.titleRequired',
    );
  }
  if (title.length > scheduleTitleMaxLength) {
    throw const ValidationFailure(
      'Title must be at most $scheduleTitleMaxLength characters.',
      code: 'schedule.titleTooLong',
      args: {'max': scheduleTitleMaxLength},
    );
  }
  return title;
}

/// Trims the description. Empty becomes null.
String? normalizeScheduleDescription(String? raw) {
  final description = raw?.trim();
  return (description == null || description.isEmpty) ? null : description;
}

/// Checks that both times are valid minutes of day and that [end] is later
/// than [start] (requirement 3.5). Events cannot cross midnight.
void validateScheduleTimes(int start, int end) {
  if (start < 0 || start >= minutesPerDay) {
    throw const ValidationFailure(
      'Start time must be a time of day.',
      code: 'schedule.startTimeInvalid',
    );
  }
  if (end < 0 || end >= minutesPerDay) {
    throw const ValidationFailure(
      'End time must be a time of day.',
      code: 'schedule.endTimeInvalid',
    );
  }
  if (end <= start) {
    throw const ValidationFailure(
      'End time must be later than start time.',
      code: 'schedule.endBeforeStart',
    );
  }
}
