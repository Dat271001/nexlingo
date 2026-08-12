import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_response_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';

void main() {
  test('maps complete AssessmentResponse from OpenAPI fields', () {
    final dto = AssessmentResponseDto.fromJson(const <String, dynamic>{
      'attemptId': 'b80aaf50-931e-41a1-a4f4-2a36a1da82ab',
      'targetText': 'Hello world',
      'score': 91,
      'classification': 'CORRECT',
      'confidence': 0.86,
      'probabilities': <String, dynamic>{
        'WRONG': 0.01,
        'NEARLY_CORRECT': 0.13,
        'CORRECT': 0.86,
      },
      'model': <String, dynamic>{
        'name': 'wav2vec2-pronunciation',
        'version': 'wav2vec2-pronunciation-v1',
        'dataFreezeVersion': 'data-freeze-v1',
        'scoreMappingVersion': 'score-mapping-v1',
      },
      'createdAt': '2026-07-15T13:32:09.487152Z',
    });

    final entity = dto.toEntity();

    expect(entity.attemptId, 'b80aaf50-931e-41a1-a4f4-2a36a1da82ab');
    expect(entity.classification, PronunciationClassification.correct);
    expect(entity.probabilities?.wrong, 0.01);
    expect(entity.probabilities?.nearlyCorrect, 0.13);
    expect(entity.probabilities?.correct, 0.86);
    expect(entity.model.dataFreezeVersion, 'data-freeze-v1');
    expect(entity.model.scoreMappingVersion, 'score-mapping-v1');
  });

  test('maps invalid audio response without score fallback', () {
    final dto = AssessmentResponseDto.fromJson(const <String, dynamic>{
      'attemptId': 'b80aaf50-931e-41a1-a4f4-2a36a1da82ab',
      'targetText': 'Hello world',
      'score': null,
      'classification': null,
      'confidence': null,
      'probabilities': null,
      'model': <String, dynamic>{
        'name': 'wav2vec2-pronunciation',
        'version': 'wav2vec2-pronunciation-v1',
        'dataFreezeVersion': 'data-freeze-v1',
        'scoreMappingVersion': 'score-mapping-v1',
      },
      'createdAt': '2026-07-15T13:32:09.487152Z',
      'contentMatch': <String, dynamic>{
        'version': 'content-match-gate-v1',
        'status': 'UNVERIFIABLE',
        'recognizedText': '',
        'normalizedTargetText': 'hello world',
        'normalizedRecognizedText': '',
        'asrConfidence': 0.0,
        'alignmentConfidence': 0.0,
        'wordErrorRate': 1.0,
        'characterErrorRate': 1.0,
        'targetWordCoverage': 0.0,
        'matchedWordRatio': 0.0,
        'missingWordRatio': 1.0,
        'substitutionRatio': 0.0,
        'extraWordRatio': 0.0,
        'speechCoverage': 0.0,
        'wordOperations': <Object?>[],
        'missingWords': <Object?>[],
        'substitutedWords': <Object?>[],
        'extraWords': <Object?>[],
      },
      'audioQuality': <String, dynamic>{
        'version': 'audio-quality-gate-v1',
        'status': 'SILENCE',
        'durationMs': 3000,
        'sampleRate': 16000,
        'sampleCount': 48000,
        'peakAmplitude': 0.0,
        'rmsEnergy': 0.0,
        'nonSilentFrameRatio': 0.0,
        'detectedSpeechRatio': 0.0,
        'speechDetected': false,
      },
      'finalScore': null,
      'finalClassification': null,
      'scoreValid': false,
      'scoreStatus': 'UNAVAILABLE_CONTENT_UNVERIFIABLE',
      'detailedFeedbackAvailable': false,
    });

    final entity = dto.toEntity();

    expect(entity.score, isNull);
    expect(entity.classification, isNull);
    expect(entity.probabilities, isNull);
    expect(entity.finalScore, isNull);
    expect(entity.finalClassification, isNull);
    expect(entity.scoreValid, isFalse);
    expect(
      entity.scoreStatus,
      PronunciationScoreStatus.unavailableContentUnverifiable,
    );
    expect(entity.contentMatch?.status, ContentMatchStatus.unverifiable);
    expect(entity.audioQuality?.status, AudioQualityStatus.silence);
  });

  test('maps detailed feedback from live OpenAPI fields defensively', () {
    final dto = AssessmentResponseDto.fromJson(const <String, dynamic>{
      'attemptId': 'b80aaf50-931e-41a1-a4f4-2a36a1da82ab',
      'targetText': 'Hello, world!',
      'score': 78,
      'classification': 'NEARLY_CORRECT',
      'confidence': 0.7,
      'probabilities': <String, dynamic>{
        'WRONG': 0.1,
        'NEARLY_CORRECT': 0.7,
        'CORRECT': 0.2,
      },
      'model': <String, dynamic>{
        'name': 'wav2vec2-pronunciation',
        'version': 'wav2vec2-pronunciation-v1',
        'dataFreezeVersion': 'data-freeze-v1',
        'scoreMappingVersion': 'score-mapping-v1',
      },
      'createdAt': '2026-07-15T13:32:09.487152Z',
      'detailedFeedbackAvailable': true,
      'detailedFeedbackVersion': 'detailed-feedback-v1',
      'detailedStatusThresholdVersion': 'detailed-thresholds-v1',
      'alignment': <String, dynamic>{
        'status': 'OK',
        'confidence': 0.82,
        'modelName': 'facebook/wav2vec2-base-960h',
        'modelVersion': 'pinned-sha',
      },
      'words': <Map<String, dynamic>>[
        <String, dynamic>{
          'index': 0,
          'text': 'Hello',
          'startMs': 10,
          'endMs': 410,
          'score': 83,
          'status': 'CORRECT',
          'alignmentConfidence': 0.91,
          'phonemes': <Map<String, dynamic>>[
            <String, dynamic>{
              'index': 0,
              'symbol': 'HH',
              'startMs': 10,
              'endMs': 90,
              'score': 80,
              'status': 'NOT_A_STATUS',
              'confidence': 0.5,
            },
          ],
          'displaySegments': <Map<String, dynamic>>[
            <String, dynamic>{
              'text': 'Hell',
              'startChar': 0,
              'endChar': 4,
              'score': 81,
              'status': 'CORRECT',
              'phonemeIndexes': <int>[0],
            },
            <String, dynamic>{
              'text': 'o',
              'startChar': 4,
              'endChar': 5,
              'score': null,
              'status': null,
              'phonemeIndexes': <int>[],
            },
          ],
        },
      ],
    });

    final detail = dto.toEntity().detailedFeedback!;

    expect(detail.available, isTrue);
    expect(detail.version, 'detailed-feedback-v1');
    expect(detail.statusThresholdVersion, 'detailed-thresholds-v1');
    expect(detail.alignment?.modelName, 'facebook/wav2vec2-base-960h');
    expect(detail.words.single.status, DetailedPronunciationStatus.correct);
    expect(
      detail.words.single.phonemes.single.status,
      DetailedPronunciationStatus.unassessed,
    );
    expect(
      detail.words.single.displaySegments.last.status,
      DetailedPronunciationStatus.unassessed,
    );
  });
}
