import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
// DriftRemoteException is how Drift reports errors from a background
// isolate. The API is marked experimental, but it is the only way to
// recognise those errors.
// ignore: experimental_member_use
import 'package:drift/remote.dart';

import '../failures/failure.dart';

/// SQLite extended result codes for constraint violations.
const _sqlitePrimaryKeyViolation = 1555; // SQLITE_CONSTRAINT_PRIMARYKEY
const _sqliteUniqueViolation = 2067; // SQLITE_CONSTRAINT_UNIQUE

/// Converts a known database error into a [Failure] (design.md section 9).
///
/// Returns null for any other error, so callers rethrow it unchanged and
/// programming errors are never hidden. An existing [Failure] is returned
/// as is. [message] is the user-facing text for a [DatabaseFailure];
/// [duplicateMessage] is used for primary key and unique violations.
Failure? databaseErrorToFailure(
  Object error, {
  required String message,
  String duplicateMessage = 'This record already exists.',
}) {
  return switch (error) {
    Failure() => error,
    SqliteException(:final extendedResultCode)
        when extendedResultCode == _sqlitePrimaryKeyViolation ||
            extendedResultCode == _sqliteUniqueViolation =>
      DuplicateFailure(duplicateMessage),
    SqliteException() ||
    DriftWrappedException() ||
    InvalidDataException() ||
    CouldNotRollBackException() => DatabaseFailure(message),
    DriftRemoteException(:final remoteCause) => databaseErrorToFailure(
      remoteCause,
      message: message,
      duplicateMessage: duplicateMessage,
    ),
    _ => null,
  };
}

/// Runs [action] and converts known database errors with
/// [databaseErrorToFailure], keeping the original stack trace. Unknown
/// errors are rethrown unchanged.
Future<T> guardDatabase<T>(
  Future<T> Function() action, {
  required String message,
  String duplicateMessage = 'This record already exists.',
}) async {
  try {
    return await action();
  } catch (error, stackTrace) {
    final failure = databaseErrorToFailure(
      error,
      message: message,
      duplicateMessage: duplicateMessage,
    );
    if (failure == null) rethrow;
    Error.throwWithStackTrace(failure, stackTrace);
  }
}

/// Converts known database errors in [stream] the same way as
/// [guardDatabase]. Unknown errors pass through unchanged.
Stream<T> guardDatabaseStream<T>(Stream<T> stream, {required String message}) {
  return stream.transform(
    StreamTransformer.fromHandlers(
      handleError: (error, stackTrace, sink) {
        sink.addError(
          databaseErrorToFailure(error, message: message) ?? error,
          stackTrace,
        );
      },
    ),
  );
}
