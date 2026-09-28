import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';

import '../../helpers/fakes/fake_token_storage.dart';

void main() {
  test('secure envelope roundtrips identity and routing together', () {
    final original = _tokens(_snapshot('42', step: 'SETTINGS'));
    final restored = TokenPair.fromJson(
      jsonDecode(jsonEncode(original.toJson())) as Map<String, Object?>,
    );
    expect(restored.snapshot?.toJson(), original.snapshot?.toJson());
    expect(restored.accessToken, original.accessToken);
    expect(restored.snapshot?.role, 'LEARNER');
    expect(restored.snapshot?.avatarUrl, 'https://example.test/avatar.png');
    expect(
      TokenPair.fromJson({
        'accessToken': 'legacy',
        'refreshToken': 'legacy',
      }).snapshot,
      isNull,
    );
  });

  test('corrupt identity metadata is not trusted as a local identity', () {
    for (final metadata in <Object?>[
      null,
      'bad',
      {},
      {'userId': ''},
      {..._snapshot('42').toJson(), 'updatedAt': 'bad'},
      {..._snapshot('42').toJson(), 'onboardingCompleted': 'true'},
    ]) {
      expect(SessionSnapshot.fromJson(metadata), isNull);
    }
  });

  test(
    'refresh without routing keeps the original route and timestamp',
    () async {
      final manager = TokenManager(FakeTokenStorage());
      final old = _snapshot('42', step: 'SETTINGS');
      await manager.establishSession(_tokens(old));
      await manager.writeTokenPairFromRefresh(
        _tokens(_snapshot('42')),
        expectedRevision: manager.sessionRevision,
      );
      expect(manager.currentTokenPair?.snapshot?.nextStep, 'SETTINGS');
      expect(manager.currentTokenPair?.snapshot?.updatedAt, old.updatedAt);
    },
  );

  test(
    'refresh routing updates only from returned authoritative fields',
    () async {
      final manager = TokenManager(FakeTokenStorage());
      await manager.establishSession(
        _tokens(_snapshot('42', step: 'SETTINGS')),
      );
      final fresh = _snapshot('42', step: 'COMPLETED', completed: true);
      await manager.writeTokenPairFromRefresh(
        _tokens(fresh),
        expectedRevision: manager.sessionRevision,
      );
      expect(manager.currentTokenPair?.snapshot, same(fresh));
      expect(
        await manager.writeTokenPairFromRefresh(
          _tokens(_snapshot('99')),
          expectedRevision: manager.sessionRevision,
        ),
        false,
      );
      expect(manager.currentTokenPair?.snapshot?.userId, '42');
    },
  );

  test(
    'account switch cannot join or store a previous account refresh',
    () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);
      await manager.establishSession(_tokens(_snapshot('42')));
      final pending = Completer<TokenPair>();
      var calls = 0;
      final coordinator = TokenRefreshCoordinator(
        tokenManager: manager,
        sessionExpirationNotifier: SessionExpirationNotifier(),
        refresh: (_) async =>
            ++calls == 1 ? pending.future : _tokens(_snapshot('99')),
      );
      final oldRefresh = coordinator.refreshOnce();
      final oldFailure = expectLater(
        oldRefresh,
        throwsA(isA<StaleSessionRefreshException>()),
      );
      await manager.establishSession(_tokens(_snapshot('99')));
      await coordinator.refreshOnce();
      expect(calls, 2);
      pending.complete(_tokens(_snapshot('42', step: 'COMPLETED')));
      await oldFailure;
      expect(storage.tokenPair?.snapshot?.userId, '99');
    },
  );
}

TokenPair _tokens(SessionSnapshot snapshot) => TokenPair(
  accessToken: 'test-access',
  refreshToken: 'test-refresh',
  snapshot: snapshot,
);

SessionSnapshot _snapshot(String id, {String? step, bool? completed}) =>
    SessionSnapshot(
      userId: id,
      fullName: 'Test Learner',
      email: 'test@example.test',
      role: 'LEARNER',
      provider: 'LOCAL',
      avatarUrl: 'https://example.test/avatar.png',
      nextStep: step,
      onboardingCompleted: completed,
      updatedAt: DateTime.now().toUtc(),
    );
