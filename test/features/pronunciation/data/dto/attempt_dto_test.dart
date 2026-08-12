import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_detail_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_response_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';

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
          'detailedFeedbackAvailable': true,
          'detailedFeedbackVersion': 'detailed-feedback-v1',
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
    expect(entity.items.single.detailedFeedbackAvailable, isTrue);
    expect(entity.items.single.detailedFeedbackVersion, 'detailed-feedback-v1');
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

  test(
    'maps completed AttemptDetailResponse with persisted display segments',
    () {
      final dto = AttemptDetailResponseDto.fromJson(const <String, dynamic>{
        'attemptId': 'attempt-3',
        'exerciseId': 'ex001',
        'targetText': 'Hello, world!',
        'status': 'COMPLETED',
        'score': 84,
        'classification': 'NEARLY_CORRECT',
        'confidence': 0.82,
        'probabilities': <String, dynamic>{
          'WRONG': 0.05,
          'NEARLY_CORRECT': 0.82,
          'CORRECT': 0.13,
        },
        'model': <String, dynamic>{
          'name': 'wav2vec2-pronunciation',
          'version': 'wav2vec2-pronunciation-v1',
          'dataFreezeVersion': 'data-freeze-v1',
          'scoreMappingVersion': 'score-mapping-v1',
        },
        'detailedFeedbackAvailable': true,
        'detailedFeedbackVersion': 'detailed-feedback-v1',
        'detailedStatusThresholdVersion': 'detailed-thresholds-v1',
        'detailedFeedbackError': null,
        'alignment': <String, dynamic>{
          'status': 'OK',
          'confidence': 0.73,
          'modelName': 'facebook/wav2vec2-base-960h',
          'modelVersion': 'pinned-sha',
        },
        'words': <Map<String, dynamic>>[
          <String, dynamic>{
            'index': 0,
            'text': 'Hello',
            'startMs': 10,
            'endMs': 400,
            'score': 84,
            'status': 'NEARLY_CORRECT',
            'alignmentConfidence': 0.73,
            'phonemes': <Map<String, dynamic>>[],
            'displaySegments': <Map<String, dynamic>>[
              <String, dynamic>{
                'text': 'Hello',
                'startChar': 0,
                'endChar': 5,
                'score': 84,
                'status': 'NEARLY_CORRECT',
                'phonemeIndexes': <int>[],
              },
            ],
          },
        ],
        'failureCode': null,
        'failureMessage': null,
        'failureRetryable': null,
        'createdAt': '2026-07-15T13:30:04Z',
        'completedAt': '2026-07-15T13:30:05Z',
      });

      final entity = dto.toEntity();
      final detail = entity.detailedFeedback!;

      expect(entity.status, PronunciationAttemptStatus.completed);
      expect(detail.available, isTrue);
      expect(detail.alignment?.confidence, 0.73);
      expect(
        detail.words.single.status,
        DetailedPronunciationStatus.nearlyCorrect,
      );
      expect(detail.words.single.displaySegments.single.text, 'Hello');
    },
  );
}
