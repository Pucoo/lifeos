import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/time/clock_provider.dart';
import 'package:lifeos/features/tasks/domain/repositories/task_repository.dart';
import 'package:lifeos/features/tasks/presentation/providers/task_providers.dart';

/// Fixed "now" for widget tests: Tuesday 10 March 2026, 09:00 local.
final testNow = DateTime(2026, 3, 10, 9);

/// Pumps the whole app with [repository] instead of the database and a
/// fixed clock, then opens [location].
///
/// The router is a single app-wide instance, so every test sets its start
/// location explicitly.
Future<void> pumpTaskApp(
  WidgetTester tester,
  TaskRepository repository, {
  String location = AppRoutes.today,
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        taskRepositoryProvider.overrideWithValue(repository),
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
