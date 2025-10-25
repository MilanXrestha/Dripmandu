import '../../domain/entities/settings_entity.dart';

class SettingsModel extends SettingsEntity {
  const SettingsModel({
    super.language,
    super.theme,
    super.appVersion,
    super.notificationsEnabled,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      language: json['language'] ?? 'en',
      theme: json['theme'] ?? 'system',
      appVersion: json['app_version'] ?? '1.0.0',
      notificationsEnabled: json['notifications_enabled'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'language': language,
      'theme': theme,
      'app_version': appVersion,
      'notifications_enabled': notificationsEnabled,
    };
  }

  factory SettingsModel.fromEntity(SettingsEntity entity) {
    return SettingsModel(
      language: entity.language,
      theme: entity.theme,
      appVersion: entity.appVersion,
      notificationsEnabled: entity.notificationsEnabled,
    );
  }
}