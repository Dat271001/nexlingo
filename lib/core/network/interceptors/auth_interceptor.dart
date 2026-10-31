import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_exception.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';

final class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenManager);

  final TokenManager _tokenManager;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[RequestExtraKeys.skipAuthentication] == true) {
      handler.next(options);
      return;
    }

    // Keep the original owner when Dio dispatches this request again.
    options.extra.putIfAbsent(
      RequestExtraKeys.sessionRevision,
      () => _tokenManager.sessionRevision,
    );
    if (isStale(options, _tokenManager)) {
      handler.reject(staleSession(options));
      return;
    }
    final accessToken = _tokenManager.accessToken;
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (isStale(response.requestOptions, _tokenManager)) {
      handler.reject(staleSession(response.requestOptions));
      return;
    }
    handler.next(response);
  }

  static bool isStale(RequestOptions options, TokenManager tokens) =>
      options.extra[RequestExtraKeys.skipAuthentication] != true &&
      options.extra[RequestExtraKeys.sessionRevision] != tokens.sessionRevision;

  static DioException staleSession(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.cancel,
    error: const AppException(
      code: AppErrorCode.unauthorized,
      message: 'The originating session is no longer active.',
    ),
    message: 'The originating session is no longer active.',
  );
}
