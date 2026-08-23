import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:nexlingo/core/logging/app_logger.dart';

final class SafeLoggingInterceptor extends Interceptor {
  SafeLoggingInterceptor(this._logger);

  static const String _redacted = '[REDACTED]';
  static const Set<String> _sensitiveKeys = <String>{
    'authorization',
    'accesstoken',
    'refreshtoken',
    'password',
    'oldpassword',
    'newpassword',
    'confirmpassword',
    'token',
  };

  final AppLogger _logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.debug(
      '-> ${options.method} ${_sanitizeUri(options.uri)} '
      'headers=${_summarizeData(options.headers)} '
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
      '${response.statusCode} headers=${_summarizeData(response.headers.map)} '
      'body=${_summarizeData(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning(
      '!! ${err.requestOptions.method} '
      '${_sanitizeUri(err.requestOptions.uri)} '
      '${err.response?.statusCode ?? 'network-error'} '
      'error=${err.type.name} '
      'requestHeaders=${_summarizeData(err.requestOptions.headers)} '
      'responseHeaders=${_summarizeData(err.response?.headers.map)} '
      'body=${_summarizeData(err.response?.data)}',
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
      return _summarizeFormData(data);
    }
    try {
      return _truncate(jsonEncode(_redact(data)));
    } on Object {
      return _truncate(_redact(data).toString());
    }
  }

  String _summarizeFormData(FormData data) {
    final fields = data.fields
        .map(
          (field) =>
              '${field.key}=${_isSensitiveKey(field.key) ? _redacted : _redact(field.value)}',
        )
        .join(', ');
    final files = data.files
        .map(
          (file) =>
              '${file.key}=${_isSensitiveKey(file.key) ? _redacted : file.value.filename ?? 'file'}',
        )
        .join(', ');
    return _truncate('FormData(fields=[$fields], files=[$files])');
  }

  Object? _redact(Object? value) {
    if (value is Map) {
      return Map<Object?, Object?>.fromEntries(
        value.entries.map((entry) {
          final key = entry.key;
          return MapEntry<Object?, Object?>(
            key,
            key is String && _isSensitiveKey(key)
                ? _redacted
                : _redact(entry.value),
          );
        }),
      );
    }
    if (value is Iterable) {
      return value.map(_redact).toList(growable: false);
    }
    return value;
  }

  bool _isSensitiveKey(String key) =>
      _sensitiveKeys.contains(key.toLowerCase());

  String _truncate(String value) {
    const maxLength = 2400;
    if (value.length <= maxLength) {
      return value;
    }
    return '${value.substring(0, maxLength)}...<truncated>';
  }
}
