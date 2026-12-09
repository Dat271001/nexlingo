import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/network/interceptors/safe_logging_interceptor.dart';
import 'package:nexlingo/core/network/network_log_formatter.dart';

void main() {
  test(
    'private chat payloads never appear in debug request, response or error logs',
    () async {
      for (final status in [200, 403]) {
        final logger = _RecordingLogger();
        final dio = _dio(
          logger,
          statusCode: status,
          responseData: {
            'content': 'PRIVATE_CHAT_RESPONSE',
            'attachmentUrl': 'https://images.example.com/private.png',
            'ticket': 'PRIVATE_TICKET',
          },
        );
        try {
          await dio.post<void>(
            '/api/v1/chat/conversations/1/messages',
            data: {
              'content': 'PRIVATE_CHAT_REQUEST',
              'attachmentUrl': 'https://images.example.com/draft.png',
            },
            options: Options(extra: {'privatePayload': true}),
          );
        } on DioException {
          expect(status, 403);
        }
        final output = logger.messages.join();
        expect(output, isNot(contains('PRIVATE_CHAT')));
        expect(output, isNot(contains('PRIVATE_TICKET')));
        expect(output, isNot(contains('images.example.com')));
        expect(output, contains('[REDACTED]'));
        dio.close();
      }
      expect(
        const NetworkLogFormatter().body({'ticket': 'SECRET_WS_TICKET'}),
        isNot(contains('SECRET_WS_TICKET')),
      );
    },
  );
  for (final endpoint in [
    'register',
    'register/verify',
    'register/resend-otp',
    'verify-reset-otp',
    'forgot-password',
    'reset-password',
  ]) {
    for (final status in [200, 429]) {
      test(
        '$endpoint $status shows diagnostics but hides credentials and echoes',
        () async {
          const secret = 'private-credential';
          const email = 'learner@example.test';
          final logger = _RecordingLogger();
          final dio = _dio(
            logger,
            statusCode: status,
            responseData: {
              'code': 4001,
              'message': 'Request rejected: $secret',
              'email': email,
            },
          );
          try {
            await dio.post<void>(
              '/api/v1/auth/$endpoint',
              queryParameters: {'email': email},
              data: {
                'token': secret,
                'password': secret,
                'otp': '012345',
                'email': email,
              },
            );
          } on DioException {
            expect(status, 429);
          }
          expect(logger.messages.join(), isNot(contains(secret)));
          expect(logger.messages.join(), contains('[REDACTED]'));
          expect(logger.messages.join(), contains(email));
          expect(logger.messages.join(), contains('Request rejected:'));
          expect(logger.messages.join(), contains('4001'));
          expect(logger.messages.join(), isNot(contains('012345')));
          dio.close();
        },
      );
    }
  }
  test(
    'notification token endpoints suppress token body/query and response echo',
    () async {
      final logger = _RecordingLogger();
      final dio = _dio(
        logger,
        statusCode: 200,
        responseData: {'message': 'private-fcm-token'},
      );
      await dio.post<void>(
        '/api/v1/notifications/token',
        data: {'token': 'private-fcm-token', 'deviceType': 'ANDROID'},
      );
      await dio.delete<void>(
        '/api/v1/notifications/token',
        queryParameters: {'token': 'private-fcm-token'},
      );
      expect(logger.messages.join('\n'), isNot(contains('private-fcm-token')));
      expect(logger.messages.join('\n'), contains('[REDACTED]'));
      dio.close();
    },
  );
  for (final status in [200, 401, 500]) {
    test(
      'logout JSON and captured bearer stay redacted for status $status',
      () async {
        final logger = _RecordingLogger();
        final dio = _dio(
          logger,
          statusCode: status,
          responseData: {'message': 'synthetic-refresh-secret'},
        );
        try {
          await dio.post<void>(
            '/api/v1/auth/logout',
            data: {'refreshToken': 'synthetic-refresh-secret'},
            options: Options(
              headers: {'authorization': 'Bearer synthetic-access-secret'},
            ),
          );
        } on DioException {
          // Include backend failure diagnostics in the redaction check.
        }
        expect(logger.messages, isNotEmpty);
        expect(
          logger.messages.join(),
          isNot(contains('synthetic-refresh-secret')),
        );
        expect(
          logger.messages.join(),
          isNot(contains('synthetic-access-secret')),
        );
        dio.close();
      },
    );
  }

  test('disabled logging never starts timing or inspects data', () {
    final logger = _RecordingLogger();
    final interceptor = SafeLoggingInterceptor(
      logger,
      enabled: false,
      clock: () => throw StateError('must not run'),
    );
    final request = RequestOptions(path: '/safe', data: _Opaque());
    interceptor.onRequest(request, RequestInterceptorHandler());
    interceptor.onResponse(
      Response<void>(requestOptions: request, statusCode: 200),
      ResponseInterceptorHandler(),
    );
    interceptor.onError(
      DioException(requestOptions: request, type: DioExceptionType.cancel),
      _ErrorHandler(),
    );
    expect(logger.messages, isEmpty);
  });

  test(
    'default logs preserve long JSON, all rows and ordinary integer lists',
    () async {
      final logger = _RecordingLogger();
      final description = List.filled(1500, 'Readable sentence. ').join();
      final dio = _dio(
        logger,
        responseData: {
          'description': description,
          'content': List.generate(500, (i) => {'id': i, 'title': 'Lesson $i'}),
          'scores': [10, 20, 30],
          'resetToken': 'private-reset-grant',
          'message': 'Invalid grant private-reset-grant',
        },
      );
      await dio.get<void>('/api/v1/catalog');
      final output = logger.messages.join();
      expect(output, contains(description));
      expect(output, contains('Lesson 499'));
      expect(output, contains('30'));
      expect(output, isNot(contains('TRUNCATED')));
      expect(output, isNot(contains('private-reset-grant')));
      expect(output, contains('Invalid grant [REDACTED]'));
      dio.close();
    },
  );

  test('long serialized JSON still redacts nested secrets before logging', () {
    const formatter = NetworkLogFormatter();
    final source = jsonEncode({
      'items': List.generate(100, (i) => {'name': 'Item $i'}),
      'nested': {'password': 'private-password', 'otp': '098765'},
      'message': 'OTP 098765 is invalid',
    });
    final result = formatter.body(source);
    expect(result, contains('Item 99'));
    expect(result, isNot(contains('private-password')));
    expect(result, isNot(contains('098765')));
    expect(result, contains('OTP [REDACTED] is invalid'));
    expect(result, isNot(contains('TRUNCATED')));
  });

  for (final status in [200, 302, 400, 500]) {
    test('status $status has distinct level and ANSI color', () async {
      final logger = _RecordingLogger();
      final dio = _dio(
        logger,
        statusCode: status,
        responseData: {'code': 4000, 'message': 'Submission ID required'},
        useColors: true,
      );
      dio.options.validateStatus = (code) => code != null && code < 400;
      try {
        await dio.get<void>('/api/test');
      } on DioException {
        /* Logged response. */
      }
      expect(logger.messages.first, contains('\x1B[36m'));
      final expectedColor = status == 200
          ? 32
          : status == 302
          ? 33
          : 31;
      expect(logger.messages.last, contains('\x1B[${expectedColor}m'));
      expect(logger.messages.last, contains('Duration:'));
      expect(logger.messages.last, contains('"code": 4000'));
      expect(logger.messages.last, contains('Submission ID required'));
      if (status == 200) expect(logger.infos, hasLength(1));
      if (status == 302) expect(logger.warnings, hasLength(1));
      if (status >= 400) expect(logger.errors, hasLength(1));
      dio.close();
    });
  }

  test(
    'cancel is debug only without stack/body or red color, including OAuth',
    () {
      final logger = _RecordingLogger();
      final interceptor = SafeLoggingInterceptor(logger, useColors: true);
      final request = RequestOptions(path: '/api/v1/auth/oauth2/exchange');
      interceptor.onError(
        DioException(
          requestOptions: request,
          type: DioExceptionType.cancel,
          message: 'private-reason',
          response: Response<dynamic>(
            requestOptions: request,
            data: {'message': 'private-body'},
          ),
        ),
        _ErrorHandler(),
      );
      expect(logger.messages.single, contains('cancelled intentionally'));
      expect(logger.messages.single, isNot(contains('private')));
      expect(logger.messages.single, isNot(contains('\x1B[31m')));
      expect(logger.errors, isEmpty);
      expect(logger.warnings, isEmpty);
    },
  );

  test(
    'overlapping requests retain independent duration and original request IDs',
    () {
      final logger = _RecordingLogger();
      final firstClock = _Clock();
      final secondClock = _Clock();
      when(() => firstClock.elapsedMilliseconds).thenReturn(428);
      when(() => secondClock.elapsedMilliseconds).thenReturn(17);
      final clocks = [firstClock, secondClock].iterator;
      final interceptor = SafeLoggingInterceptor(
        logger,
        useColors: false,
        clock: () {
          clocks.moveNext();
          return clocks.current;
        },
      );
      final a = RequestOptions(path: '/a', headers: {'X-Request-ID': 'req-a'});
      final b = RequestOptions(path: '/b', headers: {'x-request-id': 'req-b'});
      interceptor.onRequest(a, RequestInterceptorHandler());
      interceptor.onRequest(b, RequestInterceptorHandler());
      interceptor.onResponse(
        Response<void>(requestOptions: b, statusCode: 200),
        ResponseInterceptorHandler(),
      );
      interceptor.onResponse(
        Response<void>(requestOptions: a, statusCode: 200),
        ResponseInterceptorHandler(),
      );
      expect(logger.infos.first, contains('17 ms'));
      expect(logger.infos.first, contains('req-b'));
      expect(logger.infos.last, contains('428 ms'));
      expect(logger.infos.last, contains('req-a'));
      expect(logger.messages.join(), isNot(contains('\x1B')));
      expect(a.extra, isEmpty);
      verify(() => firstClock.start()).called(1);
      verify(() => secondClock.start()).called(1);
      verify(() => firstClock.stop()).called(1);
      verify(() => secondClock.stop()).called(1);
    },
  );

  test(
    'recursive aliases, JSON strings, cookies and signed URLs redact safely',
    () {
      const formatter = NetworkLogFormatter();
      const secret = 'private-credential';
      final value = {
        for (final key in [
          'Authorization',
          'clientSecret',
          'secret',
          'api_key',
          'Cookie',
          'set-cookie',
          'old_password',
          'access_token',
          'refresh-token',
          'otp',
          'code',
          'vnp_SecureHash',
          'vnp_TxnRef',
        ])
          key: secret,
        'nested': [
          {'json': '{"newPassword":"$secret"}'},
        ],
        'location':
            'https://user:$secret@example.test/payment?code=$secret#token=$secret',
        'message': 'Bearer $secret',
        'nestedPlainText': 'bad request password=$secret',
        'embeddedUrl':
            'Redirect to https://example.test/pay?signature=$secret#secret',
      };
      final output = formatter.body(value);
      expect(output, isNot(contains(secret)));
      expect(output, isNot(contains('user:')));
      expect(output, contains('[REDACTED]'));
      expect(value['clientSecret'], secret);
    },
  );

  test(
    'binary multipart and streams are summarized without reading or finalizing',
    () {
      const formatter = NetworkLogFormatter();
      expect(
        formatter.body(Uint8List.fromList([82, 73, 70, 70])),
        contains('Binary: 4 bytes'),
      );
      final file = MultipartFile.fromBytes(
        [82, 73],
        filename: 'private-file.wav',
        contentType: DioMediaType('audio', 'wav'),
      );
      final form = FormData.fromMap({
        'file': file,
        'password': 'private-password',
      });
      final output = formatter.body(form);
      expect(output, contains('MultipartFile'));
      expect(output, contains('audio/wav'));
      expect(output, contains('"bytes": 2'));
      expect(output, isNot(contains('private-')));
      expect(form.isFinalized, false);
      expect(file.isFinalized, false);
      expect(
        formatter.body(const Stream<List<int>>.empty()),
        contains('not read'),
      );
    },
  );

  test(
    'large/cyclic/opaque content is bounded and short errors remain readable',
    () {
      const formatter = NetworkLogFormatter(maxLength: 256);
      final cyclic = <String, Object?>{};
      cyclic['self'] = cyclic;
      expect(formatter.body(cyclic), contains('TRUNCATED'));
      final output = formatter.body(
        List.generate(
          10000,
          (i) => {'name': 'Normal item $i', 'password': 'private'},
        ),
      );
      expect(output.length, lessThan(350));
      expect(output, contains('TRUNCATED'));
      expect(output, isNot(contains('private')));
      expect(
        formatter.body({'code': 4000, 'message': 'Submission ID required'}),
        contains('Submission ID required'),
      );
      expect(formatter.body(_Opaque()), contains('payload omitted'));
      expect(formatter.body('password=private'), isNot(contains('private')));
      expect(
        formatter.body({'encoded': List.filled(500, 'A').join()}),
        contains('Encoded payload'),
      );
      expect(
        formatter.body({'message': '\x1B[31mforged\nline'}),
        isNot(contains('\x1B')),
      );
    },
  );
  test(
    'OAuth logs suppress code tokens headers and echoed server errors',
    () async {
      const secret = 'private-one-time-code-and-token';
      for (final status in [200, 400]) {
        final logger = _RecordingLogger();
        final dio = _dio(
          logger,
          statusCode: status,
          responseData: {
            'message': secret,
            'accessToken': secret,
            'refreshToken': secret,
          },
        );
        try {
          await dio.post<void>(
            '/api/v1/auth/oauth2/exchange',
            data: {'code': secret},
            options: Options(headers: {'Authorization': secret}),
          );
        } on DioException {
          /* Error-body redaction is part of this check. */
        }
        expect(_containsNoSecrets(logger.messages, [secret]), isTrue);
        expect(_containsRedaction(logger.messages), isTrue);
        dio.close();
      }
    },
  );
  test('Speaking catalog debug logs show query and scenario JSON', () async {
    final logger = _RecordingLogger();
    final dio = _dio(
      logger,
      responseData: {
        'data': {
          'content': [
            {'id': 12, 'titleEn': 'At the cafe', 'cefrLevel': 'A1'},
          ],
        },
      },
    );
    await dio.get<void>(
      '/api/v1/speaking-scenarios',
      queryParameters: {'page': 0, 'size': 20, 'isActive': true},
      options: Options(headers: {'Authorization': 'Bearer private-token'}),
    );
    final output = logger.messages.join();
    expect(output, contains('"page": [\n    "0"'));
    expect(output, contains('"size": [\n    "20"'));
    expect(output, contains('"isActive": [\n    "true"'));
    expect(output, contains('"titleEn": "At the cafe"'));
    expect(output, contains('"cefrLevel": "A1"'));
    expect(output, contains('"Authorization": "[REDACTED]"'));
    expect(output, isNot(contains('private-token')));
    dio.close();
  });
  for (final endpoint in [
    '/api/v1/speaking-session/42/text-input',
    '/api/v1/speaking-session/42/audio-input',
    '/api/v1/speaking-session/42/stream-response',
    '/api/v1/speaking-session/42/turns/8/audio',
    '/api/v1/speaking-session/42/turns/8/retry',
    '/api/v1/speaking-scenarios',
  ]) {
    test(
      'Speaking debug JSON is visible but credentials stay redacted: $endpoint',
      () async {
        const secret = 'private-credential';
        for (final code in [202, 500]) {
          final logger = _RecordingLogger();
          final dio = _dio(
            logger,
            statusCode: code,
            responseData: {
              'data': {
                'transcriptText': 'Example conversation response',
                'accessToken': secret,
              },
              'message': 'Example backend message',
            },
          );
          try {
            await dio.post<void>(
              endpoint,
              data: {'transcript': 'Example conversation request'},
              options: Options(
                headers: {
                  'Authorization': 'Bearer $secret',
                  'Idempotency-Key': secret,
                  'X-Request-ID': 'req-safe-123',
                },
              ),
            );
          } on DioException {
            expect(code, 500);
          }
          expect(logger.messages.join(), isNot(contains(secret)));
          expect(
            logger.messages.join(),
            contains('Example conversation request'),
          );
          expect(
            logger.messages.join(),
            contains('Example conversation response'),
          );
          expect(logger.messages.join(), contains('Example backend message'));
          expect(logger.messages.join(), contains('req-safe-123'));
          expect(logger.messages.join(), contains('[REDACTED]'));
          dio.close();
        }
      },
    );
  }

  test(
    'Speaking multipart filenames and byte responses are never serialized',
    () async {
      const secret = 'private-recording-name';
      final logger = _RecordingLogger();
      final dio = _dio(logger, responseData: 'private-response');
      await dio.post<List<int>>(
        '/api/v1/speaking-session/42/audio-input',
        data: FormData.fromMap({
          'transcript': 'Example recording transcript',
          'file': MultipartFile.fromBytes([91, 82, 83, 84], filename: secret),
        }),
        options: Options(responseType: ResponseType.bytes),
      );
      expect(logger.messages.join(), isNot(contains(secret)));
      expect(logger.messages.join(), contains('Example recording transcript'));
      expect(logger.messages.join(), contains('MultipartFile'));
      expect(logger.messages.join(), isNot(contains('private-response')));
      expect(logger.messages.join(), isNot(contains('91,82')));
      dio.close();
    },
  );

  test('Speaking SSE response remains unread by logging', () async {
    final logger = _RecordingLogger();
    final dio = _dio(logger, responseData: 'private-stream-content');
    final response = await dio.get<ResponseBody>(
      '/api/v1/speaking-session/42/stream-response',
      options: Options(responseType: ResponseType.stream),
    );
    final bytes = await response.data!.stream.expand((e) => e).toList();
    expect(utf8.decode(bytes), contains('private-stream-content'));
    expect(logger.messages.join(), isNot(contains('private-stream-content')));
    dio.close();
  });

  test(
    'redacts authorization and sensitive query values but keeps safe query context',
    () async {
      const headerSecret = 'header-secret';
      const querySecret = 'query-secret';
      final logger = _RecordingLogger();
      final dio = _dio(logger);

      await dio.get<void>(
        '/refresh?refreshToken=$querySecret&trace=trace-value',
        options: Options(
          headers: <String, Object?>{'AUTHORIZATION': 'Bearer $headerSecret'},
        ),
      );

      expect(
        _containsNoSecrets(logger.messages, <String>[
          headerSecret,
          querySecret,
        ]),
        isTrue,
      );
      expect(_containsRedaction(logger.messages), isTrue);
      expect(
        _contains(logger.messages, '"refreshToken": "[REDACTED]"'),
        isTrue,
      );
      expect(_contains(logger.messages, 'trace-value'), isTrue);
    },
  );

  test(
    'redacts every supported key in nested request maps and lists',
    () async {
      const secrets = <String>[
        'authorization-secret',
        'access-token-secret',
        'refresh-token-secret',
        'password-secret',
        'old-password-secret',
        'new-password-secret',
        'confirm-password-secret',
        'token-secret',
      ];
      final logger = _RecordingLogger();
      final dio = _dio(logger);

      await dio.post<void>(
        '/login',
        data: <String, Object?>{
          'authorization': secrets[0],
          'nested': <String, Object?>{
            'AccessToken': secrets[1],
            'refreshTOKEN': secrets[2],
            'password': secrets[3],
          },
          'entries': <Object?>[
            <String, Object?>{'oldPassword': secrets[4]},
            <String, Object?>{'NEWPASSWORD': secrets[5]},
            <String, Object?>{'confirmPassword': secrets[6]},
            <String, Object?>{'Token': secrets[7]},
          ],
        },
      );

      expect(_containsNoSecrets(logger.messages, secrets), isTrue);
      expect(
        _redactionCount(logger.messages),
        greaterThanOrEqualTo(secrets.length),
      );
    },
  );

  test('redacts sensitive FormData fields without mutating the form', () async {
    const passwordSecret = 'form-password-secret';
    const tokenSecret = 'form-token-secret';
    final formData = FormData.fromMap(<String, Object?>{
      'password': passwordSecret,
      'metadata': 'kept',
      'TOKEN': tokenSecret,
    });
    final logger = _RecordingLogger();
    final dio = _dio(logger);

    await dio.post<void>('/upload', data: formData);

    expect(
      _containsNoSecrets(logger.messages, <String>[
        passwordSecret,
        tokenSecret,
      ]),
      isTrue,
    );
    expect(_redactionCount(logger.messages), greaterThanOrEqualTo(2));
    expect(
      formData.fields.map((field) => field.value).contains(passwordSecret),
      isTrue,
    );
    expect(
      formData.fields.map((field) => field.value).contains(tokenSecret),
      isTrue,
    );
  });

  test(
    'redacts sensitive response bodies without mutating request data',
    () async {
      const accessTokenSecret = 'response-access-token-secret';
      const requestPasswordSecret = 'request-password-secret';
      final requestData = <String, Object?>{'password': requestPasswordSecret};
      final logger = _RecordingLogger();
      final dio = _dio(
        logger,
        responseData: <String, Object?>{
          'data': <String, Object?>{'accessToken': accessTokenSecret},
        },
      );

      await dio.post<void>('/login', data: requestData);

      expect(
        _containsNoSecrets(logger.messages, <String>[
          accessTokenSecret,
          requestPasswordSecret,
        ]),
        isTrue,
      );
      expect(_redactionCount(logger.messages), greaterThanOrEqualTo(2));
      expect(requestData['password'] == requestPasswordSecret, isTrue);
    },
  );

  test('redacts sensitive error response bodies', () async {
    const refreshTokenSecret = 'error-refresh-token-secret';
    final logger = _RecordingLogger();
    final dio = _dio(
      logger,
      responseData: <String, Object?>{
        'error': <String, Object?>{'refreshToken': refreshTokenSecret},
      },
      statusCode: 401,
    );

    await expectLater(
      dio.get<void>('/protected'),
      throwsA(isA<DioException>()),
    );

    expect(
      _containsNoSecrets(logger.messages, <String>[refreshTokenSecret]),
      isTrue,
    );
    expect(_containsRedaction(logger.messages), isTrue);
  });
}

