import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/review_recovery_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'recovery stores only identity, isolated by account and known word',
    () async {
      SharedPreferences.setMockInitialValues({});
      final due = PreferencesReviewRecoveryStore('account/one');
      final known = PreferencesReviewRecoveryStore(
        'account/one',
        knownWordId: 5,
      );
      final another = PreferencesReviewRecoveryStore('account/two');
      await due.write(41);
      await known.write(42);
      expect(await another.read(), isNull);
      expect(await PreferencesReviewRecoveryStore('account/one').read(), 41);
      expect(await known.read(), 42);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys().length, 2);
      expect(prefs.getKeys().map(prefs.get), everyElement(isA<int>()));
      await due.write(null);
      expect(await due.read(), isNull);
      expect(await known.read(), 42);
    },
  );
}
