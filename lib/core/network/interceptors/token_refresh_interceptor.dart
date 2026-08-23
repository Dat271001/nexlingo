import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';

final class TokenRefreshInterceptor extends Interceptor {
  TokenRefreshInterceptor({
    required Dio dio,
    required TokenManager tokenManager,
    required TokenRefreshCoordinator refreshCoordinator,
  }) : _dio = dio,
       _tokenManager = tokenManager,
       _refreshCoordinator = refreshCoordinator;

  final Dio _dio;
  final TokenManager _tokenManager;
  final TokenRefreshCoordinator _refreshCoordinator;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;
    final requestOptions = err.requestOptions;
    final shouldAttemptRefresh =
        response?.statusCode == 401 &&
        requestOptions.extra[RequestExtraKeys.skipAuthentication] != true &&
        requestOptions.extra[RequestExtraKeys.skipTokenRefresh] != true &&
        requestOptions.extra[RequestExtraKeys.hasBeenRetried] != true &&
        _canRetryAfterRefresh(requestOptions);

    if (!shouldAttemptRefresh) {
      handler.next(err);
      return;
    }

    try {
      final tokenPair = await _refreshCoordinator.refreshOnce();
      requestOptions.extra[RequestExtraKeys.hasBeenRetried] = true;
      requestOptions.headers['authorization'] =
          'Bearer ${tokenPair.accessToken}';
      final latestAccessToken = _tokenManager.accessToken;
      if (latestAccessToken != null) {
        requestOptions.headers['authorization'] = 'Bearer $latestAccessToken';
      }
      final retryResponse = await _dio.fetch<dynamic>(requestOptions);
      handler.resolve(retryResponse);
    } catch (_) {
      handler.next(err);
    }
  }

  bool _canRetryAfterRefresh(RequestOptions options) {
    final method = options.method.toUpperCase();
    if (_idempotentMethods.contains(method)) {
      return true;
    }
    if (options.extra[RequestExtraKeys.allowTokenRefreshRetry] != true) {
      return false;
    }
    final idempotencyKey =
        options.headers['idempotency-key'] ??
        options.headers['Idempotency-Key'];
    return idempotencyKey is String && idempotencyKey.trim().isNotEmpty;
  }

  static const Set<String> _idempotentMethods = <String>{
    'GET',
    'HEAD',
    'OPTIONS',
    'PUT',
    'DELETE',
  };
}
