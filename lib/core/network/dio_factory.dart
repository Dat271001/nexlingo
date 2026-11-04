import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/network/backend_connectivity.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/core/network/interceptors/connectivity_interceptor.dart';
import 'package:nexlingo/core/network/network_config.dart';

final class DioFactory {
  const DioFactory({this.connectivity});

  final BackendConnectivity? connectivity;

  Dio create(NetworkConfig config, {TokenManager? tokenManager}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        sendTimeout: config.sendTimeout,
        receiveTimeout: config.receiveTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: const <String, Object?>{
          Headers.acceptHeader: Headers.jsonContentType,
        },
      ),
    );
    // Bind the originating account before the asynchronous connectivity check.
    if (tokenManager != null) {
      dio.interceptors.add(AuthInterceptor(tokenManager));
    }
    if (connectivity case final connectivity?) {
      dio.interceptors.add(ConnectivityInterceptor(connectivity, tokenManager));
    }
    return dio;
  }
}
