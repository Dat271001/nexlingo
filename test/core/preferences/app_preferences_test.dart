import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:nexlingo/core/preferences/app_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SharedPreferencesAppPreferences', () {
    test('treats missing hasSeenAppIntro as false', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = SharedPreferencesAppPreferences(
        await SharedPreferences.getInstance(),
      );

      expect(await preferences.hasSeenAppIntro(), false);
    });

    test(
      'persists App Intro completion without token or backend onboarding keys',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final raw = await SharedPreferences.getInstance();
        final preferences = SharedPreferencesAppPreferences(raw);

        await preferences.markAppIntroSeen();

        expect(await preferences.hasSeenAppIntro(), true);
        expect(raw.getBool(StorageKeys.hasSeenAppIntro), true);
        expect(raw.containsKey(StorageKeys.tokenPair), false);
        expect(raw.containsKey('onboarding.completed'), false);
        expect(raw.containsKey('placementTestCompleted'), false);
      },
    );
  });
}
