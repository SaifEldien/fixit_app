import 'dart:convert';

import 'package:fixit_app/data/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionStore {
  SessionStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kToken = 'fixit_token';
  static const _kUser = 'fixit_user';
  static const _kOnboarding = 'fixit_onboarding_done';
  static const _kThemeMode = 'fixit_theme_mode';
  static const _kLocale = 'fixit_locale';

  Future<String?> readToken() async => _prefs.getString(_kToken);

  Future<void> writeToken(String? token) async {
    if (token == null || token.isEmpty) {
      await _prefs.remove(_kToken);
    } else {
      await _prefs.setString(_kToken, token);
    }
  }

  Future<UserModel?> readUser() async {
    final raw = _prefs.getString(_kUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeUser(UserModel? user) async {
    if (user == null) {
      await _prefs.remove(_kUser);
    } else {
      await _prefs.setString(_kUser, jsonEncode(user.toJson()));
    }
  }

  Future<void> clearSession() async {
    await _prefs.remove(_kToken);
    await _prefs.remove(_kUser);
  }

  bool get onboardingDone => _prefs.getBool(_kOnboarding) ?? false;

  Future<void> setOnboardingDone(bool v) => _prefs.setBool(_kOnboarding, v);

  ThemeMode get themeMode {
    final i = _prefs.getInt(_kThemeMode);
    if (i == null || i < 0 || i >= ThemeMode.values.length) {
      return ThemeMode.system;
    }
    return ThemeMode.values[i];
  }

  Future<void> setThemeMode(ThemeMode mode) => _prefs.setInt(_kThemeMode, mode.index);

  Locale? get preferredLocale {
    final code = _prefs.getString(_kLocale);
    if (code == null || code.isEmpty || code == 'system') return null;
    if (code.startsWith('ar')) return const Locale('ar');
    return const Locale('en');
  }

  Future<void> setLocalePreference(String code) async {
    if (code == 'system') {
      await _prefs.remove(_kLocale);
    } else {
      await _prefs.setString(_kLocale, code);
    }
  }
}

