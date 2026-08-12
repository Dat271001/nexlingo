import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LocaleCubit', () {
    test('loads persisted locale and can switch back to system', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'settings.locale_code': 'vi',
      });
      final storage = LocaleStorage(await SharedPreferences.getInstance());
      final cubit = LocaleCubit(storage);

      await cubit.load();
      expect(cubit.state.locale?.languageCode, 'vi');

      await cubit.useSystemLocale();
      expect(cubit.state.locale, isNull);
      expect(await storage.readLocaleCode(), isNull);
    });
  });
}
