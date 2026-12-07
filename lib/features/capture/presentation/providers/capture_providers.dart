import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../shared/providers/action_notifier.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../data/datasources/capture_local_datasource.dart';
import '../../data/repositories/capture_repository_impl.dart';
import '../../domain/entities/capture.dart';
import '../../domain/repositories/capture_repository.dart';
import '../../domain/usecases/capture_use_cases.dart';

/// The capture repository. Widget tests override this provider.
final captureRepositoryProvider = Provider<CaptureRepository>(
  (ref) => CaptureRepositoryImpl(
    CaptureLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
);

const _uuid = Uuid();

final captureIdGeneratorProvider = Provider<CaptureIdGenerator>(
  (ref) => _uuid.v4,
);

/// Captures with one status, newest first.
final capturesProvider = StreamProvider.autoDispose
    .family<List<Capture>, CaptureStatus>(
      (ref, status) =>
          WatchCaptures(ref.watch(captureRepositoryProvider))(status),
    );

final captureActionsProvider = AsyncNotifierProvider<CaptureActions, void>(
  CaptureActions.new,
);

/// User actions on captures. Each returns null on success or the
/// [Failure] to show.
class CaptureActions extends ActionNotifier {
  CaptureRepository get _repository => ref.read(captureRepositoryProvider);

  Future<Failure?> create(String content) => run(
    () => CreateCapture(
      _repository,
      ref.read(clockProvider),
      ref.read(captureIdGeneratorProvider),
    )(content),
  );

  Future<Failure?> setStatus(String id, CaptureStatus status) => run(
    () => SetCaptureStatus(_repository, ref.read(clockProvider))(id, status),
  );

  Future<Failure?> delete(String id) =>
      run(() => DeleteCapture(_repository)(id));

  /// Converts a capture. On success [onCreated] receives the new task.
  Future<Failure?> convertToTask(String id, {void Function(Task)? onCreated}) =>
      run(() async {
        final task = await ConvertCaptureToTask(
          _repository,
          ref.read(createTaskProvider),
        )(id);
        onCreated?.call(task);
      });
}
