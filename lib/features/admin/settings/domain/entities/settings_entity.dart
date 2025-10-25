import 'package:equatable/equatable.dart';

class SettingsEntity extends Equatable {
  final String language;
  final String theme;
  final String appVersion;
  final bool notificationsEnabled;

  const SettingsEntity({
    this.language = 'en',
    this.theme = 'system',
    this.appVersion = '1.0.0',
    this.notificationsEnabled = true,
  });

  @override
  List<Object?> get props => [language, theme, appVersion, notificationsEnabled];

  SettingsEntity copyWith({
    String? language,
    String? theme,
    String? appVersion,
    bool? notificationsEnabled,
  }) {
    return SettingsEntity(
      language: language ?? this.language,
      theme: theme ?? this.theme,
      appVersion: appVersion ?? this.appVersion,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}