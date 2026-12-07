import '../../../../core/database/database_errors.dart';
import '../../../../core/failures/failure.dart';
import '../../domain/entities/capture.dart';
import '../../domain/repositories/capture_repository.dart';
import '../datasources/capture_local_datasource.dart';
import '../models/capture_mapper.dart';

const _notFound = NotFoundFailure(
  'This capture no longer exists.',
  code: 'capture.notFound',
);

/// Drift-backed [CaptureRepository].
class CaptureRepositoryImpl implements CaptureRepository {
  CaptureRepositoryImpl(this._dataSource);

  final CaptureLocalDataSource _dataSource;

  @override
  Stream<List<Capture>> watchCaptures(CaptureStatus status) =>
      guardDatabaseStream(
        _dataSource
            .watchByStatus(CaptureMapper.statusToStorage(status))
            .map((rows) => rows.map(CaptureMapper.fromRow).toList()),
        message: 'Could not load the inbox.',
        code: 'capture.inboxLoadFailed',
      );

  @override
  Future<Capture> getCapture(String id) => guardDatabase(
    () async {
      final row = await _dataSource.find(id);
      if (row == null) throw _notFound;
      return CaptureMapper.fromRow(row);
    },
    message: 'Could not load the capture.',
    code: 'capture.loadOneFailed',
  );

  @override
  Future<void> createCapture(Capture capture) => guardDatabase(
    () => _dataSource.insert(CaptureMapper.toInsert(capture)),
    message: 'Could not save the capture.',
    code: 'capture.saveFailed',
    duplicateMessage: 'A capture with this id already exists.',
    duplicateCode: 'capture.duplicateId',
  );

  @override
  Future<void> updateStatus(
    String id,
    CaptureStatus status,
    DateTime updatedAt,
  ) => guardDatabase(
    () async {
      final updated = await _dataSource.update(
        id,
        CaptureMapper.toStatusUpdate(status, updatedAt),
      );
      if (updated == 0) throw _notFound;
    },
    message: 'Could not update the capture.',
    code: 'capture.updateFailed',
  );

  @override
  Future<void> deleteCapture(String id) => guardDatabase(
    () async {
      final deleted = await _dataSource.delete(id);
      if (deleted == 0) throw _notFound;
    },
    message: 'Could not delete the capture.',
    code: 'capture.deleteFailed',
  );
}
