import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures/failure.dart';
import '../../../../shared/providers/action_notifier.dart';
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

class TaskActions extends ActionNotifier {
  Future<Failure?> create(TaskInput input) =>
      run(() => ref.read(createTaskProvider)(input));

  Future<Failure?> edit(String id, TaskInput input) =>
      run(() => ref.read(updateTaskProvider)(id, input));

  Future<Failure?> changeStatus(String id, TaskStatus status) =>
      run(() => ref.read(changeTaskStatusProvider)(id, status));

  Future<Failure?> archive(String id) =>
      run(() => ref.read(archiveTaskProvider)(id));

  Future<Failure?> restore(String id) =>
      run(() => ref.read(restoreTaskProvider)(id));

  Future<Failure?> reschedule(String id, DateTime dueDate) =>
      run(() => ref.read(rescheduleTaskProvider)(id, dueDate));
}
