import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/time/local_date_range.dart';

void main() {
  test('normalizes both ends to local midnight', () {
    final range = LocalDateRange(
      DateTime(2026, 3, 9, 18),
      DateTime(2026, 3, 11, 6),
    );
    expect(range.first, DateTime(2026, 3, 9));
    expect(range.last, DateTime(2026, 3, 11));
  });

  test('rejects a last date before the first date', () {
    expect(
      () => LocalDateRange(DateTime(2026, 3, 10), DateTime(2026, 3, 9)),
      throwsArgumentError,
    );
  });

  test('week covers Monday to Sunday', () {
    final range = LocalDateRange.week(DateTime(2026, 3, 9));
    expect(range.first, DateTime(2026, 3, 9));
    expect(range.last, DateTime(2026, 3, 15));
  });

  test('contains is inclusive at both ends and ignores the time of day', () {
    final range = LocalDateRange.week(DateTime(2026, 3, 9));
    expect(range.contains(DateTime(2026, 3, 9)), isTrue);
    expect(range.contains(DateTime(2026, 3, 15, 23, 59)), isTrue);
    expect(range.contains(DateTime(2026, 3, 8, 23, 59)), isFalse);
    expect(range.contains(DateTime(2026, 3, 16)), isFalse);
  });

  test('equal ranges are equal', () {
    expect(
      LocalDateRange.week(DateTime(2026, 3, 9)),
      LocalDateRange(DateTime(2026, 3, 9, 5), DateTime(2026, 3, 15, 5)),
    );
    expect(
      LocalDateRange.week(DateTime(2026, 3, 9)).hashCode,
      LocalDateRange.week(DateTime(2026, 3, 9)).hashCode,
    );
  });
}
