import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_exception.dart';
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
    SwrCache? cache,
  }) : _remoteDataSource = remoteDataSource,
       _tokenManager = tokenManager,
       _cache = cache;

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
  final SwrCache? _cache;
  int _authenticationGeneration = 0;

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) {
    final generation = ++_authenticationGeneration;
    final revision = _tokenManager.sessionRevision;
    return _mapAuthCall(() async {
      final response = await _remoteDataSource.login(
        LoginRequestDto(email: email, password: password),
      );
      final session = response.toDomain();
      _checkAuthentication(generation, revision);
      await _tokenManager.writeTokenPair(session.tokenPair);
      _checkAuthentication(generation, revision);
      await _cache?.activateAccount(session.user.id);
      _checkAuthentication(generation, revision);
      await _cache?.put(CacheKeys.profile, session.user);
      _checkAuthentication(generation, revision);
      return session;
    });
  }

  @override
  Future<Result<void>> logout() {
    _authenticationGeneration++;
    return _mapAuthCall(() async {
      await _cache?.clearAccount();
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
    final generation = _authenticationGeneration;
    final tokenPair = await _tokenManager.restore();
    if (tokenPair == null) {
      return const Result<AuthSession?>.success(null);
    }
    final sessionRevision = _tokenManager.sessionRevision;
    return _mapAuthCall<AuthSession?>(() async {
      final user = await _remoteDataSource.me();
      final currentTokenPair = _tokenManager.currentTokenPair;
      if (generation != _authenticationGeneration ||
          sessionRevision != _tokenManager.sessionRevision ||
          currentTokenPair == null) {
        return null;
      }
      final identity = user.toDomain();
      await _cache?.activateAccount(identity.id);
      if (generation != _authenticationGeneration ||
          sessionRevision != _tokenManager.sessionRevision) {
        return null;
      }
      await _cache?.put(CacheKeys.profile, identity);
      if (generation != _authenticationGeneration ||
          sessionRevision != _tokenManager.sessionRevision) {
        return null;
      }
      return AuthSession(user: identity, tokenPair: currentTokenPair);
    });
  }

  void _checkAuthentication(int generation, int revision) {
    if (generation != _authenticationGeneration ||
        revision != _tokenManager.sessionRevision) {
      throw const AppException(
        code: AppErrorCode.unauthorized,
        message: 'Authentication changed.',
      );
    }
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
