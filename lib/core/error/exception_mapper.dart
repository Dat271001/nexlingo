import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_exception.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';

abstract final class ExceptionMapper {
  static AppFailure toFailure(Object error) {
    CrashReporting.instance.record(error, null, origin: CrashOrigin.repository);
    return switch (error) {
      AppException() => AppFailure(
        code: error.code,
        message: error.message,
        cause: error,
      ),
      DioException() => _mapDioException(error),
      SocketException() => AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'Network connection is unavailable',
        cause: error,
      ),
      FormatException() => AppFailure(
        code: AppErrorCode.parsing,
        message: 'Response data could not be parsed',
        cause: error,
      ),
      PlatformException() => AppFailure(
        code: AppErrorCode.unknown,
        message: 'Platform operation failed',
        cause: error,
      ),
      _ => AppFailure(
        code: AppErrorCode.unknown,
        message: 'Unexpected application error',
        cause: error,
      ),
    };
  }

  static AppFailure _mapDioException(DioException error) {
    if (error.type == DioExceptionType.cancel && error.error is AppException) {
      return toFailure(error.error!);
    }
    final statusCode = error.response?.statusCode;
    if (_isTimeout(error.type)) {
      return AppFailure(
        code: AppErrorCode.timeout,
        message: 'The request timed out',
        cause: error,
      );
    }
    if (_isNetworkUnavailable(error)) {
      return AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'Network connection is unavailable',
        cause: error,
      );
    }
    if (statusCode == 400 || statusCode == 409 || statusCode == 422) {
      return AppFailure(
        code: AppErrorCode.validation,
        message: 'The request could not be validated',
        cause: error,
      );
    }
    if (statusCode == 401) {
      return AppFailure(
        code: AppErrorCode.unauthorized,
        message: 'Authentication is required',
        cause: error,
      );
    }
    if (statusCode == 403) {
      return AppFailure(
        code: AppErrorCode.unauthorized,
        message: 'You are not allowed to perform this action',
        cause: error,
      );
    }
    if (statusCode == 429) {
      return AppFailure(
        code: AppErrorCode.server,
        message: 'The server could not complete the request',
        cause: error,
      );
    }
    if (statusCode != null && statusCode >= 500) {
      return AppFailure(
        code: AppErrorCode.server,
        message: 'The server could not complete the request',
        cause: error,
      );
    }
    return AppFailure(
      code: AppErrorCode.unknown,
      message: 'The request could not be completed',
      cause: error,
    );
  }

  static bool _isTimeout(DioExceptionType type) {
    return type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout;
  }

  static bool _isNetworkUnavailable(DioException error) {
    return error.type == DioExceptionType.connectionError ||
        error.error is SocketException;
  }
}
