import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/token_refresh_interceptor.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';

import '../../helpers/fakes/fake_token_storage.dart';

void main() {
  group('TokenRefreshInterceptor', () {
    test(
      'ten simultaneous 401 responses trigger one refresh and retry once',
      () async {
        final storage = FakeTokenStorage();
        final manager = TokenManager(storage);
        await manager.writeTokenPair(
          const TokenPair(
            accessToken: 'old-access',
            refreshToken: 'old-refresh',
          ),
        );
        var refreshCount = 0;
        late Dio dio;
        final adapter = _SequenceAdapter((options) {
          final retried =
              options.extra[RequestExtraKeys.hasBeenRetried] == true;
          if (!retried) {
            return ResponseBody.fromString('unauthorized', 401);
          }
          return ResponseBody.fromString(
            jsonEncode({'authorization': options.headers['authorization']}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });
        dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = adapter;
        final coordinator = TokenRefreshCoordinator(
          tokenManager: manager,
          sessionExpirationNotifier: SessionExpirationNotifier(),
          refresh: (_) async {
            refreshCount += 1;
            return const TokenPair(
              accessToken: 'new-access',
              refreshToken: 'new-refresh',
            );
          },
        );
        dio.interceptors.addAll([
          AuthInterceptor(manager),
          TokenRefreshInterceptor(
            dio: dio,
            tokenManager: manager,
            refreshCoordinator: coordinator,
          ),
        ]);

        final responses = await Future.wait(
          List.generate(
            10,
            (index) => dio.get<Map<String, dynamic>>('/p$index'),
          ),
        );

        expect(refreshCount, 1);
        expect(
          adapter.requests.where((request) => request.wasRetried).length,
          10,
        );
        expect(
          responses.map((response) => response.data?['authorization']).toSet(),
          {'Bearer new-access'},
        );
      },
    );

    test('retried 401 is not refreshed recursively', () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);
      await manager.writeTokenPair(
        const TokenPair(accessToken: 'old-access', refreshToken: 'old-refresh'),
      );
      var refreshCount = 0;
      late Dio dio;
      final adapter = _SequenceAdapter(
        (_) => ResponseBody.fromString('unauthorized', 401),
      );
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = adapter;
      final coordinator = TokenRefreshCoordinator(
        tokenManager: manager,
        sessionExpirationNotifier: SessionExpirationNotifier(),
        refresh: (_) async {
          refreshCount += 1;
          return const TokenPair(
            accessToken: 'new-access',
            refreshToken: 'new-refresh',
          );
        },
      );
      dio.interceptors.addAll([
        AuthInterceptor(manager),
        TokenRefreshInterceptor(
          dio: dio,
          tokenManager: manager,
          refreshCoordinator: coordinator,
        ),
      ]);

      await expectLater(
        dio.get<void>('/protected'),
        throwsA(isA<DioException>()),
      );

      expect(refreshCount, 1);
      expect(adapter.requests.where((request) => request.wasRetried).length, 1);
    });

    test('requests marked skipTokenRefresh are not refreshed', () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);
      await manager.writeTokenPair(
        const TokenPair(accessToken: 'old-access', refreshToken: 'old-refresh'),
      );
      var refreshCount = 0;
      late Dio dio;
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _SequenceAdapter(
        (_) => ResponseBody.fromString('unauthorized', 401),
      );
      final coordinator = TokenRefreshCoordinator(
        tokenManager: manager,
        sessionExpirationNotifier: SessionExpirationNotifier(),
        refresh: (_) async {
          refreshCount += 1;
          return const TokenPair(
            accessToken: 'new-access',
            refreshToken: 'new-refresh',
          );
        },
      );
      dio.interceptors.addAll([
        AuthInterceptor(manager),
        TokenRefreshInterceptor(
          dio: dio,
          tokenManager: manager,
          refreshCoordinator: coordinator,
        ),
      ]);

      await expectLater(
        dio.get<void>(
          '/auth/refresh',
          options: Options(extra: {RequestExtraKeys.skipTokenRefresh: true}),
        ),
        throwsA(isA<DioException>()),
      );

      expect(refreshCount, 0);
    });

    test('requests marked skipAuthentication are not refreshed', () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);
      await manager.writeTokenPair(
        const TokenPair(accessToken: 'old-access', refreshToken: 'old-refresh'),
      );
      var refreshCount = 0;
      late Dio dio;
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _SequenceAdapter(
        (_) => ResponseBody.fromString('unauthorized', 401),
      );
      final coordinator = TokenRefreshCoordinator(
        tokenManager: manager,
        sessionExpirationNotifier: SessionExpirationNotifier(),
        refresh: (_) async {
          refreshCount += 1;
          return const TokenPair(
            accessToken: 'new-access',
            refreshToken: 'new-refresh',
          );
        },
      );
      dio.interceptors.addAll([
        AuthInterceptor(manager),
        TokenRefreshInterceptor(
          dio: dio,
          tokenManager: manager,
          refreshCoordinator: coordinator,
        ),
      ]);

      await expectLater(
        dio.get<void>(
          '/public',
          options: Options(extra: {RequestExtraKeys.skipAuthentication: true}),
        ),
        throwsA(isA<DioException>()),
      );

      expect(refreshCount, 0);
    });

    test('unsafe POST requests are not refreshed by default', () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);
      await manager.writeTokenPair(
        const TokenPair(accessToken: 'old-access', refreshToken: 'old-refresh'),
      );
      var refreshCount = 0;
      late Dio dio;
      final adapter = _SequenceAdapter(
        (_) => ResponseBody.fromString('unauthorized', 401),
      );
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = adapter;
      final coordinator = TokenRefreshCoordinator(
        tokenManager: manager,
        sessionExpirationNotifier: SessionExpirationNotifier(),
        refresh: (_) async {
          refreshCount += 1;
          return const TokenPair(
            accessToken: 'new-access',
            refreshToken: 'new-refresh',
          );
        },
      );
      dio.interceptors.addAll([
        AuthInterceptor(manager),
        TokenRefreshInterceptor(
          dio: dio,
          tokenManager: manager,
          refreshCoordinator: coordinator,
        ),
      ]);

      await expectLater(
        dio.post<void>('/orders', data: {'lessonId': 'l1'}),
        throwsA(isA<DioException>()),
      );

      expect(refreshCount, 0);
      expect(adapter.requests.where((request) => request.wasRetried), isEmpty);
    });

    test('unsafe POST requests require idempotency key before retry', () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);
      await manager.writeTokenPair(
        const TokenPair(accessToken: 'old-access', refreshToken: 'old-refresh'),
      );
      var refreshCount = 0;
      late Dio dio;
      final adapter = _SequenceAdapter((options) {
        final retried = options.extra[RequestExtraKeys.hasBeenRetried] == true;
        if (!retried) {
          return ResponseBody.fromString('unauthorized', 401);
        }
        return ResponseBody.fromString('ok', 200);
      });
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = adapter;
      final coordinator = TokenRefreshCoordinator(
        tokenManager: manager,
        sessionExpirationNotifier: SessionExpirationNotifier(),
        refresh: (_) async {
          refreshCount += 1;
          return const TokenPair(
            accessToken: 'new-access',
            refreshToken: 'new-refresh',
          );
        },
      );
      dio.interceptors.addAll([
        AuthInterceptor(manager),
        TokenRefreshInterceptor(
          dio: dio,
          tokenManager: manager,
          refreshCoordinator: coordinator,
        ),
      ]);

      final response = await dio.post<void>(
        '/orders',
        data: {'lessonId': 'l1'},
        options: Options(
          headers: {'idempotency-key': 'order-request-1'},
          extra: {RequestExtraKeys.allowTokenRefreshRetry: true},
        ),
      );

      expect(response.statusCode, 200);
      expect(refreshCount, 1);
      expect(adapter.requests.where((request) => request.wasRetried).length, 1);
    });

    test(
      'unsafe POST opt-in without an idempotency key is not refreshed',
      () async {
        final storage = FakeTokenStorage();
        final manager = TokenManager(storage);
        await manager.writeTokenPair(
          const TokenPair(
            accessToken: 'old-access',
            refreshToken: 'old-refresh',
          ),
        );
        var refreshCount = 0;
        late Dio dio;
        final adapter = _SequenceAdapter(
          (_) => ResponseBody.fromString('unauthorized', 401),
        );
        dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = adapter;
        final coordinator = TokenRefreshCoordinator(
          tokenManager: manager,
          sessionExpirationNotifier: SessionExpirationNotifier(),
          refresh: (_) async {
            refreshCount += 1;
            return const TokenPair(
              accessToken: 'new-access',
              refreshToken: 'new-refresh',
            );
          },
        );
        dio.interceptors.addAll([
          AuthInterceptor(manager),
          TokenRefreshInterceptor(
            dio: dio,
            tokenManager: manager,
            refreshCoordinator: coordinator,
          ),
        ]);

        await expectLater(
          dio.post<void>(
            '/orders',
            options: Options(
              extra: {RequestExtraKeys.allowTokenRefreshRetry: true},
            ),
          ),
          throwsA(isA<DioException>()),
        );

        expect(refreshCount, 0);
        expect(
          adapter.requests.where((request) => request.wasRetried),
          isEmpty,
        );
      },
    );

    test(
      'unsafe POST idempotency key without opt-in is not refreshed',
      () async {
        final storage = FakeTokenStorage();
        final manager = TokenManager(storage);
        await manager.writeTokenPair(
          const TokenPair(
            accessToken: 'old-access',
            refreshToken: 'old-refresh',
          ),
        );
        var refreshCount = 0;
        late Dio dio;
        final adapter = _SequenceAdapter(
          (_) => ResponseBody.fromString('unauthorized', 401),
        );
        dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = adapter;
        final coordinator = TokenRefreshCoordinator(
          tokenManager: manager,
          sessionExpirationNotifier: SessionExpirationNotifier(),
          refresh: (_) async {
            refreshCount += 1;
            return const TokenPair(
              accessToken: 'new-access',
              refreshToken: 'new-refresh',
            );
          },
        );
        dio.interceptors.addAll([
          AuthInterceptor(manager),
          TokenRefreshInterceptor(
            dio: dio,
            tokenManager: manager,
            refreshCoordinator: coordinator,
          ),
        ]);

        await expectLater(
          dio.post<void>(
            '/orders',
            options: Options(headers: {'Idempotency-Key': 'order-request-1'}),
          ),
          throwsA(isA<DioException>()),
        );

        expect(refreshCount, 0);
        expect(
          adapter.requests.where((request) => request.wasRetried),
          isEmpty,
        );
      },
    );

    test('Change Password API call is not refreshed or retried', () async {
      final storage = FakeTokenStorage();
      final manager = TokenManager(storage);
      await manager.writeTokenPair(
        const TokenPair(accessToken: 'old-access', refreshToken: 'old-refresh'),
      );
      var refreshCount = 0;
      late Dio dio;
      final adapter = _SequenceAdapter(
        (_) => ResponseBody.fromString('unauthorized', 401),
      );
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = adapter;
      final coordinator = TokenRefreshCoordinator(
        tokenManager: manager,
        sessionExpirationNotifier: SessionExpirationNotifier(),
        refresh: (_) async {
          refreshCount += 1;
          return const TokenPair(
            accessToken: 'new-access',
            refreshToken: 'new-refresh',
          );
        },
      );
      dio.interceptors.addAll([
        AuthInterceptor(manager),
        TokenRefreshInterceptor(
          dio: dio,
          tokenManager: manager,
          refreshCoordinator: coordinator,
        ),
      ]);
      final api = AuthenticationApi(dio);

      await expectLater(
        api.changePassword(
          const ChangePasswordRequestDto(
            oldPassword: 'ExistingPassword',
            newPassword: 'Password2!',
            confirmPassword: 'Password2!',
          ),
        ),
        throwsA(isA<DioException>()),
      );

      expect(refreshCount, 0);
      expect(
        adapter.requests
            .where((request) => request.path == '/api/v1/auth/change-password')
            .length,
        1,
      );
      expect(adapter.requests.where((request) => request.wasRetried), isEmpty);
    });
  });
}

typedef _ResponseFactory = ResponseBody Function(RequestOptions options);

final class _SequenceAdapter implements HttpClientAdapter {
  _SequenceAdapter(this._responseFactory);

  final _ResponseFactory _responseFactory;
  final List<_RecordedRequest> requests = [];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(
      _RecordedRequest(
        path: options.path,
        wasRetried: options.extra[RequestExtraKeys.hasBeenRetried] == true,
      ),
    );
    return _responseFactory(options);
  }
}

final class _RecordedRequest {
  const _RecordedRequest({required this.path, required this.wasRetried});

  final String path;
  final bool wasRetried;
}
