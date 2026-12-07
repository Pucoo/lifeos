import '../../../../core/time/local_day.dart';
import 'task.dart';

/// Allowed status transitions (design.md section 6.3). A transition to the
/// same status is never allowed.
const Map<TaskStatus, Set<TaskStatus>> taskStatusTransitions = {
  TaskStatus.todo: {
    TaskStatus.inProgress,
    TaskStatus.done,
    TaskStatus.archived,
  },
  TaskStatus.inProgress: {
    TaskStatus.todo,
    TaskStatus.done,
    TaskStatus.archived,
  },
  TaskStatus.done: {
    TaskStatus.todo,
    TaskStatus.inProgress,
    TaskStatus.archived,
  },
  TaskStatus.archived: {TaskStatus.todo},
};

bool canChangeTaskStatus(TaskStatus from, TaskStatus to) =>
    taskStatusTransitions[from]!.contains(to);

/// The completion time after a valid transition to [to].
///
/// - Any transition to done sets [nowUtc].
/// - Archiving keeps [current] (null unless archived from done).
/// - Every other target (todo, inProgress) clears it. This covers reopening
///   a done task and restoring an archived task.
DateTime? completedAtAfterTransition({
  required TaskStatus to,
  required DateTime? current,
  required DateTime nowUtc,
}) {
  if (to == TaskStatus.done) return nowUtc;
  if (to == TaskStatus.archived) return current;
  return null;
}

/// True when [task] is still open and its due date is before the local day
/// of [now]. Tasks without a due date are never overdue.
bool isTaskOverdue(Task task, DateTime now) {
  final dueDate = task.dueDate;
  if (dueDate == null) return false;
  if (task.status != TaskStatus.todo && task.status != TaskStatus.inProgress) {
    return false;
  }
  return dueDate.isBefore(localDateOnly(now));
}

/// Default list order (design.md section 6.4): due date ascending with no
/// due date last, then priority high to low, then oldest first. The id
/// breaks remaining ties so the order is stable.
int compareTasksByDefaultOrder(Task a, Task b) {
  final aDue = a.dueDate;
  final bDue = b.dueDate;
  if (aDue != null || bDue != null) {
    if (aDue == null) return 1;
    if (bDue == null) return -1;
    final byDue = aDue.compareTo(bDue);
    if (byDue != 0) return byDue;
  }
  final byPriority = b.priority.index.compareTo(a.priority.index);
  if (byPriority != 0) return byPriority;
  final byCreated = a.createdAt.compareTo(b.createdAt);
  if (byCreated != 0) return byCreated;
  return a.id.compareTo(b.id);
}

/// Order of completed tasks: completion time ascending, then id.
int compareTasksByCompletion(Task a, Task b) {
  final aDone = a.completedAt;
  final bDone = b.completedAt;
  if (aDone != null && bDone != null) {
    final byTime = aDone.compareTo(bDone);
    if (byTime != 0) return byTime;
  } else if (aDone != null) {
    return -1;
  } else if (bDone != null) {
    return 1;
  }
  return a.id.compareTo(b.id);
}
