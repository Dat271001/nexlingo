import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_model_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_detail_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/probabilities_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_content_match_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_detailed_feedback_dto.dart';

void main() {
  group('Freezed pronunciation DTO contracts', () {
    test('assessment DTO keeps exact Backend keys and supports copyWith', () {
      final dto = AssessmentResponseDto.fromJson(_assessedPayload);

      final changed = dto.copyWith(score: 92);

      expect(dto, AssessmentResponseDto.fromJson(_assessedPayload));
      expect(changed.score, 92);
      expect(changed.attemptId, 'attempt-assessed');
      expect(changed.toJson(), containsPair('attemptId', 'attempt-assessed'));
      expect(changed.toJson(), containsPair('targetText', 'Hello world'));
      expect(changed.toJson(), containsPair('phonemeAssessment', isNotNull));
      expect(changed.toJson(), containsPair('words', isNotEmpty));
      expect(changed.toJson(), containsPair('model', isNotNull));
      expect(changed.toJson(), isNot(contains('attempt_id')));
    });

    test('content mismatch preserves word operations without fake success', () {
      final dto = ContentMatchResponseDto.fromJson(_mismatchContentPayload);

      expect(dto.copyWith(status: 'PARTIAL_MATCH').status, 'PARTIAL_MATCH');
      expect(dto.wordOperations, hasLength(3));
      expect(dto.missingWords.single.word, 'today');
      expect(dto.substitutedWords.single.targetWord, 'world');
      expect(dto.extraWords.single.word, 'there');
      expect(dto.toJson(), containsPair('wordOperations', hasLength(3)));
    });

    test('unassessed phoneme payload defaults missing lists safely', () {
      final dto = AttemptDetailResponseDto.fromJson(_unassessedDetailPayload);

      final copied = dto.copyWith(score: null, classification: null);

      expect(dto.words, isEmpty);
      expect(copied.score, isNull);
      expect(copied.classification, isNull);
      expect(copied.phonemeAssessment?.available, isFalse);
      expect(copied.phonemeAssessment?.reason, 'NO_SPEECH_DETECTED');
      expect(copied.toEntity().detailedFeedback?.words, isEmpty);
      expect(copied.toJson(), containsPair('phonemeAssessment', isNotNull));
    });

    test('nested word and phoneme DTOs have value equality and copyWith', () {
      const phoneme = PhonemeResponseDto(
        index: 0,
        symbol: 'HH',
        startMs: 10,
        endMs: 90,
        score: 88,
        status: 'CORRECT',
        confidence: 0.91,
      );
      const word = WordFeedbackResponseDto(
        index: 0,
        text: 'Hello',
        score: 88,
        status: 'CORRECT',
        phonemes: <PhonemeResponseDto>[phoneme],
      );

      expect(phoneme, phoneme.copyWith());
      expect(word, word.copyWith());
      expect(word.copyWith(score: 70).score, 70);
      expect(word.toJson(), containsPair('phonemes', hasLength(1)));
      expect(
        WordFeedbackResponseDto.fromJson(const <String, dynamic>{
          'index': 0,
          'text': 'Hello',
          'phonemes': null,
          'displaySegments': null,
        }).phonemes,
        isEmpty,
      );
    });

    test(
      'history list DTO supports equality, copyWith and nested list parsing',
      () {
        final dto = AttemptListResponseDto.fromJson(_historyPayload);
        final copied = dto.copyWith(totalItems: 2);

        expect(dto, AttemptListResponseDto.fromJson(_historyPayload));
        expect(copied.totalItems, 2);
        expect(dto.items.single.copyWith(score: null).score, isNull);
        expect(dto.toJson(), containsPair('items', hasLength(1)));
        expect(dto.toEntity().items.single.attemptId, 'attempt-history');
      },
    );

    test(
      'model and probability metadata keep exact serialized field names',
      () {
        const model = AssessmentModelDto(
          name: 'phoneme-acoustic-logistic-safety-champion-v1',
          version: 'v1',
          dataFreezeVersion: 'freeze-v1',
          scoreMappingVersion: 'mapping-v1',
        );
        const probabilities = ProbabilitiesResponseDto(
          wrong: 0.1,
          nearlyCorrect: 0.2,
          correct: 0.7,
        );

        expect(model, model.copyWith());
        expect(probabilities, probabilities.copyWith());
        expect(probabilities.toJson(), containsPair('WRONG', 0.1));
        expect(probabilities.toJson(), containsPair('NEARLY_CORRECT', 0.2));
        expect(probabilities.toJson(), containsPair('CORRECT', 0.7));
      },
    );
  });
}

