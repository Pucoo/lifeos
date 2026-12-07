import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';
import 'package:lifeos/features/tasks/domain/usecases/update_task.dart';

import 'fake_task_repository.dart';

Task _task(TaskStatus status) => Task(
  id: 't1',
  title: 'Send invoice',
  description: 'March',
  priority: TaskPriority.high,
  area: 'work',
  status: status,
  dueDate: DateTime(2026, 3, 10),
  createdAt: DateTime.utc(2026, 3, 1),
  updatedAt: DateTime.utc(2026, 3, 1),
);

void main() {
  late FakeTaskRepository repository;
  late RescheduleTask reschedule;

  setUp(() {
    repository = FakeTaskRepository();
    reschedule = RescheduleTask(
      repository,
      UpdateTask(repository, () => DateTime.utc(2026, 3, 10, 21)),
    );
  });

  test('moves the due date and keeps the rest', () async {
    repository.seed(_task(TaskStatus.inProgress));
    await reschedule('t1', DateTime(2026, 3, 11, 15));
    final task = repository.tasks['t1']!;
    expect(task.dueDate, DateTime(2026, 3, 11));
    expect(task.title, 'Send invoice');
    expect(task.description, 'March');
    expect(task.priority, TaskPriority.high);
    expect(task.area, 'work');
    expect(task.status, TaskStatus.inProgress);
  });

  test('done and archived tasks are not moved', () async {
    for (final status in [TaskStatus.done, TaskStatus.archived]) {
      repository.seed(_task(status));
      await expectLater(
        reschedule('t1', DateTime(2026, 3, 11)),
        throwsA(isA<ValidationFailure>()),
      );
      expect(repository.tasks['t1']!.dueDate, DateTime(2026, 3, 10));
    }
  });
}
