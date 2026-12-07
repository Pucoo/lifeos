import 'dart:async';

import 'package:lifeos/features/settings/domain/entities/app_settings.dart';
import 'package:lifeos/features/settings/domain/repositories/settings_repository.dart';

/// In-memory [SettingsRepository] for tests.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.settings = AppSettings.defaults]);

  AppSettings settings;
  int saves = 0;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<AppSettings> watchSettings() async* {
    yield settings;
    await for (final _ in _changes.stream) {
      yield settings;
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings, DateTime updatedAt) async {
    this.settings = settings;
    saves++;
    _changes.add(null);
  }
}
