import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/habits/domain/repositories/habit_repository.dart';

import '../../../support/app_harness.dart';

/// Fixed "now" for widget tests: Tuesday 10 March 2026, 09:00 local.
final testNow = harnessNow;

/// Pumps the whole app with [repository] instead of the database and a
/// fixed clock, then opens [location]. The task and schedule repositories
/// are empty fakes.
Future<void> pumpHabitApp(
  WidgetTester tester,
  HabitRepository repository, {
  String location = AppRoutes.habits,
  bool settle = true,
}) => pumpLifeOsApp(
  tester,
  habits: repository,
  location: location,
  settle: settle,
);
