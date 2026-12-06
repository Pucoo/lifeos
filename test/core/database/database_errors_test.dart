import 'package:drift/drift.dart'
    show DriftWrappedException, InvalidDataException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_errors.dart';
import 'package:lifeos/core/failures/failure.dart';

SqliteException _sqlite(int code) =>
    SqliteException(extendedResultCode: code, message: 'sqlite says no');

void main() {
  group('databaseErrorToFailure', () {
    test('primary key and unique violations become DuplicateFailure', () {
      for (final code in [1555, 2067]) {
        final failure = databaseErrorToFailure(
          _sqlite(code),
          message: 'db',
          duplicateMessage: 'dup',
        );
        expect(failure, isA<DuplicateFailure>());
        expect(failure!.message, 'dup');
      }
    });

    test('other SQLite and Drift errors become DatabaseFailure', () {
      for (final error in <Object>[
        _sqlite(19), // generic constraint failure
        _sqlite(5), // SQLITE_BUSY
        DriftWrappedException(message: 'wrapped'),
        InvalidDataException('invalid'),
      ]) {
        final failure = databaseErrorToFailure(error, message: 'db');
        expect(failure, isA<DatabaseFailure>(), reason: '$error');
        expect(failure!.message, 'db');
      }
    });

    test('an existing Failure is kept as is', () {
      const failure = NotFoundFailure('gone');
      expect(databaseErrorToFailure(failure, message: 'db'), same(failure));
    });

    test('unknown errors are not converted', () {
      expect(databaseErrorToFailure(StateError('bug'), message: 'db'), isNull);
      expect(databaseErrorToFailure(TypeError(), message: 'db'), isNull);
    });
  });

  group('guardDatabase', () {
    test('converts known errors and keeps the original stack trace', () async {
      StackTrace? original;
      Object? caught;
      StackTrace? caughtTrace;
      try {
        await guardDatabase<void>(() async {
          try {
            throw _sqlite(5);
          } catch (_, stackTrace) {
            original = stackTrace;
            rethrow;
          }
        }, message: 'db');
      } catch (error, stackTrace) {
        caught = error;
        caughtTrace = stackTrace;
      }
      expect(caught, isA<DatabaseFailure>());
      expect(caughtTrace.toString(), original.toString());
    });

    test('rethrows unknown errors unchanged', () async {
      final bug = StateError('bug');
      await expectLater(
        guardDatabase<void>(() async => throw bug, message: 'db'),
        throwsA(same(bug)),
      );
    });

    test('returns the result when nothing fails', () async {
      expect(await guardDatabase(() async => 42, message: 'db'), 42);
    });
  });

  group('guardDatabaseStream', () {
    test('converts known errors and passes unknown errors through', () async {
      final bug = StateError('bug');
      final errors = <Object>[];
      final values = await guardDatabaseStream(
        Stream<int>.multi((controller) {
          controller
            ..add(1)
            ..addError(_sqlite(5))
            ..addError(bug)
            ..add(2)
            ..close();
        }),
        message: 'db',
      ).handleError(errors.add).toList();

      expect(values, [1, 2]);
      expect(errors, hasLength(2));
      expect(errors[0], isA<DatabaseFailure>());
      expect(errors[1], same(bug));
    });
  });
}
