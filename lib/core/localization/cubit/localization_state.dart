import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Represents the state of the application's localization, holding the current locale.
class LocalizationState extends Equatable {
  /// The current locale of the application, defaults to English ('en').
  final Locale locale;

  const LocalizationState({this.locale = const Locale('en')});

  /// Properties used for equality comparison.
  @override
  List<Object?> get props => [locale];

  /// Creates a new instance of [LocalizationState] with updated values, preserving
  /// existing values if not provided.
  LocalizationState copyWith({Locale? locale}) {
    return LocalizationState(locale: locale ?? this.locale);
  }
}