import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeCubit', () {
    test('loads persisted theme mode and updates immediately', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'settings.theme_mode': 'dark',
      });
      final storage = ThemeModeStorage(await SharedPreferences.getInstance());
      final cubit = ThemeCubit(storage);

      await cubit.load();
      expect(cubit.state.themeMode, ThemeMode.dark);

      await cubit.setThemeMode(ThemeMode.light);
      expect(cubit.state.themeMode, ThemeMode.light);
      expect(await storage.readThemeMode(), ThemeMode.light);
    });
  });
}
