import 'package:flutter/material.dart';

@immutable
class AppSettingsState {
  const AppSettingsState({this.locale, this.themeMode = ThemeMode.system});

  /// Null follows the device language.
  final Locale? locale;
  final ThemeMode themeMode;

  AppSettingsState copyWith({Locale? locale, ThemeMode? themeMode}) {
    return AppSettingsState(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}
