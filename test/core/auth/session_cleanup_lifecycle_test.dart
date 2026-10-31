import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';

import '../../helpers/fakes/fake_token_storage.dart';

void main() {
  const a = TokenPair(accessToken: 'A', refreshToken: 'refresh-A');
  const b = TokenPair(accessToken: 'B', refreshToken: 'refresh-B');

  test(
    'cleanup failure remains observable but cannot preserve credentials',
    () async {
      final storage = FakeTokenStorage();
      final tokens = TokenManager(
        storage,
        onSessionCleared: () => throw StateError('cleanup'),
      );
      await tokens.establishSession(a);
      await expectLater(tokens.clear(), throwsStateError);
      expect(tokens.currentTokenPair, isNull);
      expect(await storage.readTokenPair(), isNull);
      expect(await tokens.restore(), isNull);
    },
  );

  test('expiry is delivered even when sensitive-data cleanup fails', () async {
    var failCleanup = false;
    final storage = FakeTokenStorage();
    final tokens = TokenManager(
      storage,
      onSessionEnding: (_) async {
        if (failCleanup) throw StateError('cleanup');
      },
    );
    await tokens.establishSession(a);
    failCleanup = true;
    final notifier = SessionExpirationNotifier();
    var notifications = 0;
    final subscription = notifier.stream.listen((_) => notifications++);
    final refresh = TokenRefreshCoordinator(
      tokenManager: tokens,
      sessionExpirationNotifier: notifier,
      refresh: (_) async {
        final options = RequestOptions();
        throw DioException(
          requestOptions: options,
          response: Response<void>(requestOptions: options, statusCode: 401),
        );
      },
    );
    await expectLater(refresh.refreshOnce(), throwsStateError);
    expect(notifications, 1);
    expect(tokens.currentTokenPair, isNull);
    expect(await storage.readTokenPair(), isNull);
    await subscription.cancel();
    await notifier.dispose();
  });

  test(
    'replacement cleanup and late callbacks cannot write over a newer login',
    () async {
      final gate = Completer<void>();
      final entered = Completer<void>();
      var block = false;
      final tokens = TokenManager(
        FakeTokenStorage(),
        onSessionEnding: (_) async {
          if (block && !entered.isCompleted) {
            entered.complete();
            await gate.future;
          }
        },
      );
      await tokens.establishSession(a);
      block = true;
      final first = tokens.establishSession(a);
      await entered.future;
      final second = tokens.establishSession(b);
      gate.complete();
      await first;
      await second;
      expect(tokens.accessToken, 'B');
    },
  );
}
