import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/time/clock_provider.dart';
import 'package:lifeos/features/habits/domain/repositories/habit_repository.dart';
import 'package:lifeos/features/habits/presentation/providers/habit_providers.dart';
import 'package:lifeos/features/tasks/presentation/providers/task_providers.dart';

import '../../tasks/domain/fake_task_repository.dart';

/// Fixed "now" for widget tests: Tuesday 10 March 2026, 09:00 local.
final testNow = DateTime(2026, 3, 10, 9);

/// Pumps the whole app with [repository] instead of the database and a
/// fixed clock, then opens [location]. The Today screen also reads tasks,
/// so an empty fake task repository is provided.
Future<void> pumpHabitApp(
  WidgetTester tester,
  HabitRepository repository, {
  String location = AppRoutes.habits,
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        habitRepositoryProvider.overrideWithValue(repository),
        taskRepositoryProvider.overrideWithValue(FakeTaskRepository()),
        clockProvider.overrideWithValue(() => testNow),
      ],
      child: const LifeOsApp(),
    ),
  );
  appRouter.go(location);
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
}
