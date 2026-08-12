import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/network/interceptors/request_id_interceptor.dart';

void main() {
  test('adds X-Request-ID when absent', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..interceptors.add(
        RequestIdInterceptor(requestIdFactory: () => 'request-1'),
      );
    final adapter = _CapturingAdapter();
    dio.httpClientAdapter = adapter;

    await dio.get<void>('/ping');

    expect(adapter.lastHeaders['X-Request-ID'], 'request-1');
  });

  test('preserves existing X-Request-ID', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..interceptors.add(
        RequestIdInterceptor(requestIdFactory: () => 'generated'),
      );
    final adapter = _CapturingAdapter();
    dio.httpClientAdapter = adapter;

    await dio.get<void>(
      '/ping',
      options: Options(headers: <String, Object?>{'X-Request-ID': 'existing'}),
    );

    expect(adapter.lastHeaders['X-Request-ID'], 'existing');
  });
}

final class _CapturingAdapter implements HttpClientAdapter {
  Map<String, dynamic> lastHeaders = const <String, dynamic>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastHeaders = Map<String, dynamic>.from(options.headers);
    return ResponseBody.fromString('{}', 200);
  }

  @override
  void close({bool force = false}) {}
}
