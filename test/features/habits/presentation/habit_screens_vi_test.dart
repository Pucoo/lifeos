import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/habits/domain/entities/habit.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';

import '../../../support/app_harness.dart';
import '../../settings/domain/fake_settings_repository.dart';
import '../domain/fake_habit_repository.dart';

void main() {
  testWidgets('Habits screen renders in Vietnamese', (tester) async {
    final repository = FakeHabitRepository()
      ..seed(
        Habit(
          id: 'a',
          name: 'Read',
          weekdays: const {1, 2, 3, 4, 5, 6, 7},
          isActive: true,
          createdAt: DateTime(2026, 3, 2, 8).toUtc(),
          updatedAt: DateTime(2026, 3, 2, 8).toUtc(),
        ),
      );

    await pumpLifeOsApp(
      tester,
      habits: repository,
      settings: FakeSettingsRepository(
        const AppSettings(language: AppLanguage.vi),
      ),
      location: AppRoutes.habits,
    );

    expect(find.text('Thói quen mới'), findsOneWidget);
    // User data stays as entered.
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Mỗi ngày · Hoàn thành 0/2'), findsOneWidget);
  });
}
