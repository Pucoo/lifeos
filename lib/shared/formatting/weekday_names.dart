import 'package:intl/intl.dart';

// 2024-01-01 was a Monday, so day `weekday` of January 2024 has that ISO
// weekday.
DateTime _dateWithWeekday(int weekday) => DateTime(2024, 1, weekday);

/// Name of an ISO weekday (Monday = 1 ... Sunday = 7) in [locale], for
/// example `Monday` or `Thứ Hai`. [locale] is an intl locale name such as
/// `context.localeName`.
String weekdayName(int weekday, String locale) =>
    DateFormat.EEEE(locale).format(_dateWithWeekday(weekday));

/// Short name of an ISO weekday in [locale], for example `Mon` or `Th 2`.
String weekdayShortName(int weekday, String locale) =>
    DateFormat.E(locale).format(_dateWithWeekday(weekday));
