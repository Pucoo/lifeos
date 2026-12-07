import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';

import '../../../support/app_harness.dart';
import '../../settings/domain/fake_settings_repository.dart';

void main() {
  testWidgets('the Inbox renders in Vietnamese', (tester) async {
    await pumpLifeOsApp(
      tester,
      settings: FakeSettingsRepository(
        const AppSettings(language: AppLanguage.vi),
      ),
      location: AppRoutes.inbox,
    );

    expect(find.text('Hộp thư nhanh'), findsWidgets);
    expect(find.text('Hộp thư nhanh đang trống'), findsOneWidget);
    expect(find.text('Inbox is empty'), findsNothing);
  });
}
