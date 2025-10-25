import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Enum to represent the possible theme types for the app.
enum ThemeType { light, dark, system }

/// State class for managing the app's theme.
class ThemeState extends Equatable {
  final ThemeType themeType;

  const ThemeState({this.themeType = ThemeType.system});

  /// Indicates whether the current theme is dark mode.
  bool get isDarkMode => themeType == ThemeType.dark;

  /// Maps the theme type to a Flutter [ThemeMode].
  ThemeMode get themeMode {
    switch (themeType) {
      case ThemeType.light:
        return ThemeMode.light;
      case ThemeType.dark:
        return ThemeMode.dark;
      case ThemeType.system:
        return ThemeMode.system;
    }
  }

  @override
  List<Object?> get props => [themeType];

  /// Creates a copy of the state with an optional new [themeType].
  ThemeState copyWith({ThemeType? themeType}) {
    return ThemeState(themeType: themeType ?? this.themeType);
  }
}
