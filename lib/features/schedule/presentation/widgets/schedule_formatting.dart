import 'package:flutter/material.dart';

const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// English name of an ISO weekday (Monday = 1 ... Sunday = 7).
String weekdayName(int weekday) => _weekdayNames[weekday - 1];

/// Minute of day as a clock time in the user's 12 or 24 hour format.
String formatMinuteOfDay(BuildContext context, int minuteOfDay) =>
    MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(minuteToTimeOfDay(minuteOfDay));

TimeOfDay minuteToTimeOfDay(int minuteOfDay) =>
    TimeOfDay(hour: minuteOfDay ~/ 60, minute: minuteOfDay % 60);

int timeOfDayToMinute(TimeOfDay time) => time.hour * 60 + time.minute;

/// For example `9:00 AM – 10:30 AM`.
String formatTimeRange(BuildContext context, int start, int end) =>
    '${formatMinuteOfDay(context, start)} – ${formatMinuteOfDay(context, end)}';
