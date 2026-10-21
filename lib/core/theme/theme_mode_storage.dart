import 'package:flutter/material.dart';
import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class ThemeModeStorage {
  const ThemeModeStorage(this._preferences);

  final SharedPreferences _preferences;

  Future<ThemeMode> readThemeMode() async {
    final value = _preferences.getString(StorageKeys.themeMode);
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> writeThemeMode(ThemeMode themeMode) {
    return _preferences.setString(StorageKeys.themeMode, themeMode.name);
  }
}
