import '../entities/settings_entity.dart';
import '../repositories/settings_repository.dart';

class SettingsUseCases {
  final SettingsRepository repository;

  SettingsUseCases(this.repository);

  Future<SettingsEntity> getSettings() async {
    return await repository.getSettings();
  }

  Future<bool> updateSettings(SettingsEntity settings) async {
    return await repository.updateSettings(settings);
  }
}