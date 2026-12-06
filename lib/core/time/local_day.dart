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
