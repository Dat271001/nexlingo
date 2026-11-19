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
    this.maxBodyLength,
    Stopwatch Function()? clock,
  }) : _clock = clock ?? Stopwatch.new;

  final AppLogger _logger;
  final bool enabled;
  final bool? useColors;
  final int? maxBodyLength;
  final Stopwatch Function() _clock;
  final _timers = Expando<Stopwatch>();
  final _secrets = Expando<Set<String>>();
  late final _formatter = NetworkLogFormatter(maxLength: maxBodyLength);
  bool get _active => !kReleaseMode && enabled;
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
        _remember(options, [
          options.uri.queryParametersAll,
          options.headers,
          options.data,
        ]);
        _write(_Kind.request, [
          '-> REQUEST ${_endpoint(options)}',
          'Request ID: ${_requestId(options)}',
          'Time: ${DateTime.now().toIso8601String()}',
          'Content-Type: ${_formatter.text(options.contentType ?? 'unspecified')}',
          'Query:\n${_body(options, options.uri.queryParametersAll)}',
          'Headers:\n${_body(options, options.headers)}',
          'Body:\n${_body(options, options.data)}',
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
        _remember(options, [
          response.headers.map,
          if (options.responseType != ResponseType.bytes) response.data,
        ]);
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
          'Headers:\n${_body(options, response.headers.map)}',
          'Response:\n${options.responseType == ResponseType.bytes ? '<Binary response>' : _body(options, response.data)}',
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
        if (!cancelled) {
          _remember(options, [
            options.uri.queryParametersAll,
            options.headers,
            options.data,
            err.response?.headers.map,
            if (options.responseType != ResponseType.bytes) err.response?.data,
          ]);
        }
        _write(cancelled ? _Kind.cancelled : _Kind.error, [
          cancelled
              ? '~ Request cancelled intentionally'
              : 'X API ERROR ${err.response?.statusCode ?? 'N/A'}',
          _endpoint(options),
          'Type: ${err.type.name}',
          if (!cancelled && options.extra['privatePayload'] != true)
            'Message: ${_formatter.text(err.message ?? _reason(err.type), secrets: _secrets[options] ?? const <String>{})}',
          'Duration: ${_duration(options)}',
          'Request ID: ${_requestId(options)}',
          if (!cancelled) ...[
            'Headers:\n${_body(options, err.response?.headers.map)}',
            'Response:\n${options.responseType == ResponseType.bytes ? '<Binary response>' : _body(options, err.response?.data)}',
          ],
        ]);
      });
    }
    handler.next(err);
  }

  void _remember(RequestOptions options, List<Object?> values) {
    final secrets = _secrets[options] ??= <String>{};
    for (final value in values) {
      secrets.addAll(_formatter.secretValues(value));
    }
  }

  String _body(RequestOptions options, Object? value) => _formatter.body(
    value,
    private: options.extra['privatePayload'] == true,
    secrets: _secrets[options] ?? const <String>{},
  );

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
