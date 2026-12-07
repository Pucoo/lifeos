import '../../../../core/time/local_day.dart';
import '../../../schedule/domain/entities/schedule_entry.dart';
import '../../../settings/domain/entities/app_settings.dart';
import 'planned_reminder.dart';
import 'reminder_texts.dart';

/// Title shown instead of the event title when the user hides it (English).
const hiddenReminderTitle = 'LifeOS reminder';

/// How many upcoming Rolling Review reminders are scheduled at a time. The
/// plan is rebuilt on every app start, so this only has to cover the time
/// until the app is opened again.
const rollingReviewRemindersAhead = 4;

/// A stable 31-bit notification id for [key] (FNV-1a).
int reminderId(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}

/// The id of the snoozed copy of the notification [id].
int snoozeIdFor(int id) => reminderId('snooze|$id');

String _clock(int minuteOfDay) {
  final h = (minuteOfDay ~/ 60).toString().padLeft(2, '0');
  final m = (minuteOfDay % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

/// Plans every local notification (requirements 8.1 to 8.5 and 8.8).
///
/// - Active entries with a reminder offset get one reminder per occurrence:
///   weekly for recurring entries, once for future one-time entries. An
///   offset before midnight moves the reminder to the day before.
/// - Review reminders follow [settings]: Daily Wrap-up every day, Weekly
///   Review on Sundays, Rolling Review every `rollingReviewDays` days.
/// - Reminders inside the quiet hours are left out.
List<PlannedReminder> planReminders({
  required List<ScheduleEntry> entries,
  required AppSettings settings,
  required DateTime now,
  ReminderTexts texts = ReminderTexts.english,
}) {
  final plan = <PlannedReminder>[];
  final today = localDateOnly(now);
  final nowMinute = now.hour * 60 + now.minute;
  String titleOf(String title) =>
      settings.hideNotificationText ? texts.hiddenTitle : title;

  for (final entry in entries) {
    final offset = entry.reminderOffsetMinutes;
    if (!entry.isActive || offset == null) continue;
    var minute = entry.startMinuteOfDay - offset;
    var dayShift = 0;
    if (minute < 0) {
      minute += minutesInDay;
      dayShift = -1;
    }
    if (settings.isQuietAt(minute)) continue;
    final body = offset == 0
        ? texts.startsNow(_clock(entry.startMinuteOfDay))
        : texts.startsIn(offset, _clock(entry.startMinuteOfDay));

    switch (entry.kind) {
      case ScheduleKind.recurring:
        final weekday = entry.weekday!;
        plan.add(
          PlannedReminder(
            id: reminderId('entry|${entry.id}'),
            title: titleOf(entry.title),
            body: body,
            repeat: ReminderRepeat.weekly,
            minuteOfDay: minute,
            weekday: (weekday + dayShift - 1) % 7 + 1,
          ),
        );
      case ScheduleKind.oneTime:
        final date = addLocalDays(entry.date!, dayShift);
        final isFuture =
            date.isAfter(today) || (date == today && minute > nowMinute);
        if (!isFuture) continue;
        plan.add(
          PlannedReminder(
            id: reminderId('entry|${entry.id}'),
            title: titleOf(entry.title),
            body: body,
            repeat: ReminderRepeat.once,
            minuteOfDay: minute,
            date: date,
          ),
        );
    }
  }

  final wrapUp = settings.wrapUpReminderMinute;
  if (wrapUp != null && !settings.isQuietAt(wrapUp)) {
    plan.add(
      PlannedReminder(
        id: reminderId('review|wrap-up'),
        title: texts.wrapUpTitle,
        body: texts.wrapUpBody,
        repeat: ReminderRepeat.daily,
        minuteOfDay: wrapUp,
      ),
    );
  }

  final weekly = settings.weeklyReviewReminderMinute;
  if (weekly != null && !settings.isQuietAt(weekly)) {
    plan.add(
      PlannedReminder(
        id: reminderId('review|weekly'),
        title: texts.weeklyTitle,
        body: texts.weeklyBody,
        repeat: ReminderRepeat.weekly,
        minuteOfDay: weekly,
        weekday: DateTime.sunday,
      ),
    );
  }

  final rolling = settings.rollingReviewReminderMinute;
  if (rolling != null && !settings.isQuietAt(rolling)) {
    plan.addAll(
      _rollingDates(today, nowMinute, rolling, settings.rollingReviewDays).map(
        (date) => PlannedReminder(
          id: reminderId('review|rolling|${formatLocalDate(date)}'),
          title: texts.rollingTitle,
          body: texts.rollingBody(settings.rollingReviewDays),
          repeat: ReminderRepeat.once,
          minuteOfDay: rolling,
          date: date,
        ),
      ),
    );
  }
  return plan;
}

/// The next [rollingReviewRemindersAhead] local dates from [today] whose
/// day number is a multiple of [every], skipping today when [minute] has
/// passed. Counting from a fixed origin keeps the cadence stable between
/// app starts.
Iterable<DateTime> _rollingDates(
  DateTime today,
  int nowMinute,
  int minute,
  int every,
) sync* {
  var found = 0;
  for (
    var d = today;
    found < rollingReviewRemindersAhead;
    d = addLocalDays(d, 1)
  ) {
    final dayNumber = DateTime.utc(
      d.year,
      d.month,
      d.day,
    ).difference(DateTime.utc(2000)).inDays;
    if (dayNumber % every != 0) continue;
    if (d == today && minute <= nowMinute) continue;
    found++;
    yield d;
  }
}
