/// Local calendar day helpers (design.md section 5.1).
///
/// Days are always built from calendar fields in local time, never by adding
/// 24 hours, so daylight-saving days (23 or 25 hours) are handled correctly.
library;

/// The local calendar date of [value] at local midnight.
///
/// A UTC [value] is first converted to local time, so the result is the
/// user's calendar day for that instant.
DateTime localDateOnly(DateTime value) {
  final local = value.isUtc ? value.toLocal() : value;
  return DateTime(local.year, local.month, local.day);
}

/// A half-open UTC range `[startUtc, endUtc)` covering one local day.
class LocalDayRange {
  const LocalDayRange._(this.startUtc, this.endUtc);

  /// The local day that contains [day].
  factory LocalDayRange.of(DateTime day) {
    final date = localDateOnly(day);
    final nextDate = DateTime(date.year, date.month, date.day + 1);
    return LocalDayRange._(date.toUtc(), nextDate.toUtc());
  }

  /// The seven local days from [weekStart] (a local Monday) up to, but not
  /// including, the next Monday. Built from calendar fields, so a week with
  /// a daylight-saving change is 167 or 169 hours long.
  factory LocalDayRange.week(DateTime weekStart) {
    final date = localDateOnly(weekStart);
    final nextWeek = DateTime(date.year, date.month, date.day + 7);
    return LocalDayRange._(date.toUtc(), nextWeek.toUtc());
  }

  /// The [count] local days from [first], built from calendar fields.
  factory LocalDayRange.days(DateTime first, int count) {
    if (count < 1) throw ArgumentError.value(count, 'count', 'must be >= 1');
    final date = localDateOnly(first);
    final end = DateTime(date.year, date.month, date.day + count);
    return LocalDayRange._(date.toUtc(), end.toUtc());
  }

  /// UTC instant of local midnight at the start of the day (inclusive).
  final DateTime startUtc;

  /// UTC instant of local midnight at the start of the next day (exclusive).
  final DateTime endUtc;

  bool contains(DateTime instant) {
    final utc = instant.toUtc();
    return !utc.isBefore(startUtc) && utc.isBefore(endUtc);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDayRange &&
      other.startUtc == startUtc &&
      other.endUtc == endUtc;

  @override
  int get hashCode => Object.hash(startUtc, endUtc);

  @override
  String toString() => 'LocalDayRange($startUtc, $endUtc)';
}

/// The local calendar date [days] after [date] (or before, if negative),
/// built from calendar fields so daylight-saving days stay correct.
DateTime addLocalDays(DateTime date, int days) {
  final local = localDateOnly(date);
  return DateTime(local.year, local.month, local.day + days);
}

/// The Monday (ISO weekday 1) of the local week that contains [value], at
/// local midnight.
DateTime localWeekStart(DateTime value) {
  final date = localDateOnly(value);
  return addLocalDays(date, 1 - date.weekday);
}

/// Formats the local calendar date of [value] as `yyyy-MM-dd`, the storage
/// format for local dates (design.md section 5).
String formatLocalDate(DateTime value) {
  final date = localDateOnly(value);
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

final _localDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Parses a `yyyy-MM-dd` local date to local midnight. Returns null when
/// [text] is not a valid calendar date (for example `2026-02-30`).
DateTime? parseLocalDate(String text) {
  final match = _localDatePattern.firstMatch(text);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return date;
}
