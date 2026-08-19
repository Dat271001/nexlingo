import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/storage/token_storage.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class AuthenticationRepositoryImpl implements AuthenticationRepository {
  AuthenticationRepositoryImpl({
    required AuthenticationRemoteDataSource remoteDataSource,
    required TokenManager tokenManager,
  }) : _remoteDataSource = remoteDataSource,
       _tokenManager = tokenManager;

  factory AuthenticationRepositoryImpl.demo(TokenStorage tokenStorage) {
    return AuthenticationRepositoryImpl(
      remoteDataSource: DemoAuthenticationRemoteDataSource(),
      tokenManager: TokenManager(tokenStorage),
    );
  }

  final AuthenticationRemoteDataSource _remoteDataSource;
  final TokenManager _tokenManager;

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) {
    return _mapAuthCall(() async {
      final response = await _remoteDataSource.login(
        LoginRequestDto(email: email, password: password),
      );
      final session = response.toDomain();
      await _tokenManager.writeTokenPair(session.tokenPair);
      return session;
    });
  }

  @override
  Future<Result<void>> logout() {
    return _mapAuthCall(_tokenManager.clear);
  }

  @override
  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _mapAuthCall(() async {
      final response = await _remoteDataSource.register(
        RegisterRequestDto(
          fullName: fullName,
          email: email,
          password: password,
        ),
      );
      return response.toDomain();
    });
  }

  @override
  Future<Result<void>> registerBackend({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final result = await register(
      fullName: fullName,
      email: email,
      password: password,
    );
    return result.fold(
      onSuccess: (_) => const Result<void>.success(null),
      onFailure: Result<void>.failure,
    );
  }

  @override
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    return Future<Result<void>>.value(
      const Result<void>.failure(
        AppFailure(
          code: AppErrorCode.unknown,
          message: 'Change password is not available in the demo repository',
        ),
      ),
    );
  }

  @override
  Future<Result<OtpChallenge>> resendOtp({required String challengeId}) {
    return _mapAuthCall(() async {
      final response = await _remoteDataSource.resendOtp(
        ResendOtpRequestDto(challengeId: challengeId),
      );
      return response.toDomain();
    });
  }

  @override
  Future<Result<AuthSession?>> restoreSession() async {
    final tokenPair = await _tokenManager.restore();
    if (tokenPair == null) {
      return const Result<AuthSession?>.success(null);
    }
    return _mapAuthCall(() async {
      final response = await _remoteDataSource.restoreSession();
      return response.toDomain();
    });
  }

  @override
  Future<Result<AuthSession>> verifyOtp({
    required String challengeId,
    required String otp,
  }) {
    return _mapAuthCall(() async {
      final response = await _remoteDataSource.verifyOtp(
        VerifyOtpRequestDto(challengeId: challengeId, otp: otp),
      );
      final session = response.toDomain();
      await _tokenManager.writeTokenPair(session.tokenPair);
      return session;
    });
  }

  Future<Result<T>> _mapAuthCall<T>(Future<T> Function() action) async {
    try {
      return Result<T>.success(await action());
    } on DemoAuthenticationException catch (error) {
      return Result<T>.failure(
        AppFailure(
          code: AppErrorCode.unauthorized,
          message: error.message,
          cause: error,
        ),
      );
    } catch (error) {
      return Result<T>.failure(ExceptionMapper.toFailure(error));
    }
  }
}
