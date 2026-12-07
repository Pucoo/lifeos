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

  group('addLocalDays', () {
    test('moves by calendar days across a month end', () {
      expect(addLocalDays(DateTime(2026, 1, 31, 15), 1), DateTime(2026, 2, 1));
      expect(addLocalDays(DateTime(2026, 3, 1), -1), DateTime(2026, 2, 28));
    });
  });

  group('localWeekStart', () {
    test('returns the Monday of the week for every weekday', () {
      // Monday 9 March 2026 to Sunday 15 March 2026.
      for (var day = 9; day <= 15; day++) {
        expect(
          localWeekStart(DateTime(2026, 3, day, 18)),
          DateTime(2026, 3, 9),
          reason: 'day $day',
        );
      }
    });

    test('crosses a month and year boundary', () {
      // Thursday 1 January 2026.
      expect(localWeekStart(DateTime(2026, 1, 1)), DateTime(2025, 12, 29));
    });
  });

  group('formatLocalDate and parseLocalDate', () {
    test('format pads month and day', () {
      expect(formatLocalDate(DateTime(2026, 3, 5, 22)), '2026-03-05');
    });

    test('parse reads a valid date at local midnight', () {
      expect(parseLocalDate('2026-03-05'), DateTime(2026, 3, 5));
    });

    test('parse round-trips with format', () {
      final date = DateTime(2028, 2, 29);
      expect(parseLocalDate(formatLocalDate(date)), date);
    });

    test('parse rejects invalid text and impossible dates', () {
      expect(parseLocalDate(''), isNull);
      expect(parseLocalDate('2026-3-5'), isNull);
      expect(parseLocalDate('2026-02-30'), isNull);
      expect(parseLocalDate('2026-13-01'), isNull);
      expect(parseLocalDate('2026-03-05 '), isNull);
    });
  });

  group('LocalDayRange.week', () {
    test('runs from Monday midnight to the next Monday midnight', () {
      final range = LocalDayRange.week(DateTime(2026, 3, 9, 14));
      expect(range.startUtc, DateTime(2026, 3, 9).toUtc());
      expect(range.endUtc, DateTime(2026, 3, 16).toUtc());
    });

    test('includes the start and excludes the end', () {
      final range = LocalDayRange.week(DateTime(2026, 3, 9));
      expect(range.contains(DateTime(2026, 3, 9)), isTrue);
      expect(range.contains(DateTime(2026, 3, 15, 23, 59, 59, 999)), isTrue);
      expect(range.contains(DateTime(2026, 3, 8, 23, 59, 59, 999)), isFalse);
      expect(range.contains(DateTime(2026, 3, 16)), isFalse);
    });

    test('is built from calendar fields for weeks with a clock change', () {
      // Weeks around the US (8 March) and EU (29 March) clock changes.
      for (final monday in [
        DateTime(2026, 3, 2),
        DateTime(2026, 3, 23),
        DateTime(2026, 10, 26),
        DateTime(2026, 10, 26),
        DateTime(2026, 11, 2),
      ]) {
        final range = LocalDayRange.week(monday);
        expect(range.startUtc, monday.toUtc());
        expect(
          range.endUtc,
          DateTime(monday.year, monday.month, monday.day + 7).toUtc(),
        );
        expect(
          {
            167,
            168,
            169,
          }.contains(range.endUtc.difference(range.startUtc).inHours),
          isTrue,
          reason: '$monday',
        );
      }
    });
  });
}
