import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_exception.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/logging/boot_trace.dart';
import 'package:nexlingo/core/storage/token_storage.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api_envelopes.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/entities/email_request_limit.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class AuthenticationRepositoryImpl implements AuthenticationRepository {
  AuthenticationRepositoryImpl({
    required AuthenticationRemoteDataSource remoteDataSource,
    required TokenManager tokenManager,
    SwrCache? cache,
    TokenRefreshCoordinator? refreshCoordinator,
  }) : _remoteDataSource = remoteDataSource,
       _tokenManager = tokenManager,
       _cache = cache,
       _refreshCoordinator = refreshCoordinator;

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
  final TokenRefreshCoordinator? _refreshCoordinator;
  int _authenticationGeneration = 0;
  final Set<String> _exchangedCodes = {};

  @override
  Future<Result<void>> deleteAccount() {
    final generation = _authenticationGeneration;
    final revision = _tokenManager.sessionRevision;
    return _mapAuthCall(() async {
      final refreshToken = _tokenManager.refreshToken;
      if (refreshToken == null || refreshToken.isEmpty) {
        throw const AppException(
          code: AppErrorCode.unauthorized,
          message: 'An authenticated session is required.',
        );
      }
      try {
        await _remoteDataSource.deleteAccount(refreshToken);
      } on DioException catch (error) {
        if (error.response?.statusCode == 401 &&
            generation == _authenticationGeneration &&
            revision == _tokenManager.sessionRevision) {
          try {
            await _refreshCoordinator?.refreshOnce();
          } catch (_) {
            // The coordinator owns expiry; never replay the deletion.
          }
        }
        rethrow;
      }
      _checkAuthentication(generation, revision);
      _authenticationGeneration++;
      try {
        await Future.wait([
          _tokenManager.clear(),
          if (_cache != null) _cache.clearAccount(),
        ]);
      } catch (_) {
        // clear() already revokes memory/restore access. A storage failure must
        // not turn an accepted deletion into another destructive retry.
      }
    });
  }

  @override
  Future<Result<AuthSession>> exchangeOAuthCode(String code) {
    if (!_exchangedCodes.add(code)) {
      return Future.value(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'OAuth session expired.',
            cause: OAuthFailure.expired,
          ),
        ),
      );
    }
    return _authenticate(() => _remoteDataSource.exchangeOAuthCode(code));
  }

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) => _authenticate(
    () => _remoteDataSource.login(
      LoginRequestDto(email: email, password: password),
    ),
  );

  Future<Result<AuthSession>> _authenticate(
    Future<AuthSessionDto> Function() request,
  ) {
    final generation = ++_authenticationGeneration;
    var revision = _tokenManager.sessionRevision;
    return _mapAuthCall(() async {
      BootTrace.mark(BootMarker.loginStart);
      final response = await request();
      final session = response.toDomain();
      BootTrace.mark(BootMarker.loginSuccess);
      _checkAuthentication(generation, revision);
      revision = await _tokenManager.establishSession(session.tokenPair);
      _checkAuthentication(generation, revision);
      unawaited(_cache?.activateAccount(session.user.id));
      _checkAuthentication(generation, revision);
      unawaited(_cache?.put(CacheKeys.profile, session.user));
      _checkAuthentication(generation, revision);
      return session;
    });
  }

  @override
  Future<Result<void>> logout() {
    _authenticationGeneration++;
    final refreshToken = _tokenManager.refreshToken;
    final accessToken = _tokenManager.accessToken;
    return _mapAuthCall(() async {
      final cleanup = Future.wait([
        _tokenManager.clear(),
        if (_cache != null) _cache.clearAccount(),
      ]);
      if (refreshToken != null && refreshToken.isNotEmpty) {
        unawaited(_revokeRemoteSession(refreshToken, accessToken));
      }
      await cleanup;
    });
  }

  Future<void> _revokeRemoteSession(
    String refreshToken,
    String? accessToken,
  ) async {
    try {
      await _remoteDataSource.logout(refreshToken, accessToken: accessToken);
    } catch (_) {
      // Best-effort remote revocation never clears or expires a newer login.
    }
  }

  @override
  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _mapEmailCall(() async {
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
  Future<Result<void>> forgotPassword(String email) =>
      _mapEmailCall(() => _remoteDataSource.forgotPassword(email));

  @override
  Future<Result<OtpChallenge>> resendRegistrationOtp(String email) =>
      _mapEmailCall(
        () async =>
            (await _remoteDataSource.resendRegistrationOtp(email)).toDomain(),
      );

  @override
  Future<Result<AuthSession>> verifyRegistration(String email, String otp) =>
      _authenticate(
        () => _emailRequest(
          () => _remoteDataSource.verifyRegistration(email, otp),
        ),
      );

  @override
  Future<Result<PasswordResetGrant>> verifyResetOtp(String email, String otp) =>
      _mapEmailCall(
        () async =>
            (await _remoteDataSource.verifyResetOtp(email, otp)).toDomain(),
      );

  @override
  Future<Result<void>> resetPassword(String token, String newPassword) =>
      _mapEmailCall(() => _remoteDataSource.resetPassword(token, newPassword));

  Future<Result<T>> _mapEmailCall<T>(Future<T> Function() request) =>
      _mapAuthCall(() => _emailRequest(request));

  Future<T> _emailRequest<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      final body = error.response?.data;
      final code = body is Map
          ? int.tryParse('${body['code'] ?? body['errorCode']}')
          : null;
      if (error.response?.statusCode != 429 && code != 1015 && code != 1016) {
        if (const {1006, 1012, 1013, 1014, 1017, 2002, 2003}.contains(code)) {
          throw EmailAuthError(code!);
        }
        rethrow;
      }
      final header = error.response?.headers.value('retry-after');
      final data = body is Map ? body['data'] : null;
      final seconds =
          int.tryParse(header ?? '') ??
          (data is Map ? int.tryParse('${data['retryAfterSeconds']}') : null);
      DateTime? retryAt;
      if (seconds != null && seconds >= 0) {
        // Reject unrepresentable server values instead of overflowing DateTime.
        final nowMillis = DateTime.now().millisecondsSinceEpoch;
        if (seconds <= (8640000000000000 - nowMillis) ~/ 1000) {
          retryAt = DateTime.fromMillisecondsSinceEpoch(
            nowMillis + seconds * 1000,
          );
        }
      } else if (header != null) {
        try {
          retryAt = HttpDate.parse(header);
        } on FormatException {
          // Missing/invalid Retry-After never invents a local quota.
        } on HttpException {
          // HttpDate reports malformed dates using HttpException.
        }
      }
      throw EmailRequestLimit(retryAt: retryAt, code: code);
    }
  }

  @override
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    final generation = _authenticationGeneration;
    final revision = _tokenManager.sessionRevision;
    final previous = _tokenManager.currentTokenPair;
    return _mapAuthCall(() async {
      final tokens = await _remoteDataSource.changePassword(
        ChangePasswordRequestDto(
          oldPassword: oldPassword,
          newPassword: newPassword,
          confirmPassword: confirmPassword,
        ),
      );
      _checkAuthentication(generation, revision);
      // Invalidate old in-flight refreshes while retaining the current identity.
      final storedRevision = await _tokenManager.establishSession(
        TokenPair(
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
          snapshot: previous?.snapshot,
        ),
      );
      _checkAuthentication(generation, storedRevision);
    });
  }

  @override
  Future<Result<AuthSession?>> restoreSession() {
    final generation = _authenticationGeneration;
    return _mapAuthCall<AuthSession?>(() async {
      final sessionRevision = _tokenManager.sessionRevision;
      final tokenPair = await _tokenManager.restore();
      if (tokenPair == null ||
          generation != _authenticationGeneration ||
          sessionRevision != _tokenManager.sessionRevision) {
        return null;
      }
      // Legacy installations without a bound identity require credential recovery,
      // never a profile GET or an identity inferred from a preferences cache.
      if ((tokenPair.snapshot == null ||
              !tokenPair.snapshot!.hasOnboardingStatus) &&
          _refreshCoordinator != null) {
        await _refreshCoordinator.refreshOnce();
      }
      final currentTokenPair = _tokenManager.currentTokenPair;
      if (generation != _authenticationGeneration ||
          sessionRevision != _tokenManager.sessionRevision ||
          currentTokenPair == null) {
        return null;
      }
      final snapshot = currentTokenPair.snapshot;
      if (snapshot == null) return null;
      final identity = AuthenticatedUser(
        id: snapshot.userId,
        fullName: snapshot.fullName,
        email: snapshot.email,
        role: snapshot.role,
        provider: snapshot.provider,
        avatarUrl: snapshot.avatarUrl,
      );
      unawaited(_cache?.activateAccount(identity.id));
      BootTrace.mark(BootMarker.localSessionReady);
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
    } on EmailAuthError catch (error) {
      return Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Email authentication could not be completed',
          cause: error,
        ),
      );
    } on EmailRequestLimit catch (error) {
      return Result<T>.failure(
        AppFailure(
          code: AppErrorCode.server,
          message: 'Too many email requests',
          cause: error,
        ),
      );
    } on OAuthFailure catch (error) {
      return Result<T>.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'OAuth authentication failed.',
          cause: error,
        ),
      );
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
