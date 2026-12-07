import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/tasks/domain/repositories/task_repository.dart';

import '../../../support/app_harness.dart';

/// Fixed "now" for widget tests: Tuesday 10 March 2026, 09:00 local.
final testNow = harnessNow;

/// Pumps the whole app with [repository] instead of the database and a
/// fixed clock, then opens [location]. The schedule and habit repositories
/// are empty fakes.
///
/// The router is a single app-wide instance, so every test sets its start
/// location explicitly.
Future<void> pumpTaskApp(
  WidgetTester tester,
  TaskRepository repository, {
  String location = AppRoutes.today,
  bool settle = true,
}) => pumpLifeOsApp(
  tester,
  tasks: repository,
  location: location,
  settle: settle,
);
