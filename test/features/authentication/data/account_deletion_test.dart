import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/safe_logging_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/token_refresh_interceptor.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/data_sources/api_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';

import '../../../helpers/fakes/fake_token_storage.dart';
import '../../../helpers/network/fake_dio_adapter.dart';

const _tokens = TokenPair(
  accessToken: 'secret-access',
  refreshToken: 'secret-refresh',
);

void main() {
  test(
    'deletion POST sends authenticated JSON, accepts PENDING, and never logs credentials',
    () async {
      final f = await _Fixture.create();
      final result = await f.repository.deleteAccount();
      expect(result.isSuccess, isTrue);
      final request = f.adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/users/me/deletion-request');
      expect(request.queryParameters, isEmpty);
      expect(request.headers['authorization'], 'Bearer ${_tokens.accessToken}');
      expect(request.contentType, Headers.jsonContentType);
      expect(request.data, {
        'confirmation': 'DELETE',
        'refreshToken': _tokens.refreshToken,
      });
      expect(request.extra[RequestExtraKeys.skipTokenRefresh], isTrue);
      expect(f.tokens.currentTokenPair, isNull);
      expect(f.storage.tokenPair, isNull);
      expect(f.clears, 1);
      expect(f.logger.lines.join(), isNot(contains('secret-access')));
      expect(f.logger.lines.join(), isNot(contains('secret-refresh')));
    },
  );

  for (final error in ['envelope', 'server', 'timeout']) {
    test(
      '$error failure retains session and never retries deletion POST',
      () async {
        final f = await _Fixture.create();
        f.failure = error;
        expect((await f.repository.deleteAccount()).isSuccess, isFalse);
        expect(f.adapter.requests, hasLength(1));
        expect(f.tokens.currentTokenPair, _tokens);
        expect(f.storage.tokenPair, _tokens);
        expect(f.clears, 0);
      },
    );
  }

  test(
    '401 recovers tokens once without replay; explicit retry uses new refresh token',
    () async {
      final f = await _Fixture.create();
      f.failure = 'unauthorized';
      expect((await f.repository.deleteAccount()).isSuccess, isFalse);
      expect(f.refreshes, 1);
      expect(f.adapter.requests, hasLength(1));
      expect(f.tokens.refreshToken, 'new-refresh');
      f.failure = null;
      expect((await f.repository.deleteAccount()).isSuccess, isTrue);
      expect(f.adapter.requests.last.data, {
        'confirmation': 'DELETE',
        'refreshToken': 'new-refresh',
      });
      expect(f.adapter.requests, hasLength(2));
    },
  );

  test('missing session never sends a deletion request', () async {
    final f = await _Fixture.create();
    await f.tokens.clear();
    expect((await f.repository.deleteAccount()).isSuccess, isFalse);
    expect(f.adapter.requests, isEmpty);
  });

  test(
    'accepted deletion remains success when local storage cleanup fails',
    () async {
      final f = await _Fixture.create();
      f.storage.clearFailure = StateError('secure storage unavailable');
      expect((await f.repository.deleteAccount()).isSuccess, isTrue);
      expect(f.tokens.currentTokenPair, isNull);
      expect(await f.tokens.restore(), isNull);
      expect(f.adapter.requests, hasLength(1));
    },
  );

  test('late deletion result cannot clear a replacement session', () async {
    final f = await _Fixture.create();
    final entered = Completer<void>();
    final release = Completer<void>();
    f.dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (response, handler) async {
          entered.complete();
          await release.future;
          handler.next(response);
        },
      ),
    );
    final deleting = f.repository.deleteAccount();
    await entered.future;
    const replacement = TokenPair(
      accessToken: 'other-access',
      refreshToken: 'other-refresh',
    );
    await f.tokens.establishSession(replacement);
    release.complete();
    expect((await deleting).isSuccess, isFalse);
    expect(f.tokens.currentTokenPair, replacement);
    expect(f.storage.tokenPair, replacement);
    expect(f.clears, 0);
  });
}

class _Fixture {
  final storage = FakeTokenStorage();
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  final logger = _Logger();
  late final TokenManager tokens;
  late final FakeDioAdapter adapter;
  late final AuthenticationRepositoryImpl repository;
  int clears = 0;
  int refreshes = 0;
  String? failure;

  static Future<_Fixture> create() async {
    final f = _Fixture();
    f.tokens = TokenManager(
      f.storage,
      onSessionCleared: () async {
        f.clears++;
      },
    );
    await f.tokens.establishSession(_tokens);
    final expiration = SessionExpirationNotifier();
    addTearDown(expiration.dispose);
    addTearDown(() => f.dio.close(force: true));
    final coordinator = TokenRefreshCoordinator(
      tokenManager: f.tokens,
      sessionExpirationNotifier: expiration,
      refresh: (_) async {
        f.refreshes++;
        return const TokenPair(
          accessToken: 'new-access',
          refreshToken: 'new-refresh',
        );
      },
    );
    f.dio.interceptors.addAll([
      AuthInterceptor(f.tokens),
      TokenRefreshInterceptor(
        dio: f.dio,
        tokenManager: f.tokens,
        refreshCoordinator: coordinator,
      ),
      SafeLoggingInterceptor(f.logger, useColors: false),
    ]);
    f.adapter = FakeDioAdapter(
      responseData: (request) {
        if (f.failure == 'server' ||
            f.failure == 'unauthorized' ||
            f.failure == 'timeout') {
          throw DioException(
            requestOptions: request,
            type: f.failure == 'timeout'
                ? DioExceptionType.receiveTimeout
                : DioExceptionType.badResponse,
            response: f.failure == 'timeout'
                ? null
                : Response<dynamic>(
                    requestOptions: request,
                    statusCode: f.failure == 'server' ? 500 : 401,
                  ),
          );
        }
        return {
          'success': f.failure != 'envelope',
          'message': 'result',
          'data': {
            'requestId': 9007199254740991,
            'status': 'PENDING',
            'requestedAt': '2026-10-04T04:32:17.821Z',
            'scheduledAt': '2026-10-04T04:32:17.821Z',
            'completedAt': null,
          },
        };
      },
    );
    f.dio.httpClientAdapter = f.adapter;
    final api = AuthenticationApi(f.dio);
    f.repository = AuthenticationRepositoryImpl(
      remoteDataSource: ApiAuthenticationRemoteDataSource(
        publicApi: api,
        authenticatedApi: api,
      ),
      tokenManager: f.tokens,
      refreshCoordinator: coordinator,
    );
    return f;
  }
}

class _Logger implements AppLogger {
  final lines = <String>[];
  @override
  void debug(String message) => lines.add(message);
  @override
  void info(String message) => lines.add(message);
  @override
  void warning(String message) => lines.add(message);
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      lines.add(message);
}
