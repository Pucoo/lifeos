const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// English name of an ISO weekday (Monday = 1 ... Sunday = 7), for example
/// `Monday`.
String weekdayName(int weekday) => _weekdayNames[weekday - 1];

/// Three-letter name of an ISO weekday, for example `Mon`.
String weekdayShortName(int weekday) => weekdayName(weekday).substring(0, 3);
