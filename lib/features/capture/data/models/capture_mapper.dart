import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/tables.dart' as tables;
import '../../../../core/failures/failure.dart';
import '../../domain/entities/capture.dart';

/// Converts between Drift capture rows and domain [Capture]s. An unknown
/// stored status is reported as a [DatabaseFailure].
abstract final class CaptureMapper {
  static String statusToStorage(CaptureStatus status) => switch (status) {
    CaptureStatus.inbox => tables.CaptureStatus.inbox,
    CaptureStatus.note => tables.CaptureStatus.note,
  };

  static CaptureStatus statusFromStorage(String value) => switch (value) {
    tables.CaptureStatus.inbox => CaptureStatus.inbox,
    tables.CaptureStatus.note => CaptureStatus.note,
    _ => throw const DatabaseFailure(
      'A saved capture is not valid.',
      code: 'capture.storedInvalid',
    ),
  };

  static DateTime _instant(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static int _ms(DateTime instant) => instant.toUtc().millisecondsSinceEpoch;

  static Capture fromRow(db.Capture row) => Capture(
    id: row.id,
    content: row.content,
    status: statusFromStorage(row.status),
    createdAt: _instant(row.createdAtUtcMs),
    updatedAt: _instant(row.updatedAtUtcMs),
  );

  static db.CapturesCompanion toInsert(Capture capture) =>
      db.CapturesCompanion.insert(
        id: capture.id,
        content: capture.content,
        status: Value(statusToStorage(capture.status)),
        createdAtUtcMs: _ms(capture.createdAt),
        updatedAtUtcMs: _ms(capture.updatedAt),
      );

  static db.CapturesCompanion toStatusUpdate(
    CaptureStatus status,
    DateTime updatedAt,
  ) => db.CapturesCompanion(
    status: Value(statusToStorage(status)),
    updatedAtUtcMs: Value(_ms(updatedAt)),
  );
}
