import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_detail_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_response_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

void main() {
  test('maps AttemptListResponse', () {
    final dto = AttemptListResponseDto.fromJson(const <String, dynamic>{
      'items': <Map<String, dynamic>>[
        <String, dynamic>{
          'attemptId': 'attempt-1',
          'exerciseId': 'ex001',
          'targetText': 'Hello',
          'status': 'COMPLETED',
          'score': 91,
          'classification': 'CORRECT',
          'confidence': 0.86,
          'modelVersion': 'v1',
          'failureCode': null,
          'createdAt': '2026-07-15T13:32:09Z',
          'completedAt': '2026-07-15T13:32:10Z',
        },
      ],
      'page': 1,
      'pageSize': 20,
      'totalItems': 1,
      'totalPages': 1,
    });

    final entity = dto.toEntity();

    expect(entity.items.single.status, PronunciationAttemptStatus.completed);
    expect(
      entity.items.single.classification,
      PronunciationClassification.correct,
    );
    expect(entity.pageSize, 20);
  });

  test('maps failed AttemptDetailResponse without fake result fields', () {
    final dto = AttemptDetailResponseDto.fromJson(const <String, dynamic>{
      'attemptId': 'attempt-2',
      'exerciseId': 'ex001',
      'targetText': 'Hello',
      'status': 'FAILED',
      'score': null,
      'classification': null,
      'confidence': null,
      'probabilities': null,
      'model': null,
      'failureCode': 'MODEL_NOT_READY',
      'failureMessage': 'Assessment is temporarily unavailable.',
      'failureRetryable': true,
      'createdAt': '2026-07-15T13:30:04Z',
      'completedAt': '2026-07-15T13:30:05Z',
    });

    final entity = dto.toEntity();

    expect(entity.status, PronunciationAttemptStatus.failed);
    expect(entity.score, isNull);
    expect(entity.classification, isNull);
    expect(entity.failureCode, 'MODEL_NOT_READY');
    expect(entity.failureRetryable, isTrue);
  });
}
