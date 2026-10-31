import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/di/modules/network_module.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/network/dio_factory.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/request_id_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/safe_logging_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/token_refresh_interceptor.dart';
import 'package:nexlingo/core/network/network_config.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/data_sources/backend_refresh_token_operation.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';

import '../../helpers/fakes/fake_token_storage.dart';
import '../../helpers/network/fake_dio_adapter.dart';

void main() {
  test('AuthInterceptor sends only the Authorization request header', () async {
    final tokenManager = TokenManager(FakeTokenStorage());
    await tokenManager.writeTokenPair(
      const TokenPair(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
      ),
    );
    final adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(AuthInterceptor(tokenManager));

    await dio.get<void>('/protected');

    expect(adapter.lastHeaders['authorization'], 'Bearer access-token');
    expect(
      adapter.lastHeaders.containsKey(Headers.wwwAuthenticateHeader),
      false,
    );
  });

  test(
    'AuthInterceptor skips the Authorization header for public calls',
    () async {
      final tokenManager = TokenManager(FakeTokenStorage());
      await tokenManager.writeTokenPair(
        const TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        ),
      );
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter
        ..interceptors.add(AuthInterceptor(tokenManager));

      await dio.get<void>(
        '/auth/login',
        options: Options(extra: AuthenticationRequestExtras.publicAuth),
      );

      expect(adapter.lastHeaders.containsKey('authorization'), false);
    },
  );

  group('NetworkModule backend Dio topology', () {
    test('public backend Dio has request ID and safe logging only', () {
      final fixture = _NetworkModuleFixture();

      expect(_count<RequestIdInterceptor>(fixture.publicDio), 1);
      expect(_count<SafeLoggingInterceptor>(fixture.publicDio), 1);
      expect(_count<AuthInterceptor>(fixture.publicDio), 0);
      expect(_count<TokenRefreshInterceptor>(fixture.publicDio), 0);
    });

    test(
      'authenticated backend Dio has auth and refresh interceptors once',
      () {
        final fixture = _NetworkModuleFixture();

        expect(_count<RequestIdInterceptor>(fixture.authenticatedDio), 1);
        expect(_count<SafeLoggingInterceptor>(fixture.authenticatedDio), 1);
        expect(_count<AuthInterceptor>(fixture.authenticatedDio), 1);
        expect(_count<TokenRefreshInterceptor>(fixture.authenticatedDio), 1);
      },
    );

    test(
      'public auth API sends public auth metadata through public Dio',
      () async {
        final fixture = _NetworkModuleFixture();

        await fixture.publicApi.login(
          const LoginRequestDto(
            email: 'learner@example.test',
            password: 'ExistingPassword',
          ),
          AuthenticationRequestExtras.publicAuth,
        );

        final request = fixture.publicAdapter.requests.single;
        expect(request.path, '/api/v1/auth/login');
        expect(request.extra, AuthenticationRequestExtras.publicAuth);
        expect(request.headers.containsKey('authorization'), false);
        expect(fixture.authenticatedAdapter.requests, isEmpty);
      },
    );

    test(
      'api auth data source routes public and protected calls through separate clients',
      () async {
        final fixture = _NetworkModuleFixture();
        final dataSource = fixture.module.authenticationRemoteDataSource(
          fixture.publicApi,
          fixture.authenticatedApi,
        );

        await dataSource.login(
          const LoginRequestDto(
            email: 'learner@example.test',
            password: 'ExistingPassword',
          ),
        );
        await dataSource.me();

        expect(
          fixture.publicAdapter.requests.map((request) => request.path),
          <String>['/api/v1/auth/login'],
        );
        expect(
          fixture.authenticatedAdapter.requests.map((request) => request.path),
          <String>['/api/v1/users/me'],
        );
      },
    );

    test(
      'logout uses authenticated Dio with bearer auth and skip-refresh metadata',
      () async {
        final fixture = _NetworkModuleFixture();
        await fixture.tokenManager.writeTokenPair(
          const TokenPair(
            accessToken: 'access-token',
            refreshToken: 'refresh-token',
          ),
        );

        await fixture.authenticatedApi.logout({
          'refreshToken': 'refresh-token',
        }, AuthenticationRequestExtras.logout);

        final request = fixture.authenticatedAdapter.requests.single;
        expect(request.path, '/api/v1/auth/logout');
        expect(request.queryParameters, isEmpty);
        expect(request.uri.query, isEmpty);
        expect(request.contentType, Headers.jsonContentType);
        expect(request.data, {'refreshToken': 'refresh-token'});
        expect(request.extra, {
          ...AuthenticationRequestExtras.logout,
          RequestExtraKeys.sessionRevision:
              fixture.tokenManager.sessionRevision,
        });
        expect(request.headers['authorization'], 'Bearer access-token');
        expect(fixture.publicAdapter.requests, isEmpty);
      },
    );

    test('logout 401 is not refreshed or retried', () async {
      final fixture = _NetworkModuleFixture(
        authenticatedAdapter: _RecordingJsonAdapter(
          statusCode: 401,
          responseData: _responseFor,
        ),
      );
      await fixture.tokenManager.writeTokenPair(
        const TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        ),
      );

      await expectLater(
        fixture.authenticatedApi.logout({
          'refreshToken': 'refresh-token',
        }, AuthenticationRequestExtras.logout),
        throwsA(isA<DioException>()),
      );

      expect(fixture.authenticatedAdapter.requests, hasLength(1));
      expect(fixture.publicAdapter.requests, isEmpty);
    });
  });
}

