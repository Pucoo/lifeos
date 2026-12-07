import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables.dart' as storage;

/// The only code that queries the tasks table. Works with Drift rows and
/// storage strings; mapping to domain types happens in the repository.
class TaskLocalDataSource {
  TaskLocalDataSource(this._db);

  final AppDatabase _db;

  /// Rows with [status], or all non-archived rows when [status] is null.
  Stream<List<Task>> watchTasks({String? status}) {
    final query = _db.select(_db.tasks)
      ..where(
        (t) => status == null
            ? t.status.equals(storage.TaskStatus.archived).not()
            : t.status.equals(status),
      );
    return query.watch();
  }

  /// Non-archived rows with `startUtcMs <= dueDateUtcMs < endUtcMs`.
  Stream<List<Task>> watchTasksDueBetween(int startUtcMs, int endUtcMs) {
    final query = _db.select(_db.tasks)
      ..where(
        (t) =>
            t.status.equals(storage.TaskStatus.archived).not() &
            t.dueDateUtcMs.isBiggerOrEqualValue(startUtcMs) &
            t.dueDateUtcMs.isSmallerThanValue(endUtcMs),
      );
    return query.watch();
  }

  /// Rows with `startUtcMs <= completedAtUtcMs < endUtcMs` whose status is
  /// done or archived.
  Stream<List<Task>> watchTasksCompletedBetween(int startUtcMs, int endUtcMs) {
    final query = _db.select(_db.tasks)
      ..where(
        (t) =>
            t.status.isIn([
              storage.TaskStatus.done,
              storage.TaskStatus.archived,
            ]) &
            t.completedAtUtcMs.isBiggerOrEqualValue(startUtcMs) &
            t.completedAtUtcMs.isSmallerThanValue(endUtcMs),
      );
    return query.watch();
  }

  Future<Task?> findTask(String id) =>
      (_db.select(_db.tasks)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<String>> usedAreas() {
    final query = _db.selectOnly(_db.tasks, distinct: true)
      ..addColumns([_db.tasks.area])
      ..where(_db.tasks.area.isNotNull())
      ..orderBy([OrderingTerm.asc(_db.tasks.area)]);
    return query.map((row) => row.read(_db.tasks.area)!).get();
  }

  Future<void> insertTask(TasksCompanion row) =>
      _db.into(_db.tasks).insert(row);

  /// Returns the number of updated rows (0 when [id] does not exist).
  Future<int> updateTask(String id, TasksCompanion row) =>
      (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(row);

  /// Updates only if the stored status equals [expectedStatus]. Returns the
  /// number of updated rows.
  Future<int> updateTaskIfStatus(
    String id,
    String expectedStatus,
    TasksCompanion row,
  ) =>
      (_db.update(_db.tasks)
            ..where((t) => t.id.equals(id) & t.status.equals(expectedStatus)))
          .write(row);

  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);
}