Dio _dio(
  _RecordingLogger logger, {
  Object? responseData = const <String, Object?>{},
  int statusCode = 200,
  bool useColors = false,
}) {
  return Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = _JsonResponseAdapter(
      responseData: responseData,
      statusCode: statusCode,
    )
    ..interceptors.add(SafeLoggingInterceptor(logger, useColors: useColors));
}

bool _containsNoSecrets(Iterable<String> messages, Iterable<String> secrets) {
  return secrets.every(
    (secret) => messages.every((message) => !message.contains(secret)),
  );
}

bool _containsRedaction(Iterable<String> messages) =>
    messages.any((message) => message.contains('[REDACTED]'));

bool _contains(Iterable<String> messages, String value) =>
    messages.any((message) => message.contains(value));

int _redactionCount(Iterable<String> messages) =>
    '[REDACTED]'.allMatches(messages.join()).length;

final class _JsonResponseAdapter implements HttpClientAdapter {
  _JsonResponseAdapter({required this.responseData, required this.statusCode});

  final Object? responseData;
  final int statusCode;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(responseData),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final class _RecordingLogger implements AppLogger {
  final List<String> messages = <String>[];
  final infos = <String>[];
  final warnings = <String>[];
  final errors = <String>[];

  @override
  void debug(String message) => messages.add(message);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    messages.add(message);
    errors.add(message);
  }

  @override
  void info(String message) {
    messages.add(message);
    infos.add(message);
  }

  @override
  void warning(String message) {
    messages.add(message);
    warnings.add(message);
  }
}

class _Clock extends Mock implements Stopwatch {}

class _ErrorHandler extends ErrorInterceptorHandler {
  @override
  void next(DioException err) {}
}

class _Opaque {
  @override
  String toString() =>
      throw StateError('Logger must not call arbitrary toString');
}
