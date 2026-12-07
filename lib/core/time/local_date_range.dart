import 'local_day.dart';

/// An inclusive range of local calendar dates, from [first] to [last].
///
/// Both ends are local midnights. Use it to query by local date (habit
/// logs, weekly review).
class LocalDateRange {
  /// Normalizes both ends to local midnight. [last] must not be before
  /// [first].
  LocalDateRange(DateTime first, DateTime last)
    : first = localDateOnly(first),
      last = localDateOnly(last) {
    if (this.last.isBefore(this.first)) {
      throw ArgumentError('The last date is before the first date.');
    }
  }

  /// The seven local days of the week that starts on [weekStart] (Monday).
  factory LocalDateRange.week(DateTime weekStart) =>
      LocalDateRange(weekStart, addLocalDays(weekStart, 6));

  final DateTime first;
  final DateTime last;

  /// Whether the local day of [day] is inside the range.
  bool contains(DateTime day) {
    final date = localDateOnly(day);
    return !date.isBefore(first) && !date.isAfter(last);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDateRange && other.first == first && other.last == last;

  @override
  int get hashCode => Object.hash(first, last);

  @override
  String toString() => 'LocalDateRange($first, $last)';
}
