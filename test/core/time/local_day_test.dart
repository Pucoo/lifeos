import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/time/local_day.dart';

void main() {
  test('localDateOnly drops the time of day', () {
    expect(localDateOnly(DateTime(2026, 5, 6, 23, 59)), DateTime(2026, 5, 6));
  });

  test('localDateOnly uses the local day of a UTC instant', () {
    final instant = DateTime.utc(2026, 5, 6, 12);
    final local = instant.toLocal();
    expect(
      localDateOnly(instant),
      DateTime(local.year, local.month, local.day),
    );
  });

  test(
    'a range starts at local midnight and ends at the next local midnight',
    () {
      final range = LocalDayRange.of(DateTime(2026, 7, 15, 14, 30));
      expect(range.startUtc, DateTime(2026, 7, 15).toUtc());
      expect(range.endUtc, DateTime(2026, 7, 16).toUtc());
    },
  );

  test('a range is half-open', () {
    final range = LocalDayRange.of(DateTime(2026, 7, 15));
    expect(range.contains(DateTime(2026, 7, 15)), isTrue);
    expect(range.contains(DateTime(2026, 7, 15, 23, 59, 59, 999)), isTrue);
    expect(range.contains(DateTime(2026, 7, 16)), isFalse);
    expect(range.contains(DateTime(2026, 7, 14, 23, 59, 59, 999)), isFalse);
  });

  // Daylight-saving safety: days are built from calendar fields, so every
  // day of the year starts exactly where the previous one ended, and each
  // day is 23, 24 or 25 hours long. On a machine without DST every day is
  // 24 hours; on one with DST the transition days are 23 and 25 hours.
  test('consecutive days are contiguous across a whole year, including DST '
      'transitions', () {
    var day = DateTime(2026, 1, 1);
    final allowedHours = {23, 24, 25};
    for (var i = 0; i < 366; i++) {
      final range = LocalDayRange.of(day);
      final next = LocalDayRange.of(DateTime(day.year, day.month, day.day + 1));
      expect(range.endUtc, next.startUtc, reason: '$day');
      expect(
        allowedHours.contains(range.endUtc.difference(range.startUtc).inHours),
        isTrue,
        reason: '$day',
      );
      day = DateTime(day.year, day.month, day.day + 1);
    }
  });
}
