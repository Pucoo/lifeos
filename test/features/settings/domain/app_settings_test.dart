import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';
import 'package:lifeos/features/settings/domain/usecases/update_settings.dart';

import 'fake_settings_repository.dart';

void main() {
  group('quiet hours', () {
    test('default 23:00 to 06:00 crosses midnight', () {
      const s = AppSettings.defaults;
      expect(s.isQuietAt(23 * 60), isTrue);
      expect(s.isQuietAt(2 * 60), isTrue);
      expect(s.isQuietAt(6 * 60 - 1), isTrue);
      expect(s.isQuietAt(6 * 60), isFalse);
      expect(s.isQuietAt(22 * 60 + 59), isFalse);
    });

    test('a range inside one day', () {
      final s = AppSettings.defaults.copyWith(
        quietHoursStartMinute: 13 * 60,
        quietHoursEndMinute: 14 * 60,
      );
      expect(s.isQuietAt(13 * 60 + 30), isTrue);
      expect(s.isQuietAt(14 * 60), isFalse);
      expect(s.isQuietAt(23 * 60), isFalse);
    });

    test('equal start and end means no quiet hours', () {
      final s = AppSettings.defaults.copyWith(
        quietHoursStartMinute: 0,
        quietHoursEndMinute: 0,
      );
      expect(s.isQuietAt(0), isFalse);
      expect(s.isQuietAt(12 * 60), isFalse);
    });
  });

  test('copyWith can turn a reminder off', () {
    final on = AppSettings.defaults.copyWith(wrapUpReminderMinute: 22 * 60);
    expect(on.wrapUpReminderMinute, 22 * 60);
    expect(
      on.copyWith(wrapUpReminderMinute: null).wrapUpReminderMinute,
      isNull,
    );
    expect(on.copyWith(rollingReviewDays: 4).wrapUpReminderMinute, 22 * 60);
  });

  group('UpdateSettings', () {
    test('saves valid settings', () async {
      final repository = FakeSettingsRepository();
      final settings = AppSettings.defaults.copyWith(rollingReviewDays: 5);
      await UpdateSettings(repository, () => DateTime(2026))(settings);
      expect(repository.settings, settings);
    });

    test('rejects a rolling review outside 2 to 7 days', () async {
      final update = UpdateSettings(
        FakeSettingsRepository(),
        () => DateTime(2026),
      );
      for (final days in [1, 8]) {
        await expectLater(
          update(AppSettings.defaults.copyWith(rollingReviewDays: days)),
          throwsA(isA<ValidationFailure>()),
        );
      }
    });

    test('rejects times outside the day', () async {
      final update = UpdateSettings(
        FakeSettingsRepository(),
        () => DateTime(2026),
      );
      await expectLater(
        update(AppSettings.defaults.copyWith(wrapUpReminderMinute: 1440)),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
