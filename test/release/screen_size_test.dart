// Release check: the main screens lay out without overflow on small phones,
// large phones, tablets and with large system text.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';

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
};

void main() {
  for (final size in _sizes.entries) {
    for (final textScale in const [1.0, 2.0]) {
      for (final route in _routes.entries) {
        testWidgets(
          '${route.key} on ${size.key}, text x$textScale has no overflow',
          (tester) async {
            tester.view.physicalSize = size.value;
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = textScale;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearAllTestValues);

            await pumpLifeOsApp(tester, location: route.value);

            expect(find.byType(Scaffold), findsWidgets);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
