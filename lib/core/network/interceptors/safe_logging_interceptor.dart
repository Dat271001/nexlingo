import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/network/expected_cancellation.dart';
import 'package:nexlingo/core/network/network_log_formatter.dart';

enum _Kind { request, success, warning, error, cancelled }

final class SafeLoggingInterceptor extends Interceptor {
  SafeLoggingInterceptor(
    this._logger, {
    this.enabled = true,
    this.useColors,
    this.maxBodyLength = 8000,
    Stopwatch Function()? clock,
  }) : _clock = clock ?? Stopwatch.new;

  final AppLogger _logger;
  final bool enabled;
  final bool? useColors;
  final int maxBodyLength;
  final Stopwatch Function() _clock;
  final _timers = Expando<Stopwatch>();
  late final _formatter = NetworkLogFormatter(maxLength: maxBodyLength);
  bool get _active => kDebugMode && enabled;
  late final bool _colors =
      useColors ??
      (const bool.hasEnvironment('NETWORK_LOG_COLORS')
          ? const bool.fromEnvironment('NETWORK_LOG_COLORS')
          : _supportsAnsi());

  static bool _supportsAnsi() {
    try {
      return stdout.supportsAnsiEscapes;
    } on Object {
      return false;
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_active) {
      _safe(() {
        _timers[options] = _clock()..start();
        final private = _private(options);
        _write(_Kind.request, [
          '-> REQUEST ${_endpoint(options)}',
          'Request ID: ${_requestId(options)}',
          'Time: ${DateTime.now().toIso8601String()}',
          'Content-Type: ${_formatter.text(options.contentType ?? 'unspecified')}',
          'Query:\n${_formatter.body(options.uri.queryParametersAll, private: private)}',
          'Headers:\n${_formatter.body(options.headers, private: private)}',
          'Body:\n${_formatter.body(options.data, private: private)}',
        ]);
      });
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (_active) {
      _safe(() {
        final status = response.statusCode ?? 0;
        final kind = status >= 200 && status < 300
            ? _Kind.success
            : status >= 300 && status < 400
            ? _Kind.warning
            : _Kind.error;
        final options = response.requestOptions;
        _write(kind, [
          '${kind == _Kind.success
              ? 'OK SUCCESS'
              : kind == _Kind.warning
              ? '! REDIRECT'
              : 'X API ERROR'} $status ${_endpoint(options)}',
          'Duration: ${_duration(options)}',
          'Request ID: ${_requestId(options)}',
          if (options.responseType == ResponseType.stream)
            'Timing: response headers only; stream not consumed',
          'Headers:\n${_formatter.body(response.headers.map, private: _private(options))}',
          'Response:\n${_formatter.body(response.data, private: _private(options))}',
        ]);
      });
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_active) {
      _safe(() {
        final options = err.requestOptions;
        final cancelled = isExpectedCancellation(err);
        _write(cancelled ? _Kind.cancelled : _Kind.error, [
          cancelled
              ? '~ Request cancelled intentionally'
              : 'X API ERROR ${err.response?.statusCode ?? 'N/A'}',
          _endpoint(options),
          'Type: ${err.type.name}',
          if (!cancelled) 'Message: ${_reason(err.type)}',
          'Duration: ${_duration(options)}',
          'Request ID: ${_requestId(options)}',
          if (!cancelled) ...[
            'Headers:\n${_formatter.body(err.response?.headers.map, private: _private(options))}',
            'Response:\n${_formatter.body(err.response?.data, private: _private(options))}',
          ],
        ]);
      });
    }
    handler.next(err);
  }

  bool _private(RequestOptions options) =>
      options.uri.path.startsWith('/api/v1/auth/oauth2/') ||
      options.uri.path == '/api/v1/notifications/token';

  String _reason(DioExceptionType type) => switch (type) {
    DioExceptionType.connectionTimeout => 'Connection timed out',
    DioExceptionType.sendTimeout => 'Sending timed out',
    DioExceptionType.receiveTimeout => 'Response timed out',
    DioExceptionType.connectionError => 'Connection unavailable',
    DioExceptionType.badCertificate => 'Certificate validation failed',
    DioExceptionType.badResponse =>
      'HTTP response rejected; see safe response below',
    DioExceptionType.cancel => 'Request cancelled intentionally',
    DioExceptionType.unknown => 'Unexpected network failure',
  };

  String _endpoint(RequestOptions options) =>
      '${_formatter.text(options.method)} ${_formatter.endpoint(options.uri)}';

  String _requestId(RequestOptions options) {
    for (final entry in options.headers.entries) {
      if (entry.key.toLowerCase() == 'x-request-id') {
        final value = entry.value;
        return value is String &&
                RegExp(r'^[A-Za-z0-9_-]{1,100}$').hasMatch(value)
            ? value
            : 'unavailable';
      }
    }
    return 'unavailable';
  }

  String _duration(RequestOptions options) {
    final timer = _timers[options];
    _timers[options] = null;
    timer?.stop();
    return timer == null ? 'unavailable' : '${timer.elapsedMilliseconds} ms';
  }

  void _write(_Kind kind, List<String> lines) {
    const border = '================================================';
    final color = switch (kind) {
      _Kind.request => 36,
      _Kind.success => 32,
      _Kind.warning => 33,
      _Kind.error => 31,
      _Kind.cancelled => 90,
    };
    // Reset each line so IDE prefixes/unrelated logs never inherit our color.
    final block = [
      border,
      ...lines.join('\n').split('\n'),
      border,
    ].map((line) => _colors ? '\x1B[${color}m$line\x1B[0m' : line).join('\n');
    switch (kind) {
      case _Kind.request || _Kind.cancelled:
        _logger.debug(block);
      case _Kind.success:
        _logger.info(block);
      case _Kind.warning:
        _logger.warning(block);
      case _Kind.error:
        _logger.error(block);
    }
  }

  void _safe(void Function() log) {
    try {
      log();
    } on Object {
      /* Diagnostics never interfere with transport. */
    }
  }
}
