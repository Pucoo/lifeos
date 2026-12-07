import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';

import '../../../support/app_harness.dart';
import '../../schedule/domain/fake_schedule_repository.dart';
import '../../settings/domain/fake_settings_repository.dart';

void main() {
  testWidgets('renders the Today screen in Vietnamese', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Harness "now" is Tuesday 10 March 2026, 09:00; this event runs now.
    final schedule = FakeScheduleRepository()
      ..seed(
        ScheduleEntry(
          id: 'standup',
          title: 'Standup',
          kind: ScheduleKind.recurring,
          weekday: DateTime.tuesday,
          startMinuteOfDay: 540,
          endMinuteOfDay: 600,
          createdAt: DateTime.utc(2026, 3, 1),
          updatedAt: DateTime.utc(2026, 3, 1),
        ),
      );

    await pumpLifeOsApp(
      tester,
      schedule: schedule,
      settings: FakeSettingsRepository(
        const AppSettings(language: AppLanguage.vi),
      ),
    );

    expect(find.text('Hôm nay'), findsWidgets);
    expect(find.text('Hôm nay chưa có gì được lên kế hoạch.'), findsOneWidget);
    expect(find.text('Đang diễn ra: Standup'), findsOneWidget);
    expect(find.text('Lịch hôm nay'), findsOneWidget);
    expect(find.text('Xem lịch'), findsOneWidget);
  });
}
