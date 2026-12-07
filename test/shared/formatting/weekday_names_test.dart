import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifeos/shared/formatting/weekday_names.dart';

void main() {
  setUpAll(initializeDateFormatting);

  test('Vietnamese names come from the vi locale', () {
    expect(weekdayName(DateTime.monday, 'vi'), 'Thứ Hai');
  });

  test('names follow the ISO weekday convention', () {
    expect(weekdayName(DateTime.monday, 'en'), 'Monday');
    expect(weekdayName(DateTime.wednesday, 'en'), 'Wednesday');
    expect(weekdayName(DateTime.sunday, 'en'), 'Sunday');
  });

  test('short names are the first three letters', () {
    expect(
      [for (var day = 1; day <= 7; day++) weekdayShortName(day, 'en')],
      ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    );
  });

  test('matches DateTime.weekday of a real date', () {
    // Tuesday 10 March 2026.
    expect(weekdayName(DateTime(2026, 3, 10).weekday, 'en'), 'Tuesday');
  });
}
