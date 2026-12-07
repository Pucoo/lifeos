import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart' hide Capture;
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/capture/data/datasources/capture_local_datasource.dart';
import 'package:lifeos/features/capture/data/repositories/capture_repository_impl.dart';
import 'package:lifeos/features/capture/domain/entities/capture.dart';

Capture _capture(String id, int minute, {CaptureStatus? status}) => Capture(
  id: id,
  content: 'Capture $id',
  status: status ?? CaptureStatus.inbox,
  createdAt: DateTime.utc(2026, 3, 10, 8, minute),
  updatedAt: DateTime.utc(2026, 3, 10, 8, minute),
);

void main() {
  late AppDatabase db;
  late CaptureRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = CaptureRepositoryImpl(CaptureLocalDataSource(db));
  });

  tearDown(() => db.close());

  test('stores captures and lists them newest first by status', () async {
    await repository.createCapture(_capture('a', 1));
    await repository.createCapture(_capture('b', 2));
    await repository.createCapture(
      _capture('c', 3, status: CaptureStatus.note),
    );
    final inbox = await repository.watchCaptures(CaptureStatus.inbox).first;
    expect(inbox.map((c) => c.id), ['b', 'a']);
    final notes = await repository.watchCaptures(CaptureStatus.note).first;
    expect(notes.single, _capture('c', 3, status: CaptureStatus.note));
  });

  test('updates the status and deletes', () async {
    await repository.createCapture(_capture('a', 1));
    final later = DateTime.utc(2026, 3, 11);
    await repository.updateStatus('a', CaptureStatus.note, later);
    final updated = await repository.getCapture('a');
    expect(updated.status, CaptureStatus.note);
    expect(updated.updatedAt, later);

    await repository.deleteCapture('a');
    await expectLater(
      repository.getCapture('a'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test(
    'unknown ids are NotFoundFailure, duplicate ids DuplicateFailure',
    () async {
      await expectLater(
        repository.updateStatus('x', CaptureStatus.note, DateTime.utc(2026)),
        throwsA(isA<NotFoundFailure>()),
      );
      await expectLater(
        repository.deleteCapture('x'),
        throwsA(isA<NotFoundFailure>()),
      );
      await repository.createCapture(_capture('a', 1));
      await expectLater(
        repository.createCapture(_capture('a', 2)),
        throwsA(isA<DuplicateFailure>()),
      );
    },
  );
}
