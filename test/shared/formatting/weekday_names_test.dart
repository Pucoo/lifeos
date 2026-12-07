import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/formatting/weekday_names.dart';

void main() {
  test('names follow the ISO weekday convention', () {
    expect(weekdayName(DateTime.monday), 'Monday');
    expect(weekdayName(DateTime.wednesday), 'Wednesday');
    expect(weekdayName(DateTime.sunday), 'Sunday');
  });

  test('short names are the first three letters', () {
    expect(
      [for (var day = 1; day <= 7; day++) weekdayShortName(day)],
      ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    );
  });

  test('matches DateTime.weekday of a real date', () {
    // Tuesday 10 March 2026.
    expect(weekdayName(DateTime(2026, 3, 10).weekday), 'Tuesday');
  });
}
