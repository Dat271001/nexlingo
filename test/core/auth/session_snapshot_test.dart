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
    final original = _tokens(_snapshot('42', completed: false));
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

  test('legacy route hints require fresh aggregate metadata', () {
    final json = _snapshot('42', completed: false).toJson()
      ..remove('authContractVersion')
      ..['nextStep'] = 'SETTINGS';
    final restored = SessionSnapshot.fromJson(json)!;
    expect(restored.hasOnboardingStatus, false);
    expect(restored.toJson().containsKey('nextStep'), false);
  });

  test('explicit null from refresh replaces incomplete aggregate', () async {
    final manager = TokenManager(FakeTokenStorage());
    await manager.establishSession(_tokens(_snapshot('42', completed: false)));
    await manager.writeTokenPairFromRefresh(
      _tokens(_snapshot('42')),
      expectedRevision: manager.sessionRevision,
    );
    expect(manager.currentTokenPair?.snapshot?.hasOnboardingStatus, true);
    expect(manager.currentTokenPair?.snapshot?.onboardingCompleted, isNull);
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
      final old = _snapshot('42', completed: false);
      await manager.establishSession(_tokens(old));
      await manager.writeTokenPairFromRefresh(
        _tokens(_snapshot('42', authoritative: false)),
        expectedRevision: manager.sessionRevision,
      );
      expect(manager.currentTokenPair?.snapshot?.onboardingCompleted, false);
      expect(manager.currentTokenPair?.snapshot?.updatedAt, old.updatedAt);
    },
  );

  test(
    'refresh routing updates only from returned authoritative fields',
    () async {
      final manager = TokenManager(FakeTokenStorage());
      await manager.establishSession(
        _tokens(_snapshot('42', completed: false)),
      );
      final fresh = _snapshot('42', completed: true);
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
      pending.complete(_tokens(_snapshot('42', completed: true)));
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

SessionSnapshot _snapshot(
  String id, {
  bool? completed,
  bool authoritative = true,
}) => SessionSnapshot(
  userId: id,
  fullName: 'Test Learner',
  email: 'test@example.test',
  role: 'LEARNER',
  provider: 'LOCAL',
  avatarUrl: 'https://example.test/avatar.png',
  hasOnboardingStatus: authoritative,
  onboardingCompleted: completed,
  updatedAt: DateTime.now().toUtc(),
);
