import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/network/backend_connectivity.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';

final class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor(this.connectivity, [this.tokenManager]);

  final BackendConnectivity connectivity;
  final TokenManager? tokenManager;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final connected = await connectivity.canDispatch();
    final tokens = tokenManager;
    if (tokens != null && AuthInterceptor.isStale(options, tokens)) {
      handler.reject(AuthInterceptor.staleSession(options));
    } else if (connected) {
      handler.next(options);
    } else {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'Network connection is unavailable',
        ),
      );
    }
  }
}
