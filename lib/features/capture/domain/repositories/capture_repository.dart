import '../entities/capture.dart';

/// Stores and loads captures. Validation is done by the use cases.
/// Implementations throw `NotFoundFailure` for an unknown id and
/// `DatabaseFailure` for database errors.
abstract interface class CaptureRepository {
  /// Captures with [status], newest first.
  Stream<List<Capture>> watchCaptures(CaptureStatus status);

  Future<Capture> getCapture(String id);

  Future<void> createCapture(Capture capture);

  Future<void> updateStatus(
    String id,
    CaptureStatus status,
    DateTime updatedAt,
  );

  Future<void> deleteCapture(String id);
}
