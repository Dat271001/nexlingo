import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/network/interceptors/safe_logging_interceptor.dart';

void main() {
  for (final endpoint in [
    '/api/v1/speaking-session/42/text-input',
    '/api/v1/speaking-session/42/audio-input',
    '/api/v1/speaking-session/42/stream-response',
    '/api/v1/speaking-session/42/turns/8/audio',
    '/api/v1/speaking-session/42/turns/8/retry',
    '/api/v1/speaking-scenarios',
  ]) {
    test(
      'Speaking suppresses request response and error bodies: $endpoint',
      () async {
        const secret = 'private-conversation-content';
        for (final code in [202, 500]) {
          final logger = _RecordingLogger();
          final dio = _dio(
            logger,
            statusCode: code,
            responseData: {
              'data': {'transcriptText': secret, 'aiSystemPrompt': secret},
            },
          );
          try {
            await dio.post<void>(
              endpoint,
              data: {'transcript': secret},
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
          'transcript': secret,
          'file': MultipartFile.fromBytes([91, 82, 83, 84], filename: secret),
        }),
        options: Options(responseType: ResponseType.bytes),
      );
      expect(logger.messages.join(), isNot(contains(secret)));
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
    'redacts authorization headers and strips request query values',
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
      expect(_contains(logger.messages, 'refreshToken'), isFalse);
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
}) {
  return Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = _JsonResponseAdapter(
      responseData: responseData,
      statusCode: statusCode,
    )
    ..interceptors.add(SafeLoggingInterceptor(logger));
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

  @override
  void debug(String message) => messages.add(message);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    messages.add(message);
  }

  @override
  void info(String message) => messages.add(message);

  @override
  void warning(String message) => messages.add(message);
}
