import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart';
import 'package:lifeos/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:lifeos/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:lifeos/features/settings/domain/entities/app_settings.dart';

void main() {
  late AppDatabase db;
  late SettingsRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = SettingsRepositoryImpl(SettingsLocalDataSource(db));
  });

  tearDown(() => db.close());

  test('an empty table gives the defaults', () async {
    expect(await repository.watchSettings().first, AppSettings.defaults);
  });

  test('saved settings round-trip, including reminders turned off', () async {
    final settings = AppSettings.defaults.copyWith(
      themeMode: AppThemeMode.dark,
      language: AppLanguage.vi,
      quietHoursStartMinute: 22 * 60,
      quietHoursEndMinute: 7 * 60,
      wrapUpReminderMinute: 21 * 60 + 30,
      rollingReviewDays: 4,
      rollingReviewReminderMinute: 20 * 60,
      hideNotificationText: true,
    );
    await repository.saveSettings(settings, DateTime.utc(2026, 3, 10));
    expect(await repository.watchSettings().first, settings);

    final off = settings.copyWith(wrapUpReminderMinute: null);
    await repository.saveSettings(off, DateTime.utc(2026, 3, 11));
    expect(await repository.watchSettings().first, off);
  });

  test('each language round-trips', () async {
    for (final language in AppLanguage.values) {
      final settings = AppSettings.defaults.copyWith(language: language);
      await repository.saveSettings(settings, DateTime.utc(2026, 3, 10));
      expect((await repository.watchSettings().first).language, language);
    }
  });

  test('an unknown stored language falls back to system', () async {
    await db
        .into(db.appSettings)
        .insert(
          AppSettingsCompanion.insert(
            name: 'language',
            value: 'fr',
            updatedAtUtcMs: 0,
          ),
        );
    expect(
      (await repository.watchSettings().first).language,
      AppLanguage.system,
    );
  });

  test('unreadable values fall back to the defaults', () async {
    for (final (name, value) in [
      ('themeMode', 'purple'),
      ('language', 'klingon'),
      ('quietHoursStart', '99999'),
      ('rollingReviewDays', '12'),
      ('wrapUpReminder', 'soon'),
    ]) {
      await db
          .into(db.appSettings)
          .insert(
            AppSettingsCompanion.insert(
              name: name,
              value: value,
              updatedAtUtcMs: 0,
            ),
          );
    }
    expect(await repository.watchSettings().first, AppSettings.defaults);
  });
}
