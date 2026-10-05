import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api_envelopes.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';

import '../../../../helpers/fakes/fake_token_storage.dart';

void main() {
  group('AuthenticationRepositoryImpl', () {
    test(
      'persists login tokens only after the remote session succeeds',
      () async {
        final storage = FakeTokenStorage();
        final remoteDataSource = _FakeAuthenticationRemoteDataSource();
        final cache = SwrCache();
        final repository = AuthenticationRepositoryImpl(
          remoteDataSource: remoteDataSource,
          tokenManager: TokenManager(storage),
          cache: cache,
        );

        final result = await repository.login(
          email: 'learner@example.test',
          password: 'ExistingPassword',
        );

        expect(result.isSuccess, isTrue);
        expect(
          storage.tokenPair,
          const TokenPair(
            accessToken: 'access-token-for-test',
            refreshToken: 'refresh-token-for-test',
          ),
        );
        expect(storage.writeCount, 1);
        expect(storage.tokenPair?.snapshot?.userId, '42');
        expect(remoteDataSource.meCallCount, 0);
        expect(cache.accountId, '42');
        expect(
          cache
              .get<AuthenticatedUser>(CacheKeys.profile, CachePolicies.profile)
              ?.data
              .id,
          '42',
        );
      },
    );

    test(
      'logout during login storage prevents reviving account cache',
      () async {
        final cache = SwrCache();
        final delay = Completer<void>();
        final storage = FakeTokenStorage()..writeDelay = delay;
        final manager = TokenManager(
          storage,
          onSessionCleared: cache.clearAccount,
        );
        final repository = AuthenticationRepositoryImpl(
          remoteDataSource: _FakeAuthenticationRemoteDataSource(),
          tokenManager: manager,
          cache: cache,
        );
        final login = repository.login(
          email: 'learner@example.test',
          password: 'ExistingPassword',
        );
        await storage.writeStarted;
        final logout = repository.logout();
        delay.complete();
        expect((await login).isFailure, isTrue);
        expect((await logout).isSuccess, isTrue);
        expect(cache.accountId, isNull);
        expect(manager.currentTokenPair, isNull);
      },
    );

    test(
      'returns a failure without authenticating when login storage fails',
      () async {
        final storage = FakeTokenStorage()
          ..writeFailure = StateError('secure storage failed');
        final tokenManager = TokenManager(storage);
        final repository = AuthenticationRepositoryImpl(
          remoteDataSource: _FakeAuthenticationRemoteDataSource(),
          tokenManager: tokenManager,
        );

        final result = await repository.login(
          email: 'learner@example.test',
          password: 'ExistingPassword',
        );

        expect(result.isFailure, isTrue);
        expect(tokenManager.currentTokenPair, isNull);
        expect(storage.tokenPair, isNull);
      },
    );

    test('returns void success after backend registration succeeds', () async {
      final remoteDataSource = _FakeAuthenticationRemoteDataSource();
      final repository = AuthenticationRepositoryImpl(
        remoteDataSource: remoteDataSource,
        tokenManager: TokenManager(FakeTokenStorage()),
      );

      final result = await repository.register(
        fullName: 'Test Learner',
        email: 'learner@example.test',
        password: 'Password1!',
      );

      expect(result.isSuccess, isTrue);
      expect(remoteDataSource.registerRequest?.phone, isNull);
    });

    test('maps a change password remote success to Result<void>', () async {
      final remoteDataSource = _FakeAuthenticationRemoteDataSource();
      final repository = AuthenticationRepositoryImpl(
        remoteDataSource: remoteDataSource,
        tokenManager: TokenManager(FakeTokenStorage()),
      );

      final result = await repository.changePassword(
        oldPassword: 'ExistingPassword',
        newPassword: 'Password2!',
        confirmPassword: 'Password2!',
      );

      expect(result.isSuccess, isTrue);
      expect(remoteDataSource.changePasswordRequest?.newPassword, 'Password2!');
    });

    test(
      'maps remote change password contract failures to parsing failures',
      () async {
        final remoteDataSource = _FakeAuthenticationRemoteDataSource()
          ..changePasswordError = const ApiResponseContractException(
            'Backend API response declared failure',
          );
        final repository = AuthenticationRepositoryImpl(
          remoteDataSource: remoteDataSource,
          tokenManager: TokenManager(FakeTokenStorage()),
        );

        final result = await repository.changePassword(
          oldPassword: 'ExistingPassword',
          newPassword: 'Password2!',
          confirmPassword: 'Password2!',
        );

        expect(result.isFailure, isTrue);
        expect(result.failureOrNull?.code, AppErrorCode.parsing);
      },
    );

    test(
      'restore returns unauthenticated without calling me when no token is stored',
      () async {
        final remoteDataSource = _FakeAuthenticationRemoteDataSource();
        final repository = AuthenticationRepositoryImpl(
          remoteDataSource: remoteDataSource,
          tokenManager: TokenManager(FakeTokenStorage()),
        );

        final result = await repository.restoreSession();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, isNull);
        expect(remoteDataSource.meCallCount, 0);
      },
    );

    test('restore uses securely bound identity without calling me', () async {
      final storage = FakeTokenStorage()
        ..tokenPair = TokenPair(
          accessToken: 'stored-access-token',
          refreshToken: 'stored-refresh-token',
          snapshot: _snapshot(),
        );
      final remoteDataSource = _FakeAuthenticationRemoteDataSource();
      final repository = AuthenticationRepositoryImpl(
        remoteDataSource: remoteDataSource,
        tokenManager: TokenManager(storage),
      );

      final result = await repository.restoreSession();

      expect(result.isSuccess, isTrue);
      expect(remoteDataSource.meCallCount, 0);
      expect(result.dataOrNull?.user.email, 'learner@example.test');
      expect(
        result.dataOrNull?.tokenPair,
        const TokenPair(
          accessToken: 'stored-access-token',
          refreshToken: 'stored-refresh-token',
        ),
      );
    });

    test(
      'legacy restore recovers identity through refresh, never me',
      () async {
        final storage = FakeTokenStorage()
          ..tokenPair = const TokenPair(
            accessToken: 'stored-access-token',
            refreshToken: 'stored-refresh-token',
          );
        final tokenManager = TokenManager(storage);
        final remoteDataSource = _FakeAuthenticationRemoteDataSource();
        final repository = AuthenticationRepositoryImpl(
          remoteDataSource: remoteDataSource,
          tokenManager: tokenManager,
          refreshCoordinator: TokenRefreshCoordinator(
            tokenManager: tokenManager,
            sessionExpirationNotifier: SessionExpirationNotifier(),
            refresh: (_) async => TokenPair(
              accessToken: 'refreshed-access-token',
              refreshToken: 'refreshed-refresh-token',
              snapshot: _snapshot(),
            ),
          ),
        );

        final result = await repository.restoreSession();

        expect(result.isSuccess, isTrue);
        expect(remoteDataSource.meCallCount, 0);
        expect(result.dataOrNull?.user.id, '42');
        expect(
          result.dataOrNull?.tokenPair,
          const TokenPair(
            accessToken: 'refreshed-access-token',
            refreshToken: 'refreshed-refresh-token',
          ),
        );
      },
    );

    test('restore ignores late local read after session clear', () async {
      final storage = FakeTokenStorage()
        ..readDelay = Completer<void>()
        ..tokenPair = TokenPair(
          accessToken: 'stored-access-token',
          refreshToken: 'stored-refresh-token',
          snapshot: _snapshot(),
        );
      final tokenManager = TokenManager(storage);
      final remoteDataSource = _FakeAuthenticationRemoteDataSource();
      final repository = AuthenticationRepositoryImpl(
        remoteDataSource: remoteDataSource,
        tokenManager: tokenManager,
      );

      final restore = repository.restoreSession();
      await storage.readStarted;
      final clear = tokenManager.clear();
      storage.readDelay!.complete();
      await clear;

      final result = await restore;

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, isNull);
      expect(tokenManager.currentTokenPair, isNull);
      expect(remoteDataSource.meCallCount, 0);
    });

    test(
      'logout sends current refresh token before clearing local tokens',
      () async {
        final storage = FakeTokenStorage();
        final tokenManager = TokenManager(storage);
        await tokenManager.writeTokenPair(
          const TokenPair(
            accessToken: 'access-token',
            refreshToken: 'refresh-token',
          ),
        );
        final remoteDataSource = _FakeAuthenticationRemoteDataSource();
        final repository = AuthenticationRepositoryImpl(
          remoteDataSource: remoteDataSource,
          tokenManager: tokenManager,
        );

        final result = await repository.logout();

        expect(result.isSuccess, isTrue);
        expect(remoteDataSource.logoutCallCount, 1);
        expect(remoteDataSource.logoutRefreshToken, 'refresh-token');
        expect(storage.clearCount, 1);
        expect(tokenManager.currentTokenPair, isNull);
        expect(storage.tokenPair, isNull);
      },
    );

    test('logout skips remote logout when no refresh token exists', () async {
      final storage = FakeTokenStorage();
      final remoteDataSource = _FakeAuthenticationRemoteDataSource();
      final repository = AuthenticationRepositoryImpl(
        remoteDataSource: remoteDataSource,
        tokenManager: TokenManager(storage),
      );

      final result = await repository.logout();

      expect(result.isSuccess, isTrue);
      expect(remoteDataSource.logoutCallCount, 0);
      expect(storage.clearCount, 1);
    });

    test('logout ignores remote failure when local clear succeeds', () async {
      final storage = FakeTokenStorage();
      final tokenManager = TokenManager(storage);
      await tokenManager.writeTokenPair(
        const TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        ),
      );
      final remoteDataSource = _FakeAuthenticationRemoteDataSource()
        ..logoutError = StateError('backend unavailable');
      final repository = AuthenticationRepositoryImpl(
        remoteDataSource: remoteDataSource,
        tokenManager: tokenManager,
      );

      final result = await repository.logout();

      expect(result.isSuccess, isTrue);
      expect(remoteDataSource.logoutCallCount, 1);
      expect(storage.clearCount, 1);
      expect(tokenManager.currentTokenPair, isNull);
    });

    test('logout reports local clear failure after revoking memory', () async {
      final storage = FakeTokenStorage();
      final tokenManager = TokenManager(storage);
      await tokenManager.writeTokenPair(
        const TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        ),
      );
      storage.clearFailure = StateError('secure storage failed');
      final remoteDataSource = _FakeAuthenticationRemoteDataSource();
      final repository = AuthenticationRepositoryImpl(
        remoteDataSource: remoteDataSource,
        tokenManager: tokenManager,
      );

      final result = await repository.logout();

      expect(result.isFailure, isTrue);
      expect(remoteDataSource.logoutCallCount, 1);
      expect(storage.clearCount, 1);
      expect(tokenManager.currentTokenPair, isNull);
    });
  });
}

