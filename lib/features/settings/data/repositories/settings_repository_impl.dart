import '../../../../core/database/database_errors.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';
import '../models/settings_mapper.dart';

/// Drift-backed [SettingsRepository].
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._dataSource);

  final SettingsLocalDataSource _dataSource;

  @override
  Stream<AppSettings> watchSettings() => guardDatabaseStream(
    _dataSource.watchAll().map(SettingsMapper.fromRows),
    message: 'Could not load the settings.',
    code: 'settings.loadFailed',
  );

  @override
  Future<void> saveSettings(AppSettings settings, DateTime updatedAt) =>
      guardDatabase(
        () => _dataSource.upsertAll(SettingsMapper.toRows(settings, updatedAt)),
        message: 'Could not save the settings.',
        code: 'settings.saveFailed',
      );
}
