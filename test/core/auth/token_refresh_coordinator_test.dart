import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';

import '../../helpers/fakes/fake_token_storage.dart';

void main() {
  group('TokenRefreshCoordinator', () {
    test('runs exactly one refresh for simultaneous callers', () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);
      await manager.writeTokenPair(
        const TokenPair(accessToken: 'old-access', refreshToken: 'old-refresh'),
      );
      var refreshCount = 0;
      String? receivedRefreshToken;
      final coordinator = TokenRefreshCoordinator(
        tokenManager: manager,
        sessionExpirationNotifier: SessionExpirationNotifier(),
        refresh: (refreshToken) async {
          refreshCount += 1;
          receivedRefreshToken = refreshToken;
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return const TokenPair(
            accessToken: 'new-access',
            refreshToken: 'new-refresh',
          );
        },
      );

      final results = await Future.wait(
        List.generate(10, (_) => coordinator.refreshOnce()),
      );

      expect(refreshCount, 1);
      expect(receivedRefreshToken, 'old-refresh');
      expect(results.map((token) => token.accessToken).toSet(), {'new-access'});
      expect(
        manager.currentTokenPair,
        const TokenPair(accessToken: 'new-access', refreshToken: 'new-refresh'),
      );
      expect(
        storage.tokenPair,
        const TokenPair(accessToken: 'new-access', refreshToken: 'new-refresh'),
      );
      expect(storage.writeCount, 2);
    });

    test(
      'rejected refresh credentials clear tokens and emit expiration once',
      () async {
        final storage = FakeTokenStorage();
        final manager = TokenManager(storage);
        await manager.writeTokenPair(
          const TokenPair(
            accessToken: 'old-access',
            refreshToken: 'old-refresh',
          ),
        );
        final notifier = SessionExpirationNotifier();
        var emissions = 0;
        final subscription = notifier.stream.listen((_) => emissions += 1);
        final coordinator = TokenRefreshCoordinator(
          tokenManager: manager,
          sessionExpirationNotifier: notifier,
          refresh: (_) => throw DioException(
            requestOptions: RequestOptions(),
            response: Response<dynamic>(
              requestOptions: RequestOptions(),
              statusCode: 401,
            ),
          ),
        );

        final calls = List.generate(5, (_) => coordinator.refreshOnce());
        final errors = await Future.wait(
          calls.map((call) async {
            try {
              await call;
              return false;
            } catch (_) {
              return true;
            }
          }),
        );

        expect(errors.every((failed) => failed), isTrue);
        expect(manager.currentTokenPair, isNull);
        expect(storage.clearCount, 1);
        expect(emissions, 1);
        await subscription.cancel();
      },
    );

    test(
      'logout during refresh does not persist completed refresh result',
      () async {
        final storage = FakeTokenStorage();
        final manager = TokenManager(storage);
        await manager.writeTokenPair(
          const TokenPair(
            accessToken: 'old-access',
            refreshToken: 'old-refresh',
          ),
        );
        final completer = Completer<TokenPair>();
        final coordinator = TokenRefreshCoordinator(
          tokenManager: manager,
          sessionExpirationNotifier: SessionExpirationNotifier(),
          refresh: (_) => completer.future,
        );

        final refreshFuture = coordinator.refreshOnce();
        await manager.clear();
        completer.complete(
          const TokenPair(
            accessToken: 'late-access',
            refreshToken: 'late-refresh',
          ),
        );

        await expectLater(
          refreshFuture,
          throwsA(isA<StaleSessionRefreshException>()),
        );
        expect(manager.currentTokenPair, isNull);
        expect(storage.tokenPair, isNull);
      },
    );
  });

  for (final error in <Object>[
    TimeoutException('offline'),
    DioException(
      requestOptions: RequestOptions(),
      type: DioExceptionType.connectionTimeout,
    ),
    DioException(
      requestOptions: RequestOptions(),
      response: Response<dynamic>(
        requestOptions: RequestOptions(),
        statusCode: 500,
      ),
    ),
    StateError('malformed refresh response'),
  ]) {
    test(
      'temporary refresh failure retains credentials: ${error.runtimeType}',
      () async {
        final storage = FakeTokenStorage();
        final manager = TokenManager(storage);
        const tokens = TokenPair(
          accessToken: 'test-access',
          refreshToken: 'test-refresh',
        );
        await manager.writeTokenPair(tokens);
        final notifier = SessionExpirationNotifier();
        var expired = false;
        final subscription = notifier.stream.listen((_) => expired = true);
        final coordinator = TokenRefreshCoordinator(
          tokenManager: manager,
          sessionExpirationNotifier: notifier,
          refresh: (_) async => throw error,
        );
        await expectLater(coordinator.refreshOnce(), throwsA(same(error)));
        expect(manager.currentTokenPair, tokens);
        expect(storage.clearCount, 0);
        expect(expired, isFalse);
        await subscription.cancel();
      },
    );
  }

  test(
    'late credential rejection cleanup cannot expire a newer login',
    () async {
      final storage = FakeTokenStorage()..clearDelay = Completer<void>();
      final manager = TokenManager(storage);
      await manager.establishSession(
        const TokenPair(accessToken: 'a', refreshToken: 'a'),
      );
      final notifier = SessionExpirationNotifier();
      var expired = false;
      final subscription = notifier.stream.listen((_) => expired = true);
      final coordinator = TokenRefreshCoordinator(
        tokenManager: manager,
        sessionExpirationNotifier: notifier,
        refresh: (_) async => throw DioException(
          requestOptions: RequestOptions(),
          response: Response<dynamic>(
            requestOptions: RequestOptions(),
            statusCode: 401,
          ),
        ),
      );
      final rejected = expectLater(
        coordinator.refreshOnce(),
        throwsA(isA<DioException>()),
      );
      await storage.clearStarted;
      final login = manager.establishSession(
        const TokenPair(accessToken: 'b', refreshToken: 'b'),
      );
      storage.clearDelay!.complete();
      await rejected;
      await login;
      expect(manager.accessToken, 'b');
      expect(expired, false);
      await subscription.cancel();
    },
  );
}
