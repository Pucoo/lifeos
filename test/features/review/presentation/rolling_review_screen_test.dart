import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/capture/domain/entities/capture.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';
import 'package:lifeos/features/tasks/domain/entities/task.dart';

import '../../../support/app_harness.dart';
import '../../capture/domain/fake_capture_repository.dart';
import '../../settings/domain/fake_settings_repository.dart';
import '../../tasks/domain/fake_task_repository.dart';

void main() {
  testWidgets('summarizes the configured number of days', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final tasks = FakeTaskRepository()
      ..seed(
        Task(
          id: 'late',
          title: 'Fix bike',
          priority: TaskPriority.medium,
          status: TaskStatus.todo,
          dueDate: DateTime(2026, 3, 5),
          createdAt: DateTime.utc(2026, 3, 1),
          updatedAt: DateTime.utc(2026, 3, 1),
        ),
      )
      ..seed(
        Task(
          id: 'done',
          title: 'Write post',
          priority: TaskPriority.medium,
          status: TaskStatus.done,
          completedAt: DateTime(2026, 3, 9, 20).toUtc(),
          createdAt: DateTime.utc(2026, 3, 1),
          updatedAt: DateTime.utc(2026, 3, 1),
        ),
      );
    final captures = FakeCaptureRepository()
      ..seed(
        Capture(
          id: 'c1',
          content: 'Video idea',
          status: CaptureStatus.inbox,
          createdAt: DateTime.utc(2026, 3, 9),
          updatedAt: DateTime.utc(2026, 3, 9),
        ),
      );

    await pumpLifeOsApp(
      tester,
      tasks: tasks,
      captures: captures,
      settings: FakeSettingsRepository(
        AppSettings.defaults.copyWith(rollingReviewDays: 4),
      ),
      location: AppRoutes.rollingReview,
    );

    expect(find.textContaining('Last 4 days'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Write post'), findsOneWidget);
    expect(find.byKey(const ValueKey('overdue-late')), findsOneWidget);
    expect(find.text('Video idea'), findsOneWidget);
    expect(find.text('No active habits.'), findsOneWidget);
  });
}
