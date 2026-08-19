import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api_envelopes.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';

import '../../../../helpers/fakes/fake_token_storage.dart';

void main() {
  group('AuthenticationRepositoryImpl', () {
    test(
      'persists login tokens only after the remote session succeeds',
      () async {
        final storage = FakeTokenStorage();
        final remoteDataSource = _FakeAuthenticationRemoteDataSource();
        final repository = AuthenticationRepositoryImpl(
          remoteDataSource: remoteDataSource,
          tokenManager: TokenManager(storage),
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

      final result = await repository.registerBackend(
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
      'keeps legacy demo registration, OTP, and restore working for bootstrap construction',
      () async {
        final storage = FakeTokenStorage();
        final repository = AuthenticationRepositoryImpl(
          remoteDataSource: DemoAuthenticationRemoteDataSource(),
          tokenManager: TokenManager(storage),
        );

        final registration = await repository.register(
          fullName: 'New Learner',
          email: 'new@example.com',
          password: 'English1',
        );
        expect(registration.isSuccess, isTrue);
        final challengeId = registration.dataOrNull?.challengeId ?? '';
        final resend = await repository.resendOtp(challengeId: challengeId);
        final verification = await repository.verifyOtp(
          challengeId: challengeId,
          otp: DemoAuthenticationRemoteDataSource.demoOtp,
        );
        final restored = await repository.restoreSession();

        expect(resend.isSuccess, isTrue);
        expect(verification.isSuccess, isTrue);
        expect(storage.tokenPair, isNotNull);
        expect(
          restored.dataOrNull?.user.email,
          DemoAuthenticationRemoteDataSource.demoEmail,
        );
      },
    );
  });
}

final class _FakeAuthenticationRemoteDataSource
    implements AuthenticationRemoteDataSource {
  RegisterRequestDto? registerRequest;
  ChangePasswordRequestDto? changePasswordRequest;
  Object? changePasswordError;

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

  @override
  Future<void> logout(String refreshToken) async {}

  @override
  Future<void> register(RegisterRequestDto request) async {
    registerRequest = request;
  }
}
