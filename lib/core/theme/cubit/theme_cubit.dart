import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_theme.dart';
import 'theme_state.dart';

/// A Cubit for managing the app's theme state and persistence.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ThemeState()) {
    _initTheme();
  }

  /// Initializes the theme from saved preferences.
  Future<void> _initTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString('app_theme');

      if (savedTheme != null) {
        switch (savedTheme) {
          case 'light':
            emit(state.copyWith(themeType: ThemeType.light));
            break;
          case 'dark':
            emit(state.copyWith(themeType: ThemeType.dark));
            break;
          case 'system':
            emit(state.copyWith(themeType: ThemeType.system));
            break;
        }
      }
    } catch (e) {
      // Handle error silently, keep default theme
    }
  }

  /// Changes the theme and persists it to SharedPreferences.
  Future<void> changeTheme(ThemeType themeType) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_theme', themeType.toString().split('.').last);
      emit(state.copyWith(themeType: themeType));
    } catch (e) {
      // Handle error silently, keep current theme
    }
  }

  /// Toggles between light and dark themes.
  Future<void> toggleTheme() async {
    final newTheme = state.isDarkMode ? ThemeType.light : ThemeType.dark;
    await changeTheme(newTheme);
  }

  /// Returns the light theme data.
  ThemeData get lightTheme => AppTheme.lightTheme;

  /// Returns the dark theme data.
  ThemeData get darkTheme => AppTheme.darkTheme;
}
