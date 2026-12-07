import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_input.dart';

ScheduleInput _input(int? reminder) => ScheduleInput(
  title: 'Football',
  kind: ScheduleKind.recurring,
  weekday: 1,
  startMinuteOfDay: 18 * 60,
  endMinuteOfDay: 19 * 60 + 30,
  reminderOffsetMinutes: reminder,
);

void main() {
  test('no reminder and every allowed offset are accepted', () {
    expect(_input(null).normalized().reminderOffsetMinutes, isNull);
    for (final offset in reminderOffsets) {
      expect(_input(offset).normalized().reminderOffsetMinutes, offset);
    }
  });

  test('other offsets are rejected', () {
    for (final offset in [-5, 1, 20, 60]) {
      expect(
        () => _input(offset).normalized(),
        throwsA(isA<ValidationFailure>()),
      );
    }
  });
}
