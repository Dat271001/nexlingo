import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeCubit', () {
    for (final saved in <String?>[null, 'invalid']) {
      test('defaults to light before and after loading $saved', () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          if (saved != null) 'settings.theme_mode': saved,
        });
        final storage = ThemeModeStorage(await SharedPreferences.getInstance());
        final cubit = ThemeCubit(storage);
        addTearDown(cubit.close);
        expect(cubit.state.themeMode, ThemeMode.light);
        await cubit.load();
        expect(cubit.state.themeMode, ThemeMode.light);
      });
    }
    for (final mode in ThemeMode.values) {
      test('preserves explicitly selected ${mode.name} on restart', () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final storage = ThemeModeStorage(await SharedPreferences.getInstance());
        final cubit = ThemeCubit(storage);
        addTearDown(cubit.close);
        await cubit.setThemeMode(mode);
        final restored = ThemeCubit(storage);
        addTearDown(restored.close);
        await restored.load();
        expect(restored.state.themeMode, mode);
      });
    }
    test('loads persisted theme mode and updates immediately', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'settings.theme_mode': 'dark',
      });
      final storage = ThemeModeStorage(await SharedPreferences.getInstance());
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      await cubit.load();
      expect(cubit.state.themeMode, ThemeMode.dark);

      await cubit.setThemeMode(ThemeMode.light);
      expect(cubit.state.themeMode, ThemeMode.light);
      expect(await storage.readThemeMode(), ThemeMode.light);
    });
  });
}
