import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/local/settings_local_datasource.dart';
import '../models/settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource localDataSource;

  SettingsRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<SettingsEntity> getSettings() async {
    try {
      final settings = await localDataSource.getSettings();
      return settings;
    } catch (e) {
      throw Exception('Failed to load settings: ${e.toString()}');
    }
  }

  @override
  Future<bool> updateSettings(SettingsEntity settings) async {
    try {
      final settingsModel = SettingsModel.fromEntity(settings);
      return await localDataSource.saveSettings(settingsModel);
    } catch (e) {
      throw Exception('Failed to save settings: ${e.toString()}');
    }
  }
}