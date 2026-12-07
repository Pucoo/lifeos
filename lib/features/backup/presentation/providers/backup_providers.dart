import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/database/database_file.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../shared/providers/action_notifier.dart';
import '../../data/datasources/backup_file_picker.dart';
import '../../data/repositories/backup_repository_impl.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/usecases/backup_use_cases.dart';

/// The backup repository. Widget tests override this provider.
final backupRepositoryProvider = Provider<BackupRepository>(
  (ref) => BackupRepositoryImpl(
    database: ref.watch(appDatabaseProvider),
    databaseFile: lifeosDatabaseFile,
    tempDirectory: getTemporaryDirectory,
    picker: const SystemBackupFilePicker(),
  ),
);

final backupActionsProvider = AsyncNotifierProvider<BackupActions, void>(
  BackupActions.new,
);

/// Backup actions. Each returns null on success or the [Failure] to show.
class BackupActions extends ActionNotifier {
  BackupRepository get _repository => ref.read(backupRepositoryProvider);

  /// [onDone] receives false when the user cancelled.
  Future<Failure?> export({required void Function(bool saved) onDone}) =>
      run(() async {
        onDone(await ExportBackup(_repository, ref.read(clockProvider))());
      });

  /// [onPicked] receives the checked file, or null when cancelled.
  Future<Failure?> pick({
    required void Function(RestoreCandidate? candidate) onPicked,
  }) => run(() async => onPicked(await _repository.pickBackup()));

  /// Restores [candidate] and reopens the database, so every screen shows
  /// the restored data.
  Future<Failure?> restore(RestoreCandidate candidate) => run(() async {
    await _repository.restore(candidate);
    ref.invalidate(appDatabaseProvider);
  });
}