int _count<T extends Interceptor>(Dio dio) {
  return dio.interceptors.whereType<T>().length;
}

final class _NetworkModuleFixture {
  _NetworkModuleFixture({_RecordingJsonAdapter? authenticatedAdapter}) {
    publicAdapter = FakeDioAdapter(responseData: _responseFor);
    this.authenticatedAdapter =
        authenticatedAdapter ??
        _RecordingJsonAdapter(responseData: _responseFor);
    publicDio = module.publicBackendDio(
      const DioFactory(),
      config,
      requestIdInterceptor,
      safeLoggingInterceptor,
    )..httpClientAdapter = publicAdapter;
    publicApi = module.publicAuthenticationApi(publicDio);
    final refreshOperation = BackendRefreshTokenOperation(publicApi);
    final refreshCoordinator = TokenRefreshCoordinator(
      tokenManager: tokenManager,
      sessionExpirationNotifier: SessionExpirationNotifier(),
      refresh: refreshOperation.call,
    );
    authenticatedDio = module.authenticatedBackendDio(
      const DioFactory(),
      config,
      requestIdInterceptor,
      safeLoggingInterceptor,
      tokenManager,
      refreshCoordinator,
    )..httpClientAdapter = this.authenticatedAdapter;
    authenticatedApi = module.authenticatedAuthenticationApi(authenticatedDio);
  }

  final module = _TestNetworkModule();
  final config = const NetworkConfig(baseUrl: 'https://example.test');
  final tokenManager = TokenManager(FakeTokenStorage());
  final requestIdInterceptor = RequestIdInterceptor(
    requestIdFactory: () => 'request-id',
  );
  final safeLoggingInterceptor = SafeLoggingInterceptor(const NoopAppLogger());

  late final FakeDioAdapter publicAdapter;
  late final _RecordingJsonAdapter authenticatedAdapter;
  late final Dio publicDio;
  late final Dio authenticatedDio;
  late final AuthenticationApi publicApi;
  late final AuthenticationApi authenticatedApi;
}

final class _TestNetworkModule extends NetworkModule {}

Map<String, dynamic> _responseFor(RequestOptions options) {
  if (options.path.contains('login') || options.path.contains('refresh')) {
    return <String, dynamic>{
      'success': true,
      'message': 'ok',
      'data': <String, dynamic>{
        'accessToken': 'access-token',
        'refreshToken': 'refresh-token',
        'tokenType': 'Bearer',
        'expiresIn': 3600,
        'userId': 42,
        'email': 'learner@example.test',
        'fullName': 'Test Learner',
        'role': 'LEARNER',
        'provider': 'LOCAL',
      },
      'timestamp': '2026-08-19T00:00:00Z',
    };
  }
  if (options.path.contains('me')) {
    return <String, dynamic>{
      'success': true,
      'message': 'ok',
      'data': <String, dynamic>{
        'id': 42,
        'email': 'learner@example.test',
        'fullName': 'Test Learner',
        'role': 'LEARNER',
        'provider': 'LOCAL',
        'isActive': true,
        'createdAt': '2026-08-19T00:00:00Z',
        'updatedAt': '2026-08-19T00:00:00Z',
      },
      'timestamp': '2026-08-19T00:00:00Z',
    };
  }
  return <String, dynamic>{
    'success': true,
    'message': 'ok',
    'timestamp': '2026-08-19T00:00:00Z',
  };
}

final class _RecordingAdapter implements HttpClientAdapter {
  Map<String, dynamic> lastHeaders = const <String, dynamic>{};

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastHeaders = Map<String, dynamic>.from(options.headers);
    return ResponseBody.fromString('', 200);
  }
}

final class _RecordingJsonAdapter implements HttpClientAdapter {
  _RecordingJsonAdapter({this.statusCode = 200, required this.responseData});

  final int statusCode;
  final FakeResponseData responseData;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      statusCode == 200
          ? jsonEncode(responseData(options))
          : '{"success":false,"message":"unauthorized","timestamp":"2026-08-19T00:00:00Z"}',
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }
}
