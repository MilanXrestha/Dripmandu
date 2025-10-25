import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'localization_state.dart';

/// Manages the application's locale state, handling initialization, changes, and persistence
/// of the selected language using SharedPreferences.
class LocalizationCubit extends Cubit<LocalizationState> {
  LocalizationCubit() : super(const LocalizationState()) {
    // Initialize locale from saved preferences during cubit creation.
    initializeLocale();
  }

  /// List of supported locales for the application.
  static const List<Locale> supportedLocales = [
    Locale('en'), // English
    Locale('ne'), // Nepali
  ];

  /// Changes the application locale and persists it to SharedPreferences.
  Future<void> changeLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_locale', locale.languageCode);
    emit(state.copyWith(locale: locale));
  }

  /// Initializes the locale by loading the saved language from SharedPreferences.
  Future<void> initializeLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString('app_locale');
    if (savedLocale != null) {
      emit(state.copyWith(locale: Locale(savedLocale)));
    }
  }

  /// Toggles between English and Nepali locales, updating the state and persisting the choice.
  /// Returns the new locale.
  Locale toggleLocale() {
    final currentLocale = state.locale;
    final newLocale = currentLocale.languageCode == 'en'
        ? const Locale('ne')
        : const Locale('en');
    changeLocale(newLocale);
    return newLocale;
  }
}