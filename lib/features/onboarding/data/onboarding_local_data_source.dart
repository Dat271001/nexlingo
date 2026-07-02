import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class OnboardingLocalDataSource {
  Future<bool> isOnboardingCompleted();

  Future<void> setOnboardingCompleted();

  Future<void> resetOnboardingCompleted();
}

final class SharedPreferencesOnboardingLocalDataSource
    implements OnboardingLocalDataSource {
  const SharedPreferencesOnboardingLocalDataSource(this._preferences);

  final SharedPreferences _preferences;

  @override
  Future<bool> isOnboardingCompleted() async {
    return _preferences.getBool(StorageKeys.onboardingCompleted) ?? false;
  }

  @override
  Future<void> resetOnboardingCompleted() async {
    await _preferences.remove(StorageKeys.onboardingCompleted);

  }

  @override
  Future<void> setOnboardingCompleted() async {
    await _preferences.setBool(StorageKeys.onboardingCompleted, true);
  }
}
