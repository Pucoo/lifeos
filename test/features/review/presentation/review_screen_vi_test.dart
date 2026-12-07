import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';

import '../../../support/app_harness.dart';
import '../../settings/domain/fake_settings_repository.dart';

void main() {
  testWidgets('the Review screen renders in Vietnamese', (tester) async {
    await pumpLifeOsApp(
      tester,
      settings: FakeSettingsRepository(
        const AppSettings(language: AppLanguage.vi),
      ),
      location: AppRoutes.review,
    );

    expect(find.text('Tổng kết ngày'), findsOneWidget);
    expect(find.text('Tổng kết nhanh'), findsOneWidget);
    expect(find.text('Tuần này chưa có việc nào xong.'), findsOneWidget);
    expect(find.text('Daily wrap-up'), findsNothing);
  });
}
