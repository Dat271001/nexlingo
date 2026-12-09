import 'dart:async';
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

import '../../helpers/fakes/fake_token_storage.dart';

void main() {
  const a = TokenPair(accessToken: 'A', refreshToken: 'A-refresh');
  const b = TokenPair(accessToken: 'B', refreshToken: 'B-refresh');
  final cancelled = throwsA(
    isA<DioException>().having((e) => e.type, 'type', DioExceptionType.cancel),
  );

  for (final status in [200, 401, 500]) {
    for (final loginB in [false, true]) {
      test(
        'delayed $status is discarded after logout, replacement=$loginB',
        () async {
          final tokens = TokenManager(FakeTokenStorage());
          await tokens.establishSession(a);
          final response = Completer<ResponseBody>();
          final dispatched = Completer<void>();
          var sends = 0, refreshes = 0;
          final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
          addTearDown(() => dio.close(force: true));
          dio.httpClientAdapter = _Adapter((options) {
            sends++;
            expect(options.headers['authorization'], 'Bearer A');
            dispatched.complete();
            return response.future;
          });
          dio.interceptors.addAll([
            AuthInterceptor(tokens),
            TokenRefreshInterceptor(
              dio: dio,
              tokenManager: tokens,
              refreshCoordinator: TokenRefreshCoordinator(
                tokenManager: tokens,
                sessionExpirationNotifier: SessionExpirationNotifier(),
                refresh: (_) async {
                  refreshes++;
                  return b;
                },
              ),
            ),
          ]);
          final request = expectLater(dio.get<void>('/private'), cancelled);
          await dispatched.future;
          await tokens.clear();
          if (loginB) await tokens.establishSession(b);
          final revision = tokens.sessionRevision;
          response.complete(ResponseBody.fromString('{}', status));
          await request;
          expect(sends, 1);
          expect(refreshes, 0);
          expect(tokens.sessionRevision, revision);
          expect(tokens.accessToken, loginB ? 'B' : null);
        },
      );
    }
  }

  test(
    'account change during refresh cannot replay or clear the new session',
    () async {
      final tokens = TokenManager(FakeTokenStorage());
      await tokens.establishSession(a);
      final refreshStarted = Completer<void>();
      final refresh = Completer<TokenPair>();
      var sends = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      addTearDown(() => dio.close(force: true));
      dio.httpClientAdapter = _Adapter((_) async {
        sends++;
        return ResponseBody.fromString('{}', 401);
      });
      dio.interceptors.addAll([
        AuthInterceptor(tokens),
        TokenRefreshInterceptor(
          dio: dio,
          tokenManager: tokens,
          refreshCoordinator: TokenRefreshCoordinator(
            tokenManager: tokens,
            sessionExpirationNotifier: SessionExpirationNotifier(),
            refresh: (_) {
              refreshStarted.complete();
              return refresh.future;
            },
          ),
        ),
      ]);
      final request = expectLater(dio.get<void>('/private'), cancelled);
      await refreshStarted.future;
      await tokens.establishSession(b);
      refresh.complete(a);
      await request;
      expect(sends, 1);
      expect(tokens.accessToken, 'B');
    },
  );

  test(
    'an already stamped queued request is rejected before dispatch',
    () async {
      final tokens = TokenManager(FakeTokenStorage());
      await tokens.establishSession(a);
      final revision = tokens.sessionRevision;
      await tokens.establishSession(b);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      addTearDown(() => dio.close(force: true));
      dio.interceptors.add(AuthInterceptor(tokens));
      dio.httpClientAdapter = _Adapter((_) async {
        fail('Stale request was dispatched');
      });
      await expectLater(
        dio.get<void>(
          '/private',
          options: Options(extra: {RequestExtraKeys.sessionRevision: revision}),
        ),
        cancelled,
      );
    },
  );

  test(
    'public successful responses remain independent of login changes',
    () async {
      final tokens = TokenManager(FakeTokenStorage());
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      addTearDown(() => dio.close(force: true));
      dio.interceptors.add(AuthInterceptor(tokens));
      dio.httpClientAdapter = _Adapter((options) async {
        expect(options.headers.containsKey('authorization'), isFalse);
        await tokens.establishSession(b);
        return ResponseBody.fromString('{}', 200);
      });
      expect(
        (await dio.get<void>(
          '/public',
          options: Options(extra: AuthenticationRequestExtras.publicAuth),
        )).statusCode,
        200,
      );
    },
  );
}

final class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final Future<ResponseBody> Function(RequestOptions) respond;
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => respond(options);
}
