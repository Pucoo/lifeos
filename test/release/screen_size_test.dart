// Release check: the main screens lay out without overflow on small phones,
// large phones, tablets and with large system text, in light and dark
// themes (1.0 spec, requirement 3.3).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';

import '../features/settings/domain/fake_settings_repository.dart';
import '../support/app_harness.dart';

const _sizes = <String, Size>{
  'small phone 320x568': Size(320, 568),
  'phone 360x800': Size(360, 800),
  'large phone 412x915': Size(412, 915),
  'phone landscape 800x360': Size(800, 360),
  'tablet 800x1280': Size(800, 1280),
};

const _routes = <String, String>{
  'today': AppRoutes.today,
  'schedule': AppRoutes.schedule,
  'habits': AppRoutes.habits,
  'review': AppRoutes.review,
  'tasks': AppRoutes.tasks,
  'inbox': AppRoutes.inbox,
  'wrap-up': AppRoutes.wrapUp,
  'rolling review': AppRoutes.rollingReview,
  'settings': AppRoutes.settings,
  'reminder settings': AppRoutes.reminderSettings,
};

Future<void> _check(
  WidgetTester tester, {
  required Size size,
  required double textScale,
  required String location,
  AppThemeMode theme = AppThemeMode.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await pumpLifeOsApp(
    tester,
    location: location,
    settings: FakeSettingsRepository(
      AppSettings.defaults.copyWith(themeMode: theme),
    ),
  );

  expect(find.byType(Scaffold), findsWidgets);
  expect(tester.takeException(), isNull);
}

void main() {
  for (final size in _sizes.entries) {
    for (final textScale in const [1.0, 2.0]) {
      for (final route in _routes.entries) {
        testWidgets(
          '${route.key} on ${size.key}, text x$textScale has no overflow',
          (tester) => _check(
            tester,
            size: size.value,
            textScale: textScale,
            location: route.value,
          ),
        );
      }
    }
  }

  for (final route in _routes.entries) {
    testWidgets('${route.key} in dark mode, small phone, text x2.0', (
      tester,
    ) async {
      await _check(
        tester,
        size: _sizes['small phone 320x568']!,
        textScale: 2,
        location: route.value,
        theme: AppThemeMode.dark,
      );
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.dark,
      );
    });
  }
}
