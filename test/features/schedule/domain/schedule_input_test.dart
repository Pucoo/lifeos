import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_input.dart';

final _throwsValidation = throwsA(isA<ValidationFailure>());

ScheduleInput _recurring({
  String title = 'Standup',
  String? description,
  int? weekday = 1,
  DateTime? date,
  int start = 9 * 60,
  int end = 10 * 60,
}) => ScheduleInput(
  title: title,
  description: description,
  kind: ScheduleKind.recurring,
  weekday: weekday,
  date: date,
  startMinuteOfDay: start,
  endMinuteOfDay: end,
);

ScheduleInput _oneTime({
  String title = 'Dentist',
  int? weekday,
  DateTime? date,
  int start = 9 * 60,
  int end = 10 * 60,
}) => ScheduleInput(
  title: title,
  kind: ScheduleKind.oneTime,
  weekday: weekday,
  date: date,
  startMinuteOfDay: start,
  endMinuteOfDay: end,
);

void main() {
  group('title', () {
    test('is trimmed and keeps case and inner spaces', () {
      expect(
        _recurring(title: '  Team  Standup ').normalized().title,
        'Team  Standup',
      );
    });

    test('rejects empty and whitespace-only titles', () {
      expect(() => _recurring(title: '').normalized(), _throwsValidation);
      expect(() => _recurring(title: '   ').normalized(), _throwsValidation);
    });

    test('accepts 200 characters and rejects 201', () {
      expect(
        _recurring(title: 'a' * 200).normalized().title.length,
        scheduleTitleMaxLength,
      );
      expect(
        () => _recurring(title: 'a' * 201).normalized(),
        _throwsValidation,
      );
    });

    test('length is checked after trimming', () {
      expect(
        _recurring(title: ' ${'a' * 200} ').normalized().title.length,
        200,
      );
    });
  });

  group('description', () {
    test('is trimmed', () {
      expect(
        _recurring(description: '  Room 4 ').normalized().description,
        'Room 4',
      );
    });

    test('empty or whitespace becomes null', () {
      expect(_recurring(description: '').normalized().description, isNull);
      expect(_recurring(description: '  ').normalized().description, isNull);
      expect(_recurring().normalized().description, isNull);
    });
  });

  group('times', () {
    test('end must be later than start', () {
      expect(
        () => _recurring(start: 600, end: 600).normalized(),
        _throwsValidation,
      );
      expect(
        () => _recurring(start: 600, end: 599).normalized(),
        _throwsValidation,
      );
      expect(_recurring(start: 600, end: 601).normalized().endMinuteOfDay, 601);
    });

    test('accepts the whole day from 00:00 to 23:59', () {
      final input = _recurring(start: 0, end: minutesPerDay - 1).normalized();
      expect(input.startMinuteOfDay, 0);
      expect(input.endMinuteOfDay, 1439);
    });

    test('rejects minutes outside 0-1439', () {
      expect(
        () => _recurring(start: -1, end: 60).normalized(),
        _throwsValidation,
      );
      expect(
        () => _recurring(start: 60, end: 1440).normalized(),
        _throwsValidation,
      );
      expect(
        () => _recurring(start: 1440, end: 1441).normalized(),
        _throwsValidation,
      );
    });

    test('the error message explains the problem', () {
      expect(
        () => _recurring(start: 600, end: 500).normalized(),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            'End time must be later than start time.',
          ),
        ),
      );
    });
  });

  group('recurring entries', () {
    test('accept weekdays 1 to 7', () {
      for (var day = 1; day <= 7; day++) {
        expect(_recurring(weekday: day).normalized().weekday, day);
      }
    });

    test('reject a missing or out-of-range weekday', () {
      expect(() => _recurring(weekday: null).normalized(), _throwsValidation);
      expect(() => _recurring(weekday: 0).normalized(), _throwsValidation);
      expect(() => _recurring(weekday: 8).normalized(), _throwsValidation);
    });

    test('reject a date', () {
      expect(
        () => _recurring(date: DateTime(2026, 3, 10)).normalized(),
        _throwsValidation,
      );
    });
  });

  group('one-time entries', () {
    test('keep only the local calendar date', () {
      final input = _oneTime(date: DateTime(2026, 3, 10, 17, 45)).normalized();
      expect(input.date, DateTime(2026, 3, 10));
      expect(input.weekday, isNull);
    });

    test('reject a missing date', () {
      expect(() => _oneTime(date: null).normalized(), _throwsValidation);
    });

    test('reject a weekday', () {
      expect(
        () => _oneTime(weekday: 2, date: DateTime(2026, 3, 10)).normalized(),
        _throwsValidation,
      );
    });
  });

  test('equal inputs are equal', () {
    expect(_recurring(), _recurring());
    expect(_recurring().hashCode, _recurring().hashCode);
    expect(_recurring(), isNot(_recurring(title: 'Other')));
  });
}
