// Release check: tap target size, labels and text contrast on the main
// screens, using Flutter's accessibility guidelines.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';

import '../support/app_harness.dart';

const _routes = <String, String>{
  'today': AppRoutes.today,
  'schedule': AppRoutes.schedule,
  'habits': AppRoutes.habits,
  'review': AppRoutes.review,
  'tasks': AppRoutes.tasks,
};

void main() {
  for (final route in _routes.entries) {
    group('${route.key} screen', () {
      testWidgets('tap targets are at least 48dp', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpLifeOsApp(tester, location: route.value);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('tappable elements have labels', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpLifeOsApp(tester, location: route.value);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('text has enough contrast', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpLifeOsApp(tester, location: route.value);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    });
  }
}
