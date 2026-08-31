import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SharedPreferencesAccountSetupCache', () {
    test('missing account setup cache reads as null', () async {
      final (:cache, :preferences) = await _fixture();
      final accountKey = AccountSetupCache.accountKeyFor(
        DemoAuthenticatedUsers.learner,
      );

      expect(accountKey, isNotNull);
      expect(await cache.read(accountKey!), isNull);
      expect(preferences.getKeys(), isEmpty);
    });

    test('complete cache is account-scoped by authenticated user id', () async {
      final (:cache, :preferences) = await _fixture();
      final accountKey = AccountSetupCache.accountKeyFor(
        DemoAuthenticatedUsers.learner,
      );
      final snapshot = _completeSnapshot(acknowledged: true);

      await cache.write(accountKey!, snapshot);

      final cached = await cache.read(accountKey);
      expect(cached?.backendOnboardingCompleted, true);
      expect(cached?.placementCompleted, true);
      expect(cached?.goalCompleted, true);
      expect(cached?.settingsCompleted, true);
      expect(cached?.completionAcknowledged, true);
      expect(cached?.isHomeFastPathEligible, true);
      expect(preferences.getKeys(), contains(_storageKey(accountKey)));
      expect(preferences.getKeys().join('|'), isNot(contains('@')));
      expect(preferences.getKeys().join('|'), isNot(contains('demo@nexlingo')));
    });

    test(
      'cache for one account is never returned for another account',
      () async {
        final (:cache, preferences: _) = await _fixture();
        final first = AccountSetupCache.accountKeyFor(
          const AuthenticatedUser(
            id: 'user-1',
            fullName: 'One',
            email: 'one@example.test',
          ),
        );
        final second = AccountSetupCache.accountKeyFor(
          const AuthenticatedUser(
            id: 'user-2',
            fullName: 'Two',
            email: 'two@example.test',
          ),
        );

        await cache.write(first!, _completeSnapshot(acknowledged: true));

        expect(await cache.read(first), isNotNull);
        expect(await cache.read(second!), isNull);
      },
    );

    test(
      'incomplete cache is retained as evidence but is not a complete fast path',
      () async {
        final (:cache, preferences: _) = await _fixture();
        final accountKey = AccountSetupCache.accountKeyFor(
          DemoAuthenticatedUsers.learner,
        );
        final snapshot = AccountSetupSnapshot(
          backendOnboardingCompleted: false,
          placementCompleted: true,
          goalCompleted: false,
          settingsCompleted: false,
          completionAcknowledged: true,
          cachedAt: DateTime.utc(2026, 8, 30),
        );

        await cache.write(accountKey!, snapshot);

        final cached = await cache.read(accountKey);
        expect(cached?.placementCompleted, true);
        expect(cached?.goalCompleted, false);
        expect(cached?.isHomeFastPathEligible, false);
      },
    );

    test(
      'empty authenticated user id disables cache key instead of using raw email',
      () {
        const user = AuthenticatedUser(
          id: '  ',
          fullName: 'Learner',
          email: 'learner@example.test',
        );

        expect(AccountSetupCache.accountKeyFor(user), isNull);
      },
    );

    test(
      'completion acknowledgement never fabricates backend completion fields',
      () async {
        final (:cache, preferences: _) = await _fixture();
        final accountKey = AccountSetupCache.accountKeyFor(
          DemoAuthenticatedUsers.learner,
        )!;
        await cache.write(
          accountKey,
          AccountSetupSnapshot(
            backendOnboardingCompleted: false,
            placementCompleted: true,
            goalCompleted: true,
            settingsCompleted: true,
            completionAcknowledged: false,
            cachedAt: DateTime.utc(2026, 8, 30),
          ),
        );

        await cache.markCompletionAcknowledged(accountKey);

        final cached = await cache.read(accountKey);
        expect(cached?.backendOnboardingCompleted, false);
        expect(cached?.placementCompleted, true);
        expect(cached?.goalCompleted, true);
        expect(cached?.settingsCompleted, true);
        expect(cached?.completionAcknowledged, false);
      },
    );

    test('cache stores no token or auth header keys', () async {
      final (:cache, :preferences) = await _fixture();
      final accountKey = AccountSetupCache.accountKeyFor(
        DemoAuthenticatedUsers.learner,
      )!;

      await cache.write(accountKey, _completeSnapshot(acknowledged: true));

      final keys = preferences.getKeys();
      expect(keys, isNot(contains(StorageKeys.tokenPair)));
      expect(keys.join('|').toLowerCase(), isNot(contains('authorization')));
      final persisted = preferences.getString(_storageKey(accountKey));
      expect(
        jsonDecode(persisted!) as Map<String, Object?>,
        contains('cachedAt'),
      );
    });
  });
}

Future<
  ({SharedPreferencesAccountSetupCache cache, SharedPreferences preferences})
>
_fixture() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  return (
    cache: SharedPreferencesAccountSetupCache(preferences),
    preferences: preferences,
  );
}

AccountSetupSnapshot _completeSnapshot({required bool acknowledged}) {
  return AccountSetupSnapshot(
    backendOnboardingCompleted: true,
    placementCompleted: true,
    goalCompleted: true,
    settingsCompleted: true,
    completionAcknowledged: acknowledged,
    cachedAt: DateTime.utc(2026, 8, 30),
  );
}

String _storageKey(String accountKey) {
  return '${StorageKeys.accountSetupCachePrefix}$accountKey';
}
