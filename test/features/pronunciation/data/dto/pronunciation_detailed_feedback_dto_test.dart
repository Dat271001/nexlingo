import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_detail_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_detailed_feedback_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';

void main() {
  test('parses phoneme status and raw score from server unchanged', () {
    final dto = WordFeedbackResponseDto.fromJson(const <String, dynamic>{
      'index': 0,
      'text': 'hello',
      'startMs': 10,
      'endMs': 300,
      'score': 80,
      'status': 'CORRECT',
      'alignmentConfidence': 0.91,
      'phonemes': <Map<String, dynamic>>[
        <String, dynamic>{
          'index': 0,
          'symbol': 'HH',
          'startMs': 10,
          'endMs': 60,
          'score': 92,
          'rawScore': 1.84,
          'status': 'CORRECT',
          'confidence': 0.88,
          'alignmentConfidence': 0.91,
          'likelyPronouncedAs': 'H',
        },
      ],
      'displaySegments': <Map<String, dynamic>>[],
    });

    final phone = dto.toEntity().phonemes.single;

    expect(phone.symbol, 'HH');
    expect(phone.status, DetailedPronunciationStatus.correct);
    expect(phone.rawScore, 1.84);
    expect(phone.alignmentConfidence, 0.91);
    expect(phone.likelyPronouncedAs, 'H');
  });

  test('maps phoneme assessment metadata from attempt detail responses', () {
    final dto = AttemptDetailResponseDto.fromJson(const <String, dynamic>{
      'attemptId': 'attempt-1',
      'targetText': 'hello',
      'status': 'COMPLETED',
      'createdAt': '2026-07-18T06:00:00Z',
      'phonemeAssessment': <String, dynamic>{
        'available': true,
        'method': 'forced-alignment',
        'reason': null,
        'phonemeModelVersion': 'phone-model-v1',
        'alignmentVersion': 'alignment-v1',
        'lexiconVersion': 'lexicon-v1',
        'calibrationVersion': 'calibration-v1',
        'phoneInventoryVersion': 'inventory-v1',
      },
      'words': <Map<String, dynamic>>[],
    });

    final metadata = dto.toEntity().detailedFeedback!.phonemeAssessment!;

    expect(metadata.available, isTrue);
    expect(metadata.method, 'forced-alignment');
    expect(metadata.phonemeModelVersion, 'phone-model-v1');
    expect(metadata.alignmentVersion, 'alignment-v1');
    expect(metadata.lexiconVersion, 'lexicon-v1');
    expect(metadata.calibrationVersion, 'calibration-v1');
    expect(metadata.phoneInventoryVersion, 'inventory-v1');
  });

  test('maps phoneme assessment metadata from assessment responses', () {
    final dto = AssessmentResponseDto.fromJson(const <String, dynamic>{
      'attemptId': 'attempt-1',
      'targetText': 'hello',
      'model': <String, dynamic>{
        'name': 'wav2vec2-pronunciation',
        'version': 'wav2vec2-pronunciation-v1',
        'dataFreezeVersion': 'data-freeze-v1',
        'scoreMappingVersion': 'score-mapping-v1',
      },
      'createdAt': '2026-07-18T06:00:00Z',
      'phonemeAssessment': <String, dynamic>{
        'available': false,
        'reason': 'ALIGNMENT_UNAVAILABLE',
      },
    });

    final metadata = dto.toEntity().detailedFeedback!.phonemeAssessment!;

    expect(metadata.available, isFalse);
    expect(metadata.reason, 'ALIGNMENT_UNAVAILABLE');
  });

  test(
    'keeps old detailed feedback records without phoneme assessment readable',
    () {
      final dto = AttemptDetailResponseDto.fromJson(const <String, dynamic>{
        'attemptId': 'attempt-1',
        'targetText': 'hello',
        'status': 'COMPLETED',
        'createdAt': '2026-07-18T06:00:00Z',
        'detailedFeedbackAvailable': true,
        'words': <Map<String, dynamic>>[
          <String, dynamic>{
            'index': 0,
            'text': 'hello',
            'phonemes': <Map<String, dynamic>>[],
            'displaySegments': <Map<String, dynamic>>[],
          },
        ],
      });

      final feedback = dto.toEntity().detailedFeedback!;

      expect(feedback.phonemeAssessment, isNull);
      expect(feedback.words.single.phonemes, isEmpty);
    },
  );
}
