import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class AppPreferences {
  Future<bool> hasSeenAppIntro();

  Future<void> markAppIntroSeen();
}

final class SharedPreferencesAppPreferences implements AppPreferences {
  const SharedPreferencesAppPreferences(this._preferences);

  final SharedPreferences _preferences;

  @override
  Future<bool> hasSeenAppIntro() async {
    return _preferences.getBool(StorageKeys.hasSeenAppIntro) ?? false;
  }

  @override
  Future<void> markAppIntroSeen() {
    return _preferences.setBool(StorageKeys.hasSeenAppIntro, true);
  }
}
