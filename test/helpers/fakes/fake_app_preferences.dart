import 'package:nexlingo/core/preferences/app_preferences.dart';

final class FakeAppPreferences implements AppPreferences {
  FakeAppPreferences({bool hasSeenAppIntro = true})
    : _hasSeenAppIntro = hasSeenAppIntro;

  bool _hasSeenAppIntro;

  @override
  Future<bool> hasSeenAppIntro() async => _hasSeenAppIntro;

  @override
  Future<void> markAppIntroSeen() async {
    _hasSeenAppIntro = true;
  }
}
