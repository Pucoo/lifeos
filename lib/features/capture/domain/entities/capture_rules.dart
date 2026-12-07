import '../../../../core/failures/failure.dart';
import '../../../tasks/domain/entities/task_input.dart';

/// Maximum capture length after trimming. Matches the Drift column check.
const captureMaxLength = 1000;

/// Trims the text. Rejects empty text and text over [captureMaxLength]
/// characters (1.0 spec, requirement 5.4).
String normalizeCaptureContent(String raw) {
  final content = raw.trim();
  if (content.isEmpty) {
    throw const ValidationFailure(
      'Write something to capture.',
      code: 'capture.contentRequired',
    );
  }
  if (content.length > captureMaxLength) {
    throw const ValidationFailure(
      'A capture can be at most $captureMaxLength characters.',
      code: 'capture.contentTooLong',
      args: {'max': captureMaxLength},
    );
  }
  return content;
}

/// The task a capture becomes: its first line (at most
/// [taskTitleMaxLength] characters) is the title. When the capture holds
/// more than that, the full text becomes the description, so nothing is
/// lost and nothing has to be typed again.
TaskInput captureToTaskInput(String content) {
  final text = content.trim();
  final firstLine = text.split('\n').first.trim();
  final title = firstLine.length > taskTitleMaxLength
      ? firstLine.substring(0, taskTitleMaxLength).trimRight()
      : firstLine;
  return TaskInput(title: title, description: title == text ? null : text);
}
