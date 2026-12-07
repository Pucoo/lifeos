/// A backup file the user picked that passed the checks and can be
/// restored.
class RestoreCandidate {
  const RestoreCandidate({required this.path, required this.schemaVersion});

  /// A local copy of the picked file.
  final String path;

  /// The schema version of the backup. Older versions are migrated when the
  /// restored database opens.
  final int schemaVersion;
}

/// Local backup export and restore (1.0 spec, requirements 1.2 and 1.3).
/// Implementations throw `ValidationFailure` for a file that is not a
/// usable LifeOS backup and `DatabaseFailure` when reading or writing fails.
abstract interface class BackupRepository {
  /// Writes a consistent copy of the database to a place the user picks.
  /// Returns false when the user cancels. The database is not changed.
  Future<bool> exportDatabase(String fileName);

  /// Lets the user pick a backup file and checks it. Returns null when the
  /// user cancels.
  Future<RestoreCandidate?> pickBackup();

  /// Closes the database, keeps the current file as a safety copy and puts
  /// [candidate] in its place. The app must reopen the database afterwards.
  Future<void> restore(RestoreCandidate candidate);
}
