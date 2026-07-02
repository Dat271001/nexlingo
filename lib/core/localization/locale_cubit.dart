import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/locale_state.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';

final class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._storage) : super(const LocaleState(locale: null));

  final LocaleStorage _storage;

  Future<void> load() async {
    final languageCode = await _storage.readLocaleCode();
    emit(
      LocaleState(locale: languageCode == null ? null : Locale(languageCode)),
    );
  }

  Future<void> setLocale(Locale locale) async {
    emit(LocaleState(locale: locale));
    await _storage.writeLocaleCode(locale.languageCode);
  }

  Future<void> useSystemLocale() async {
    emit(const LocaleState(locale: null));
    await _storage.clearLocaleCode();
  }
}
