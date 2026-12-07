import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/habits/domain/entities/habit_input.dart';

final _throwsValidation = throwsA(isA<ValidationFailure>());

HabitInput _input({
  String name = 'Read',
  String? description,
  Set<int> weekdays = const {1, 3, 5},
}) => HabitInput(name: name, description: description, weekdays: weekdays);

void main() {
  group('name', () {
    test('is trimmed and keeps case and inner spaces', () {
      expect(_input(name: '  Read  a book ').normalized().name, 'Read  a book');
    });

    test('rejects empty and whitespace-only names', () {
      expect(() => _input(name: '').normalized(), _throwsValidation);
      expect(() => _input(name: '   ').normalized(), _throwsValidation);
    });

    test('accepts 200 characters and rejects 201', () {
      expect(_input(name: 'a' * 200).normalized().name.length, 200);
      expect(() => _input(name: 'a' * 201).normalized(), _throwsValidation);
    });

    test('length is checked after trimming', () {
      expect(_input(name: ' ${'a' * 200} ').normalized().name.length, 200);
    });
  });

  group('description', () {
    test('is trimmed', () {
      expect(
        _input(description: ' Evening ').normalized().description,
        'Evening',
      );
    });

    test('empty or whitespace becomes null', () {
      expect(_input(description: '').normalized().description, isNull);
      expect(_input(description: '  ').normalized().description, isNull);
      expect(_input().normalized().description, isNull);
    });
  });

  group('weekdays', () {
    test('accept every weekday from 1 to 7', () {
      expect(_input(weekdays: {1, 2, 3, 4, 5, 6, 7}).normalized().weekdays, {
        1,
        2,
        3,
        4,
        5,
        6,
        7,
      });
    });

    test('reject an empty set', () {
      expect(() => _input(weekdays: {}).normalized(), _throwsValidation);
    });

    test('reject values outside 1-7', () {
      expect(() => _input(weekdays: {0}).normalized(), _throwsValidation);
      expect(() => _input(weekdays: {1, 8}).normalized(), _throwsValidation);
    });

    test('the normalized set cannot be changed', () {
      final weekdays = _input().normalized().weekdays;
      expect(() => weekdays.add(2), throwsUnsupportedError);
    });
  });
}
