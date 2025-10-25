import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/settings_model.dart';

abstract class SettingsLocalDataSource {
  Future<SettingsModel> getSettings();

  Future<bool> saveSettings(SettingsModel settings);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final SharedPreferences sharedPreferences;

  SettingsLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<SettingsModel> getSettings() async {
    final jsonString = sharedPreferences.getString('app_settings');
    if (jsonString != null) {
      return SettingsModel.fromJson(json.decode(jsonString));
    } else {
      return const SettingsModel();
    }
  }

  @override
  Future<bool> saveSettings(SettingsModel settings) async {
    return await sharedPreferences.setString(
      'app_settings',
      json.encode(settings.toJson()),
    );
  }
}