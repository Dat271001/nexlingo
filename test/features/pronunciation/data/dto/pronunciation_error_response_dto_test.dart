import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_error_response_dto.dart';

void main() {
  test('parses camelCase ErrorResponse metadata', () {
    final dto = PronunciationErrorResponseDto.fromJson(
      const <String, dynamic>{
        'code': 'ASSESSMENT_UNAVAILABLE',
        'message': 'Assessment service is unavailable.',
        'retryable': true,
        'attemptId': 'attempt-1',
        'requestId': 'request-1',
      },
    );

    final details = dto.toDetails();

    expect(details.code, 'ASSESSMENT_UNAVAILABLE');
    expect(details.retryable, isTrue);
    expect(details.attemptId, 'attempt-1');
    expect(details.requestId, 'request-1');
  });

  test('parses snake_case validation metadata', () {
    final dto = PronunciationErrorResponseDto.fromJson(
      const <String, dynamic>{
        'code': 'VALIDATION_ERROR',
        'message': 'Invalid request.',
        'retryable': null,
        'attempt_id': null,
        'request_id': null,
      },
    );

    expect(dto.toDetails().code, 'VALIDATION_ERROR');
  });

  test('unknown stable error code preserves safe fields', () {
    final dto = PronunciationErrorResponseDto.fromJson(
      const <String, dynamic>{
        'code': 'NEW_BACKEND_CODE',
        'message': 'Safe message.',
        'retryable': false,
      },
    );

    final details = dto.toDetails();

    expect(details.code, 'NEW_BACKEND_CODE');
    expect(details.message, 'Safe message.');
    expect(details.retryable, isFalse);
  });
}
