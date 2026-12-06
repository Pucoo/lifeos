/// Application-level failures, per design.md section 9.
///
/// Use cases and repositories throw these instead of leaking Drift/SQLite
/// exceptions to the domain or presentation layers. [message] is safe to
/// show to the user.
sealed class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Input failed validation before it reached the database
/// (e.g. schedule end time before start time).
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// The database rejected the operation (e.g. constraint violation) in a
/// way that isn't a plain validation error.
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

/// A lookup did not find the requested record.
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// The operation would create a record that already exists
/// (e.g. a duplicate habit log for the same day).
class DuplicateFailure extends Failure {
  const DuplicateFailure(super.message);
}
