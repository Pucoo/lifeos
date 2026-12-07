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

/// Failure code of the default [duplicateMessage].
const duplicateRecordCode = 'database.duplicate';

/// Converts a known database error into a [Failure] (design.md section 9).
///
/// Returns null for any other error, so callers rethrow it unchanged and
/// programming errors are never hidden. An existing [Failure] is returned
/// as is. [message] is the English text of a [DatabaseFailure] and [code]
/// its translation code; [duplicateMessage] and [duplicateCode] are used
/// for primary key and unique violations.
Failure? databaseErrorToFailure(
  Object error, {
  required String message,
  String? code,
  String duplicateMessage = 'This record already exists.',
  String duplicateCode = duplicateRecordCode,
}) {
  return switch (error) {
    Failure() => error,
    SqliteException(:final extendedResultCode)
        when extendedResultCode == _sqlitePrimaryKeyViolation ||
            extendedResultCode == _sqliteUniqueViolation =>
      DuplicateFailure(duplicateMessage, code: duplicateCode),
    SqliteException() ||
    DriftWrappedException() ||
    InvalidDataException() ||
    CouldNotRollBackException() => DatabaseFailure(message, code: code),
    DriftRemoteException(:final remoteCause) => databaseErrorToFailure(
      remoteCause,
      message: message,
      code: code,
      duplicateMessage: duplicateMessage,
      duplicateCode: duplicateCode,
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
  String? code,
  String duplicateMessage = 'This record already exists.',
  String duplicateCode = duplicateRecordCode,
}) async {
  try {
    return await action();
  } catch (error, stackTrace) {
    final failure = databaseErrorToFailure(
      error,
      message: message,
      code: code,
      duplicateMessage: duplicateMessage,
      duplicateCode: duplicateCode,
    );
    if (failure == null) rethrow;
    Error.throwWithStackTrace(failure, stackTrace);
  }
}

/// Converts known database errors in [stream] the same way as
/// [guardDatabase]. Unknown errors pass through unchanged.
Stream<T> guardDatabaseStream<T>(
  Stream<T> stream, {
  required String message,
  String? code,
}) {
  return stream.transform(
    StreamTransformer.fromHandlers(
      handleError: (error, stackTrace, sink) {
        sink.addError(
          databaseErrorToFailure(error, message: message, code: code) ?? error,
          stackTrace,
        );
      },
    ),
  );
}
