import 'package:equatable/equatable.dart';
import 'package:fixit_app/data/local/session_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppSettingsState extends Equatable {
  const AppSettingsState({
    required this.themeMode,
    required this.locale,
  });

  final ThemeMode themeMode;
  final Locale? locale;

  @override
  List<Object?> get props => [themeMode, locale];
}

class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._store)
      : super(
          AppSettingsState(
            themeMode: _store.themeMode,
            locale: _store.preferredLocale,
          ),
        );

  final SessionStore _store;

  Future<void> setThemeMode(ThemeMode mode) async {
    await _store.setThemeMode(mode);
    emit(AppSettingsState(themeMode: mode, locale: state.locale));
  }

  Future<void> setLanguageCode(String code) async {
    await _store.setLocalePreference(code);
    emit(AppSettingsState(themeMode: state.themeMode, locale: _store.preferredLocale));
  }
}

