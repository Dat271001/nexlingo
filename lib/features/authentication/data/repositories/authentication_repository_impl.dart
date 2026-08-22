import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/storage/token_storage.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api_envelopes.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class AuthenticationRepositoryImpl implements AuthenticationRepository {
  AuthenticationRepositoryImpl({
    required AuthenticationRemoteDataSource remoteDataSource,
    required TokenManager tokenManager,
  }) : _remoteDataSource = remoteDataSource,
       _tokenManager = tokenManager;

  // TRANSITIONAL ONLY: Task 7 switches bootstrap to the backend graph.
  factory AuthenticationRepositoryImpl.demo(TokenStorage tokenStorage) {
    final demoDataSource = DemoAuthenticationRemoteDataSource();
    return AuthenticationRepositoryImpl(
      remoteDataSource: demoDataSource,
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
    return _mapAuthCall(() async {
      final refreshToken = _tokenManager.refreshToken;
      if (refreshToken != null && refreshToken.isNotEmpty) {
        try {
          await _remoteDataSource.logout(refreshToken);
        } catch (_) {
          // Remote logout is best-effort; local revocation owns the user outcome.
        }
      }
      await _tokenManager.clear();
    });
  }

  @override
  Future<Result<void>> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _mapAuthCall<void>(() async {
      await _remoteDataSource.register(
        RegisterRequestDto(
          fullName: fullName,
          email: email,
          password: password,
        ),
      );
    });
  }

  @override
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    return _mapAuthCall(() {
      return _remoteDataSource.changePassword(
        ChangePasswordRequestDto(
          oldPassword: oldPassword,
          newPassword: newPassword,
          confirmPassword: confirmPassword,
        ),
      );
    });
  }

  @override
  Future<Result<AuthSession?>> restoreSession() async {
    final tokenPair = await _tokenManager.restore();
    if (tokenPair == null) {
      return const Result<AuthSession?>.success(null);
    }
    final sessionRevision = _tokenManager.sessionRevision;
    return _mapAuthCall<AuthSession?>(() async {
      final user = await _remoteDataSource.me();
      final currentTokenPair = _tokenManager.currentTokenPair;
      if (sessionRevision != _tokenManager.sessionRevision ||
          currentTokenPair == null) {
        return null;
      }
      return AuthSession(user: user.toDomain(), tokenPair: currentTokenPair);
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
    } on ApiResponseContractException catch (error) {
      return Result<T>.failure(
        AppFailure(
          code: AppErrorCode.parsing,
          message: 'Response data could not be parsed',
          cause: error,
        ),
      );
    } catch (error) {
      return Result<T>.failure(ExceptionMapper.toFailure(error));
    }
  }
}
