import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_settings_state.dart';
import 'app_settings_storage.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._storage) : super(const AppSettingsState());

  final AppSettingsStorage _storage;

  Future<void> load() async => emit(await _storage.load());

  void setLocale(Locale locale) {
    emit(state.copyWith(locale: locale));
    _storage.saveLocale(locale);
  }

  void toggleDarkMode(bool enabled) {
    final mode = enabled ? ThemeMode.dark : ThemeMode.light;
    emit(state.copyWith(themeMode: mode));
    _storage.saveThemeMode(mode);
  }
}