final class _FakeAuthenticationRemoteDataSource
    implements AuthenticationRemoteDataSource {
  @override
  Future<void> deleteAccount(String refreshToken) => throw UnimplementedError();

  @override
  Future<AuthSessionDto> exchangeOAuthCode(String code) =>
      throw UnimplementedError('OAuth is not configured in this fixture.');
  RegisterRequestDto? registerRequest;
  ChangePasswordRequestDto? changePasswordRequest;
  Object? changePasswordError;
  int meCallCount = 0;
  int logoutCallCount = 0;
  String? logoutRefreshToken;
  Object? logoutError;

  @override
  Future<void> changePassword(ChangePasswordRequestDto request) async {
    changePasswordRequest = request;
    final error = changePasswordError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<AuthSessionDto> login(LoginRequestDto request) async {
    return const AuthSessionDto(
      user: UserDto(
        id: '42',
        fullName: 'Test Learner',
        email: 'learner@example.test',
      ),
      tokenPair: TokenPairDto(
        accessToken: 'access-token-for-test',
        refreshToken: 'refresh-token-for-test',
      ),
    );
  }

  @override
  Future<UserResponseDto> me() async {
    meCallCount += 1;
    return _testUserResponse();
  }

  @override
  Future<void> logout(String refreshToken, {String? accessToken}) async {
    logoutCallCount += 1;
    logoutRefreshToken = refreshToken;
    final error = logoutError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> register(RegisterRequestDto request) async {
    registerRequest = request;
  }
}

SessionSnapshot _snapshot() => SessionSnapshot(
  userId: '42',
  fullName: 'Test Learner',
  email: 'learner@example.test',
  onboardingCompleted: true,
  updatedAt: DateTime.utc(2026, 9, 26),
);

UserResponseDto _testUserResponse() {
  return UserResponseDto(
    id: 42,
    email: 'learner@example.test',
    fullName: 'Test Learner',
    role: 'LEARNER',
    provider: 'LOCAL',
    isActive: true,
    createdAt: DateTime.utc(2026, 8, 19),
    updatedAt: DateTime.utc(2026, 8, 19),
  );
}
