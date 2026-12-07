import '../../../../core/time/clock.dart';
import '../../../../core/time/local_day.dart';
import '../repositories/backup_repository.dart';

/// The suggested backup file name for [now], for example
/// `lifeos-backup-2026-03-10.sqlite`.
String backupFileName(DateTime now) =>
    'lifeos-backup-${formatLocalDate(now)}.sqlite';

/// Exports the database (requirement 1.2). Returns false when cancelled.
class ExportBackup {
  const ExportBackup(this._repository, this._clock);

  final BackupRepository _repository;
  final Clock _clock;

  Future<bool> call() => _repository.exportDatabase(backupFileName(_clock()));
}
