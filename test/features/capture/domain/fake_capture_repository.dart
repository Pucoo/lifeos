import 'dart:async';

import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/capture/domain/entities/capture.dart';
import 'package:lifeos/features/capture/domain/repositories/capture_repository.dart';

/// In-memory [CaptureRepository] for tests.
class FakeCaptureRepository implements CaptureRepository {
  final Map<String, Capture> captures = {};
  final _changes = StreamController<void>.broadcast();

  /// When set, [deleteCapture] throws it.
  Failure? deleteFailure;

  void seed(Capture capture) => captures[capture.id] = capture;

  List<Capture> _query(CaptureStatus status) =>
      captures.values.where((c) => c.status == status).toList()..sort((a, b) {
        final byTime = b.createdAt.compareTo(a.createdAt);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });

  @override
  Stream<List<Capture>> watchCaptures(CaptureStatus status) async* {
    yield _query(status);
    await for (final _ in _changes.stream) {
      yield _query(status);
    }
  }

  @override
  Future<Capture> getCapture(String id) async {
    final capture = captures[id];
    if (capture == null) throw const NotFoundFailure('Capture not found.');
    return capture;
  }

  @override
  Future<void> createCapture(Capture capture) async {
    captures[capture.id] = capture;
    _changes.add(null);
  }

  @override
  Future<void> updateStatus(
    String id,
    CaptureStatus status,
    DateTime updatedAt,
  ) async {
    final existing = await getCapture(id);
    captures[id] = Capture(
      id: id,
      content: existing.content,
      status: status,
      createdAt: existing.createdAt,
      updatedAt: updatedAt,
    );
    _changes.add(null);
  }

  @override
  Future<void> deleteCapture(String id) async {
    final failure = deleteFailure;
    if (failure != null) throw failure;
    await getCapture(id);
    captures.remove(id);
    _changes.add(null);
  }
}
