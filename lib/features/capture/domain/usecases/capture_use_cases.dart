import '../../../../core/time/clock.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/usecases/create_task.dart';
import '../entities/capture.dart';
import '../entities/capture_rules.dart';
import '../repositories/capture_repository.dart';

/// Generates a new unique capture id (UUID v4 in the app).
typedef CaptureIdGenerator = String Function();

/// Saves a capture to the Inbox with only its text (requirement 5.1).
class CreateCapture {
  const CreateCapture(this._repository, this._clock, this._newId);

  final CaptureRepository _repository;
  final Clock _clock;
  final CaptureIdGenerator _newId;

  /// Throws `ValidationFailure` for empty or too long text.
  Future<Capture> call(String content) async {
    final now = _clock().toUtc();
    final capture = Capture(
      id: _newId(),
      content: normalizeCaptureContent(content),
      status: CaptureStatus.inbox,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.createCapture(capture);
    return capture;
  }
}

/// Moves a capture between the Inbox and the notes (requirement 5.3).
class SetCaptureStatus {
  const SetCaptureStatus(this._repository, this._clock);

  final CaptureRepository _repository;
  final Clock _clock;

  Future<void> call(String id, CaptureStatus status) =>
      _repository.updateStatus(id, status, _clock().toUtc());
}

/// Deletes a capture (requirement 5.3).
class DeleteCapture {
  const DeleteCapture(this._repository);

  final CaptureRepository _repository;

  Future<void> call(String id) => _repository.deleteCapture(id);
}

/// Turns a capture into a task without retyping (requirement 5.3).
///
/// The task is created first and the capture is deleted after. If deleting
/// fails, the capture stays in the Inbox next to the new task: nothing is
/// lost, at worst the user deletes it by hand.
class ConvertCaptureToTask {
  const ConvertCaptureToTask(this._repository, this._createTask);

  final CaptureRepository _repository;
  final CreateTask _createTask;

  Future<Task> call(String id) async {
    final capture = await _repository.getCapture(id);
    final task = await _createTask(captureToTaskInput(capture.content));
    await _repository.deleteCapture(id);
    return task;
  }
}

/// Watches captures with one status, newest first.
class WatchCaptures {
  const WatchCaptures(this._repository);

  final CaptureRepository _repository;

  Stream<List<Capture>> call(CaptureStatus status) =>
      _repository.watchCaptures(status);
}
