import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/reminders/domain/entities/planned_reminder.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';

import '../../../support/app_harness.dart';
import '../../reminders/domain/fake_reminder_scheduler.dart';
import '../../schedule/domain/fake_schedule_repository.dart';
import '../domain/fake_settings_repository.dart';

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  late FakeSettingsRepository settings;
  late FakeReminderScheduler reminders;

  setUp(() {
    settings = FakeSettingsRepository();
    reminders = FakeReminderScheduler();
  });

  Future<void> pump(WidgetTester tester, String location) {
    _useTallScreen(tester);
    return pumpLifeOsApp(
      tester,
      settings: settings,
      reminders: reminders,
      location: location,
    );
  }

  testWidgets('Settings opens from Today and switches to the dark theme', (
    tester,
  ) async {
    await pump(tester, AppRoutes.today);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(settings.settings.themeMode, AppThemeMode.dark);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('Settings'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('choosing Tiếng Việt switches the text and saves it', (
    tester,
  ) async {
    await pump(tester, AppRoutes.settings);
    expect(find.text('Language'), findsOneWidget);

    await tester.tap(find.text('Tiếng Việt'));
    await tester.pumpAndSettle();

    expect(settings.settings.language, AppLanguage.vi);
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('choosing System returns to the device language', (tester) async {
    await pump(tester, AppRoutes.settings);
    await tester.tap(find.text('Tiếng Việt'));
    await tester.pumpAndSettle();
    expect(find.text('Cài đặt'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<AppLanguage>),
        matching: find.text('Theo hệ thống'),
      ),
    );
    await tester.pumpAndSettle();

    expect(settings.settings.language, AppLanguage.system);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('changes the rolling review length', (tester) async {
    await pump(tester, AppRoutes.settings);
    await tester.tap(find.text('3 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 days').last);
    await tester.pumpAndSettle();
    expect(settings.settings.rollingReviewDays, 5);
  });

  testWidgets('works without notification permission and explains it', (
    tester,
  ) async {
    await pump(tester, AppRoutes.reminderSettings);
    expect(find.text('Notifications are off'), findsOneWidget);
    expect(find.textContaining('system settings'), findsOneWidget);

    reminders.grantOnRequest = true;
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications are allowed'), findsOneWidget);
  });

  testWidgets('turning on the wrap-up reminder schedules it', (tester) async {
    await pump(tester, AppRoutes.reminderSettings);
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Daily wrap-up'),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      settings.settings.wrapUpReminderMinute,
      AppSettings.defaultWrapUpMinute,
    );
    expect(reminders.permissionRequests, 1);
    expect(reminders.plans.last.map((r) => r.title), contains('Daily wrap-up'));
  });

  testWidgets('an event reminder set in the form is scheduled', (tester) async {
    final schedule = FakeScheduleRepository();
    _useTallScreen(tester);
    await pumpLifeOsApp(
      tester,
      schedule: schedule,
      settings: settings,
      reminders: reminders,
      location: AppRoutes.newSchedule,
    );
    await tester.enterText(find.byType(TextFormField).first, 'Football');
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10 minutes before').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final entry = schedule.entries.values.single;
    expect(entry.reminderOffsetMinutes, 10);
    expect(entry.kind, ScheduleKind.recurring);
    final reminder = reminders.plans.last.single;
    expect(reminder.repeat, ReminderRepeat.weekly);
    expect(reminder.minuteOfDay, 9 * 60 - 10);
  });
}
