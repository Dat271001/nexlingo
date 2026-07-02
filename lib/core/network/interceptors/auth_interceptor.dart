import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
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

    final accessToken = _tokenManager.accessToken;
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }
}
