/// Application-level failures, per design.md section 9.
///
/// Use cases and repositories throw these instead of leaking Drift/SQLite
/// exceptions to the domain or presentation layers. [message] is an English
/// text for logs and tests. The UI shows a translated text chosen by [code]
/// (see `lib/l10n/failure_text.dart`) and falls back to [message].
sealed class Failure implements Exception {
  const Failure(this.message, {this.code, this.args = const {}});

  final String message;

  /// Stable identifier of the failure, for example `task.titleRequired`.
  /// Null when the failure has no translation.
  final String? code;

  /// Values that the translated text needs, for example `{'max': 120}`.
  final Map<String, Object> args;

  @override
  String toString() => '$runtimeType: $message';
}

/// Input failed validation before it reached the database
/// (e.g. schedule end time before start time).
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code, super.args});
}

/// The database rejected the operation (e.g. constraint violation) in a
/// way that isn't a plain validation error.
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.code, super.args});
}

/// A lookup did not find the requested record.
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.code, super.args});
}

/// The operation would create a record that already exists
/// (e.g. a duplicate habit log for the same day).
class DuplicateFailure extends Failure {
  const DuplicateFailure(super.message, {super.code, super.args});
}
