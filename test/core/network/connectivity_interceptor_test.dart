import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/di/modules/network_module.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/network/backend_connectivity.dart';
import 'package:nexlingo/core/network/network_config.dart';

import '../../helpers/fakes/fake_token_storage.dart';
import '../../helpers/network/fake_dio_adapter.dart';

final class _Module extends NetworkModule {}

void main() {
  const config = NetworkConfig(baseUrl: 'https://example.test');

  test(
    'parallel backend clients share preflight and send no HTTP offline',
    () async {
      final pending = Completer<List<ConnectivityResult>>();
      final started = Completer<void>();
      var checks = 0;
      final connectivity = BackendConnectivity(
        check: () {
          checks++;
          if (!started.isCompleted) started.complete();
          return pending.future;
        },
      );
      final factory = _Module().dioFactory(connectivity);
      final adapter = FakeDioAdapter(responseData: (_) => {});
      final clients = [factory.create(config), factory.create(config)];
      for (final dio in clients) {
        dio.httpClientAdapter = adapter;
        addTearDown(() => dio.close(force: true));
      }
      final failures = List.generate(6, (i) async {
        try {
          await clients[i % 2].get<dynamic>('/resource/$i');
          fail('Offline request must fail before dispatch');
        } on DioException catch (error) {
          return ExceptionMapper.toFailure(error);
        }
      });
      await started.future;
      await Future<void>.delayed(Duration.zero);
      expect(checks, 1);
      pending.complete([ConnectivityResult.none]);
      for (final failure in await Future.wait(failures)) {
        expect(failure.code, AppErrorCode.networkUnavailable);
      }
      expect(adapter.requests, isEmpty);
    },
  );

  test(
    'next explicit request rechecks and succeeds after reconnecting',
    () async {
      var interfaces = [ConnectivityResult.none];
      final connectivity = BackendConnectivity(check: () async => interfaces);
      final adapter = FakeDioAdapter(responseData: (_) => {'success': true});
      final dio = _Module().dioFactory(connectivity).create(config)
        ..httpClientAdapter = adapter;
      addTearDown(() => dio.close(force: true));
      await expectLater(
        dio.post<dynamic>('/submit'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, isEmpty);
      interfaces = [ConnectivityResult.wifi];
      await dio.post<dynamic>('/submit');
      expect(adapter.requests, hasLength(1));
    },
  );

  for (final result in [
    <ConnectivityResult>[],
    [ConnectivityResult.none, ConnectivityResult.mobile],
    null,
  ]) {
    test(
      'unknown or usable connectivity does not block HTTP: $result',
      () async {
        final connectivity = BackendConnectivity(
          check: () async {
            if (result == null) throw StateError('platform unavailable');
            return result;
          },
        );
        final adapter = FakeDioAdapter(responseData: (_) => {});
        final dio = _Module().dioFactory(connectivity).create(config)
          ..httpClientAdapter = adapter;
        addTearDown(() => dio.close(force: true));
        await dio.get<dynamic>('/resource');
        expect(adapter.requests, hasLength(1));
      },
    );
  }

  test('online HTTP failures retain server classification', () async {
    final connectivity = BackendConnectivity(
      check: () async => [ConnectivityResult.wifi],
    );
    final dio = _Module().dioFactory(connectivity).create(config);
    addTearDown(() => dio.close(force: true));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response<dynamic>(
                requestOptions: options,
                statusCode: 503,
              ),
            ),
          );
        },
      ),
    );
    try {
      await dio.get<dynamic>('/resource');
      fail('Expected server failure');
    } on DioException catch (error) {
      expect(ExceptionMapper.toFailure(error).code, AppErrorCode.server);
    }
  });

  test(
    'account replacement during preflight cannot send as the new account',
    () async {
      final started = Completer<void>();
      final pending = Completer<List<ConnectivityResult>>();
      final connectivity = BackendConnectivity(
        check: () {
          started.complete();
          return pending.future;
        },
      );
      final tokens = TokenManager(FakeTokenStorage());
      await tokens.establishSession(
        const TokenPair(accessToken: 'A', refreshToken: 'A-refresh'),
      );
      final adapter = FakeDioAdapter(responseData: (_) => {});
      final dio =
          _Module()
              .dioFactory(connectivity)
              .create(config, tokenManager: tokens)
            ..httpClientAdapter = adapter;
      addTearDown(() => dio.close(force: true));
      final result = expectLater(
        dio.post<dynamic>('/submit'),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      await started.future;
      await tokens.establishSession(
        const TokenPair(accessToken: 'B', refreshToken: 'B-refresh'),
      );
      pending.complete([ConnectivityResult.wifi]);
      await result;
      expect(adapter.requests, isEmpty);
    },
  );

  test(
    'cancelling while checking connectivity never sends the request',
    () async {
      final started = Completer<void>();
      final pending = Completer<List<ConnectivityResult>>();
      final connectivity = BackendConnectivity(
        check: () {
          started.complete();
          return pending.future;
        },
      );
      final adapter = FakeDioAdapter(responseData: (_) => {});
      final dio = _Module().dioFactory(connectivity).create(config)
        ..httpClientAdapter = adapter;
      addTearDown(() => dio.close(force: true));
      final token = CancelToken();
      final result = expectLater(
        dio.post<dynamic>('/submit', cancelToken: token),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      await started.future;
      token.cancel();
      pending.complete([ConnectivityResult.wifi]);
      await result;
      await Future<void>.delayed(Duration.zero);
      expect(adapter.requests, isEmpty);
    },
  );
}
