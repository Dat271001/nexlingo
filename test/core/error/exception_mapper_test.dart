import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_exception.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';

void main() {
  group('ExceptionMapper', () {
    test('stale-session cancellation retains its safe auth failure', () {
      final failure = ExceptionMapper.toFailure(
        AuthInterceptor.staleSession(RequestOptions(path: '/private')),
      );
      expect(failure.code, AppErrorCode.unauthorized);
      expect(failure.message, 'The originating session is no longer active.');
      expect(failure.cause, isA<AppException>());
    });

    test('ordinary cancellation is not misclassified as session expiry', () {
      final failure = ExceptionMapper.toFailure(
        DioException(
          requestOptions: RequestOptions(path: '/private'),
          type: DioExceptionType.cancel,
        ),
      );
      expect(failure.code, AppErrorCode.unknown);
    });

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

    test('maps backend validation status codes to validation failure', () {
      for (final statusCode in <int>[400, 409, 422]) {
        final failure = ExceptionMapper.toFailure(
          DioException.badResponse(
            statusCode: statusCode,
            requestOptions: RequestOptions(path: '/api/v1/auth/register'),
            response: Response<Map<String, Object?>>(
              requestOptions: RequestOptions(path: '/api/v1/auth/register'),
              statusCode: statusCode,
              data: <String, Object?>{'message': 'Email already exists'},
            ),
          ),
        );

        expect(failure.code, AppErrorCode.validation);
        expect(failure.message, isNot(contains('Email already exists')));
      }
    });

    test('maps forbidden and rate-limited responses to approved codes', () {
      final forbidden = ExceptionMapper.toFailure(
        DioException.badResponse(
          statusCode: 403,
          requestOptions: RequestOptions(path: '/api/v1/auth/change-password'),
          response: Response<void>(
            requestOptions: RequestOptions(
              path: '/api/v1/auth/change-password',
            ),
            statusCode: 403,
          ),
        ),
      );
      final rateLimited = ExceptionMapper.toFailure(
        DioException.badResponse(
          statusCode: 429,
          requestOptions: RequestOptions(path: '/api/v1/auth/login'),
          response: Response<void>(
            requestOptions: RequestOptions(path: '/api/v1/auth/login'),
            statusCode: 429,
          ),
        ),
      );

      expect(forbidden.code, AppErrorCode.unauthorized);
      expect(rateLimited.code, AppErrorCode.server);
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