const _assessedPayload = <String, dynamic>{
  'attemptId': 'attempt-assessed',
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
    'name': 'phoneme-acoustic-logistic-safety-champion-v1',
    'version': 'v1',
    'dataFreezeVersion': 'freeze-v1',
    'scoreMappingVersion': 'mapping-v1',
  },
  'createdAt': '2026-07-27T08:00:00Z',
  'contentMatch': <String, dynamic>{
    'version': 'content-match-v1',
    'status': 'MATCHED',
    'recognizedText': 'Hello world',
    'normalizedTargetText': 'hello world',
    'normalizedRecognizedText': 'hello world',
    'asrConfidence': 0.91,
    'alignmentConfidence': 0.88,
    'wordErrorRate': 0.0,
    'characterErrorRate': 0.0,
    'targetWordCoverage': 1.0,
    'matchedWordRatio': 1.0,
    'missingWordRatio': 0.0,
    'substitutionRatio': 0.0,
    'extraWordRatio': 0.0,
    'speechCoverage': 1.0,
    'wordOperations': <Map<String, dynamic>>[],
    'missingWords': <Map<String, dynamic>>[],
    'substitutedWords': <Map<String, dynamic>>[],
    'extraWords': <Map<String, dynamic>>[],
  },
  'phonemeAssessment': <String, dynamic>{
    'available': true,
    'method': 'mfa_alignment_and_logistic_acoustic_features',
    'reason': null,
    'phonemeModelVersion': 'phoneme-v1',
    'alignmentVersion': 'mfa-3.4.1',
  },
  'words': <Map<String, dynamic>>[
    <String, dynamic>{
      'index': 0,
      'text': 'Hello',
      'score': 91,
      'status': 'CORRECT',
      'phonemes': <Map<String, dynamic>>[
        <String, dynamic>{
          'index': 0,
          'symbol': 'HH',
          'startMs': 20,
          'endMs': 90,
          'score': 90,
          'status': 'CORRECT',
          'confidence': 0.89,
        },
      ],
      'displaySegments': <Map<String, dynamic>>[],
    },
  ],
};

const _mismatchContentPayload = <String, dynamic>{
  'version': 'content-match-v1',
  'status': 'MISMATCHED',
  'recognizedText': 'Hello there',
  'normalizedTargetText': 'hello world today',
  'normalizedRecognizedText': 'hello there',
  'asrConfidence': 0.74,
  'alignmentConfidence': 0.5,
  'wordErrorRate': 0.67,
  'characterErrorRate': 0.4,
  'targetWordCoverage': 0.33,
  'matchedWordRatio': 0.33,
  'missingWordRatio': 0.33,
  'substitutionRatio': 0.33,
  'extraWordRatio': 0.33,
  'speechCoverage': 0.7,
  'wordOperations': <Map<String, dynamic>>[
    <String, dynamic>{'kind': 'MATCH', 'targetIndex': 0, 'targetWord': 'Hello'},
    <String, dynamic>{
      'kind': 'SUBSTITUTION',
      'targetIndex': 1,
      'targetWord': 'world',
      'recognizedIndex': 1,
      'recognizedWord': 'there',
    },
    <String, dynamic>{
      'kind': 'MISSING',
      'targetIndex': 2,
      'targetWord': 'today',
    },
  ],
  'missingWords': <Map<String, dynamic>>[
    <String, dynamic>{'targetIndex': 2, 'word': 'today'},
  ],
  'substitutedWords': <Map<String, dynamic>>[
    <String, dynamic>{
      'targetIndex': 1,
      'targetWord': 'world',
      'recognizedIndex': 1,
      'recognizedWord': 'there',
    },
  ],
  'extraWords': <Map<String, dynamic>>[
    <String, dynamic>{'recognizedIndex': 1, 'word': 'there'},
  ],
};

const _unassessedDetailPayload = <String, dynamic>{
  'attemptId': 'attempt-unassessed',
  'targetText': 'Hello world',
  'status': 'COMPLETED',
  'score': null,
  'classification': null,
  'confidence': null,
  'phonemeAssessment': <String, dynamic>{
    'available': false,
    'reason': 'NO_SPEECH_DETECTED',
  },
  'createdAt': '2026-07-27T08:00:00Z',
};

const _historyPayload = <String, dynamic>{
  'items': <Map<String, dynamic>>[
    <String, dynamic>{
      'attemptId': 'attempt-history',
      'targetText': 'Hello world',
      'status': 'COMPLETED',
      'score': 91,
      'classification': 'CORRECT',
      'contentMatchStatus': 'MATCHED',
      'createdAt': '2026-07-27T08:00:00Z',
    },
  ],
  'page': 1,
  'pageSize': 20,
  'totalItems': 1,
  'totalPages': 1,
};
