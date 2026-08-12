import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class LocaleStorage {
  const LocaleStorage(this._preferences);

  final SharedPreferences _preferences;

  Future<String?> readLocaleCode() async {
    return _preferences.getString(StorageKeys.localeCode);
  }

  Future<void> writeLocaleCode(String languageCode) {
    return _preferences.setString(StorageKeys.localeCode, languageCode);
  }

  Future<void> clearLocaleCode() {
    return _preferences.remove(StorageKeys.localeCode);
  }
}
