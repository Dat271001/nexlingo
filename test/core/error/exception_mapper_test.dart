import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_exception.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';

void main() {
  group('ExceptionMapper', () {
    test('preserves AppException code and safe message', () {
      final failure = ExceptionMapper.toFailure(
        const AppException(
          code: AppErrorCode.validation,
          message: 'Invalid request',
        ),
      );

      expect(failure.code, AppErrorCode.validation);
      expect(failure.message, 'Invalid request');
    });

    test('maps Dio timeout to timeout failure', () {
      final failure = ExceptionMapper.toFailure(
        DioException.connectionTimeout(
          timeout: const Duration(seconds: 15),
          requestOptions: RequestOptions(path: '/lessons'),
        ),
      );

      expect(failure.code, AppErrorCode.timeout);
      expect(failure.message, isNot(contains('/lessons')));
    });

    test('maps Dio 401 and server responses to typed failures', () {
      final unauthorized = ExceptionMapper.toFailure(
        DioException.badResponse(
          statusCode: 401,
          requestOptions: RequestOptions(path: '/profile'),
          response: Response<void>(
            requestOptions: RequestOptions(path: '/profile'),
            statusCode: 401,
          ),
        ),
      );
      final server = ExceptionMapper.toFailure(
        DioException.badResponse(
          statusCode: 503,
          requestOptions: RequestOptions(path: '/profile'),
          response: Response<void>(
            requestOptions: RequestOptions(path: '/profile'),
            statusCode: 503,
          ),
        ),
      );

      expect(unauthorized.code, AppErrorCode.unauthorized);
      expect(server.code, AppErrorCode.server);
    });

    test('maps socket and parsing errors without leaking raw payloads', () {
      final socket = ExceptionMapper.toFailure(
        const SocketException('Failed host lookup: api.secret.test'),
      );
      final parsing = ExceptionMapper.toFailure(
        const FormatException('Unexpected token near accessToken=secret'),
      );

      expect(socket.code, AppErrorCode.networkUnavailable);
      expect(socket.message, isNot(contains('api.secret.test')));
      expect(parsing.code, AppErrorCode.parsing);
      expect(parsing.message, isNot(contains('accessToken=secret')));
    });
  });
}
