import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/tasks/domain/entities/task_input.dart';
import 'package:lifeos/features/tasks/domain/entities/task_priority.dart';

final _throwsValidation = throwsA(isA<ValidationFailure>());

void main() {
  group('Title (requirement 2.10)', () {
    test('is trimmed, keeping internal whitespace and case', () {
      expect(normalizeTaskTitle('  Write  Report \n'), 'Write  Report');
    });

    test('rejects empty and whitespace-only titles', () {
      expect(() => normalizeTaskTitle(''), _throwsValidation);
      expect(() => normalizeTaskTitle('   \t\n'), _throwsValidation);
    });

    test('accepts 200 characters after trimming and rejects 201', () {
      expect(normalizeTaskTitle('  ${'a' * 200}  '), 'a' * 200);
      expect(() => normalizeTaskTitle('a' * 201), _throwsValidation);
    });
  });

  group('Description', () {
    test('is trimmed and empty becomes null', () {
      expect(normalizeTaskDescription('  notes  '), 'notes');
      expect(normalizeTaskDescription('   '), isNull);
      expect(normalizeTaskDescription(null), isNull);
    });
  });

  group('Area (requirement 2.11)', () {
    test('is trimmed and lowercased, keeping internal spaces', () {
      expect(normalizeTaskArea('  Deep  Work '), 'deep  work');
      expect(normalizeTaskArea('LEARNING'), 'learning');
    });

    test('empty becomes null', () {
      expect(normalizeTaskArea(''), isNull);
      expect(normalizeTaskArea('   '), isNull);
      expect(normalizeTaskArea(null), isNull);
    });

    test('accepts 50 characters after normalization and rejects 51', () {
      expect(normalizeTaskArea(' ${'A' * 50} '), 'a' * 50);
      expect(() => normalizeTaskArea('a' * 51), _throwsValidation);
    });

    test('suggests the six default areas', () {
      expect(suggestedTaskAreas, [
        'work',
        'learning',
        'coding',
        'content',
        'health',
        'personal',
      ]);
    });
  });

  test('normalized() applies every rule and keeps only the due date', () {
    final input = TaskInput(
      title: ' Plan ',
      description: ' ',
      priority: TaskPriority.high,
      area: ' Work ',
      dueDate: DateTime(2026, 4, 2, 18, 45),
    ).normalized();

    expect(input.title, 'Plan');
    expect(input.description, isNull);
    expect(input.priority, TaskPriority.high);
    expect(input.area, 'work');
    expect(input.dueDate, DateTime(2026, 4, 2));
  });
}
