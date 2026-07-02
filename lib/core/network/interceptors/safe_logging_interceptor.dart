import 'package:dio/dio.dart';
import 'package:nexlingo/core/logging/app_logger.dart';

final class SafeLoggingInterceptor extends Interceptor {
  SafeLoggingInterceptor(this._logger);

  final AppLogger _logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.debug('${options.method} ${_sanitizeUri(options.uri)}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.debug(
      '${response.requestOptions.method} '
      '${_sanitizeUri(response.requestOptions.uri)} '
      '${response.statusCode}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning(
      '${err.requestOptions.method} '
      '${_sanitizeUri(err.requestOptions.uri)} '
      '${err.response?.statusCode ?? 'network-error'}',
    );
    handler.next(err);
  }

  String _sanitizeUri(Uri uri) {
    if (!uri.hasQuery) {
      return uri.toString();
    }
    return uri.replace(queryParameters: <String, String>{}).toString();
  }
}
