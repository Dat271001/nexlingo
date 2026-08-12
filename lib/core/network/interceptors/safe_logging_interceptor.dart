import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:nexlingo/core/logging/app_logger.dart';

final class SafeLoggingInterceptor extends Interceptor {
  SafeLoggingInterceptor(this._logger);

  final AppLogger _logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.debug(
      '-> ${options.method} ${_sanitizeUri(options.uri)} '
      'body=${_summarizeData(options.data)}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.debug(
      '<- ${response.requestOptions.method} '
      '${_sanitizeUri(response.requestOptions.uri)} '
      '${response.statusCode} body=${_summarizeData(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning(
      '!! ${err.requestOptions.method} '
      '${_sanitizeUri(err.requestOptions.uri)} '
      '${err.response?.statusCode ?? 'network-error'} '
      'error=${err.type.name} body=${_summarizeData(err.response?.data)}',
    );
    handler.next(err);
  }

  String _sanitizeUri(Uri uri) {
    if (!uri.hasQuery) {
      return uri.toString();
    }
    return uri.replace(queryParameters: <String, String>{}).toString();
  }

  String _summarizeData(Object? data) {
    if (data == null) {
      return 'null';
    }
    if (data is FormData) {
      final fields = data.fields
          .map((field) => '${field.key}=${field.value}')
          .join(', ');
      final files = data.files
          .map((file) => '${file.key}=${file.value.filename ?? 'file'}')
          .join(', ');
      return _truncate('FormData(fields=[$fields], files=[$files])');
    }
    try {
      return _truncate(jsonEncode(data));
    } on Object {
      return _truncate(data.toString());
    }
  }

  String _truncate(String value) {
    const maxLength = 2400;
    if (value.length <= maxLength) {
      return value;
    }
    return '${value.substring(0, maxLength)}...<truncated>';
  }
}
