import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/core/theme/theme_state.dart';

final class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._storage)
    : super(const ThemeState(themeMode: ThemeMode.system));

  final ThemeModeStorage _storage;

  Future<void> load() async {
    emit(ThemeState(themeMode: await _storage.readThemeMode()));
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    emit(ThemeState(themeMode: themeMode));
    await _storage.writeThemeMode(themeMode);
  }
}
