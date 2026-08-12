import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';

import '../../helpers/fakes/fake_token_storage.dart';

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
