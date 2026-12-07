import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/capture/domain/entities/capture.dart';
import 'package:lifeos/features/capture/domain/entities/capture_rules.dart';
import 'package:lifeos/features/capture/domain/usecases/capture_use_cases.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';
import 'package:lifeos/features/tasks/domain/usecases/create_task.dart';

import '../../tasks/domain/fake_task_repository.dart';
import 'fake_capture_repository.dart';

final _now = DateTime.utc(2026, 3, 10, 8);

void main() {
  group('normalizeCaptureContent', () {
    test('trims the text', () {
      expect(normalizeCaptureContent('  Call the bank \n'), 'Call the bank');
    });

    test('rejects empty and whitespace-only text', () {
      for (final text in ['', '   ', '\n\t']) {
        expect(
          () => normalizeCaptureContent(text),
          throwsA(isA<ValidationFailure>()),
        );
      }
    });

    test('accepts 1000 characters and rejects 1001', () {
      expect(normalizeCaptureContent('a' * 1000), hasLength(1000));
      expect(
        () => normalizeCaptureContent('a' * 1001),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('captureToTaskInput', () {
    test('a short capture becomes the title only', () {
      final input = captureToTaskInput('Buy rice');
      expect(input.title, 'Buy rice');
      expect(input.description, isNull);
    });

    test('a multi-line capture keeps the full text as description', () {
      final input = captureToTaskInput('Video idea\nShow the morning routine');
      expect(input.title, 'Video idea');
      expect(input.description, 'Video idea\nShow the morning routine');
    });

    test('a long first line is cut to the title limit', () {
      final input = captureToTaskInput('x' * 300);
      expect(input.title, hasLength(200));
      expect(input.description, 'x' * 300);
    });
  });

  group('use cases', () {
    late FakeCaptureRepository captures;
    late FakeTaskRepository tasks;

    setUp(() {
      captures = FakeCaptureRepository();
      tasks = FakeTaskRepository();
    });

    test('CreateCapture saves trimmed text to the Inbox', () async {
      final capture = await CreateCapture(captures, () => _now, () => 'c1')(
        '  Ask Minh about the API ',
      );
      expect(capture.content, 'Ask Minh about the API');
      expect(capture.status, CaptureStatus.inbox);
      expect(captures.captures['c1'], capture);
    });

    test('SetCaptureStatus keeps a capture as a note and back', () async {
      captures.seed(
        Capture(
          id: 'c1',
          content: 'Idea',
          status: CaptureStatus.inbox,
          createdAt: _now,
          updatedAt: _now,
        ),
      );
      final set = SetCaptureStatus(captures, () => _now);
      await set('c1', CaptureStatus.note);
      expect(captures.captures['c1']!.status, CaptureStatus.note);
      await set('c1', CaptureStatus.inbox);
      expect(captures.captures['c1']!.status, CaptureStatus.inbox);
    });

    test(
      'ConvertCaptureToTask creates a task and removes the capture',
      () async {
        captures.seed(
          Capture(
            id: 'c1',
            content: 'Renew passport',
            status: CaptureStatus.inbox,
            createdAt: _now,
            updatedAt: _now,
          ),
        );
        final task = await ConvertCaptureToTask(
          captures,
          CreateTask(tasks, () => _now, () => 't1'),
        )('c1');
        expect(task.title, 'Renew passport');
        expect(task.status, TaskStatus.todo);
        expect(tasks.tasks['t1'], task);
        expect(captures.captures, isEmpty);
      },
    );

    test(
      'if removing the capture fails, the task and capture both stay',
      () async {
        captures
          ..seed(
            Capture(
              id: 'c1',
              content: 'Renew passport',
              status: CaptureStatus.inbox,
              createdAt: _now,
              updatedAt: _now,
            ),
          )
          ..deleteFailure = const DatabaseFailure('Could not delete.');
        await expectLater(
          ConvertCaptureToTask(
            captures,
            CreateTask(tasks, () => _now, () => 't1'),
          )('c1'),
          throwsA(isA<DatabaseFailure>()),
        );
        expect(tasks.tasks, contains('t1'));
        expect(captures.captures, contains('c1'));
      },
    );

    test('converting a missing capture creates nothing', () async {
      await expectLater(
        ConvertCaptureToTask(
          captures,
          CreateTask(tasks, () => _now, () => 't1'),
        )('missing'),
        throwsA(isA<NotFoundFailure>()),
      );
      expect(tasks.tasks, isEmpty);
    });
  });
}
