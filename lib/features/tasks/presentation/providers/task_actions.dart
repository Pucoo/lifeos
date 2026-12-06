import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures/failure.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_input.dart';
import 'task_providers.dart';

/// User actions on tasks (design.md section 2).
///
/// Each action returns null on success or the [Failure] to show. The state
/// is loading while an action runs and holds the last error. Errors that
/// are not a [Failure] are stored and rethrown so they reach Flutter's
/// error handling instead of being swallowed.
final taskActionsProvider = AsyncNotifierProvider<TaskActions, void>(
  TaskActions.new,
);

class TaskActions extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> create(TaskInput input) =>
      _run(() => ref.read(createTaskProvider)(input));

  Future<Failure?> edit(String id, TaskInput input) =>
      _run(() => ref.read(updateTaskProvider)(id, input));

  Future<Failure?> changeStatus(String id, TaskStatus status) =>
      _run(() => ref.read(changeTaskStatusProvider)(id, status));

  Future<Failure?> archive(String id) =>
      _run(() => ref.read(archiveTaskProvider)(id));

  Future<Failure?> restore(String id) =>
      _run(() => ref.read(restoreTaskProvider)(id));

  Future<Failure?> _run(Future<Object?> Function() action) async {
    state = const AsyncLoading();
    try {
      await action();
      state = const AsyncData(null);
      return null;
    } on Failure catch (failure, stackTrace) {
      state = AsyncError(failure, stackTrace);
      return failure;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}
