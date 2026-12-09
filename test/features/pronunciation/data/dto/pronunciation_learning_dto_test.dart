import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_learning_dtos.dart';

void main() {
  test(
    'IPA Unicode, syllable level and nullable stress preserve backend data',
    () {
      final dto = PronunciationResultResponseDto.fromJson({
        'stressCorrect': null,
        'syllables': [
          {
            'syllable': 'hə',
            'accuracyScore': 82,
            'scoreLevel': 'FUTURE',
            'color': 'GREEN',
          },
        ],
        'phonemes': [
          {
            'phoneme': 'ə',
            'expectedPhoneme': 'ə',
            'recognizedPhoneme': 'ʌ',
            'correctionHint': 'Relax your tongue.',
          },
        ],
      });
      expect(dto.stressCorrect, isNull);
      expect(dto.syllables!.single.syllable, 'hə');
      expect(dto.syllables!.single.scoreLevel, 'FUTURE');
      expect(dto.phonemes!.single.recognizedPhoneme, 'ʌ');
      expect(dto.toJson()['syllables'], isNotNull);
      expect(
        PronunciationResultResponseDto.fromJson({
          'syllables': null,
          'phonemes': null,
        }).syllables,
        isNull,
      );
    },
  );
  test('assessment syllables require neither IPA color nor level', () {
    final dto = PronunciationScoreResultDto.fromJson({
      'syllables': [
        {'syllable': 'hə', 'accuracyScore': 73},
      ],
      'phonemes': [
        {'phoneme': 'ə', 'accuracyScore': 70, 'errorType': 'Mispronunciation'},
      ],
    });
    expect(dto.syllables!.single.accuracyScore, 73);
    expect(dto.phonemes!.single.phoneme, 'ə');
    expect(
      dto.syllables!.single.toJson().keys,
      unorderedEquals(['syllable', 'accuracyScore']),
    );
  });
  test('phoneme DTO accepts optional OpenAPI fields without throwing', () {
    final dto = IpaPhonemeResponseDto.fromJson(<String, Object?>{
      'id': 7,
      'symbol': '/ae/',
    });

    expect(dto.id, 7);
    expect(dto.symbol, '/ae/');
    expect(dto.nameVi, isNull);
  });

  test('practice result DTO accepts missing optional score metrics', () {
    final dto = PronunciationResultResponseDto.fromJson(<String, Object?>{
      'phonemes': <Object?>[],
    });

    expect(dto.overallScore, isNull);
    expect(dto.phonemes, isEmpty);
  });

  test(
    'practice result DTO parses exampleWordId, phonemeId, GRAY color, and nullable hints',
    () {
      final dto = PronunciationResultResponseDto.fromJson(<String, Object?>{
        'practiceId': 52,
        'exampleWordId': 20,
        'phonemeId': 10,
        'overallScore': 88.5,
        'scoreLevel': 'GOOD',
        'fluencyScore': null,
        'completenessScore': 95,
        'stressCorrect': true,
        'phonemes': <Map<String, Object?>>[
          <String, Object?>{
            'phoneme': 'ɔː',
            'expectedPhoneme': 'ɔː',
            'recognizedPhoneme': 'ɒ',
            'accuracyScore': null,
            'errorType': 'NONE',
            'correctionHint': null,
            'scoreLevel': 'NONE',
            'color': 'GRAY',
          },
        ],
        'syllables': <Map<String, Object?>>[
          <String, Object?>{
            'syllable': 'bɔːl',
            'accuracyScore': 88,
            'scoreLevel': 'GOOD',
            'color': 'GREEN',
          },
        ],
      });

      expect(dto.practiceId, 52);
      expect(dto.exampleWordId, 20);
      expect(dto.phonemeId, 10);
      expect(dto.overallScore, 88.5);
      expect(dto.fluencyScore, isNull);
      expect(dto.phonemes!.single.expectedPhoneme, 'ɔː');
      expect(dto.phonemes!.single.recognizedPhoneme, 'ɒ');
      expect(dto.phonemes!.single.accuracyScore, isNull);
      expect(dto.phonemes!.single.correctionHint, isNull);
      expect(dto.phonemes!.single.color, 'GRAY');
    },
  );

  test('paginated history envelope parses page metadata and empty content', () {
    final nonEmpty = IpaPracticeHistoryEnvelopeDto.fromJson(<String, Object?>{
      'success': true,
      'data': <String, Object?>{
        'currentPage': 0,
        'pageSize': 20,
        'totalPages': 3,
        'totalElements': 42,
        'content': <Map<String, Object?>>[
          <String, Object?>{
            'id': 52,
            'exampleWordId': 20,
            'phonemeId': 10,
            'word': 'ball',
            'ipaTranscription': '/bɔːl/',
            'meaningVi': 'quả bóng',
            'overallScore': 88,
            'scoreLevel': 'GOOD',
            'scoreColor': 'GREEN',
            'fluencyScore': 85,
            'completenessScore': 95,
            'stressCorrect': true,
            'practicedAt': '2026-11-07T11:45:00',
          },
        ],
      },
    });
    final empty = IpaPracticeHistoryEnvelopeDto.fromJson(<String, Object?>{
      'success': true,
      'data': <String, Object?>{
        'currentPage': 0,
        'pageSize': 20,
        'totalPages': 0,
        'totalElements': 0,
        'content': <Object?>[],
      },
    });

    expect(nonEmpty.data?.currentPage, 0);
    expect(nonEmpty.data?.pageSize, 20);
    expect(nonEmpty.data?.totalPages, 3);
    expect(nonEmpty.data?.totalElements, 42);
    final item = nonEmpty.data!.content!.single;
    expect(item.id, 52);
    expect(item.exampleWordId, 20);
    expect(item.phonemeId, 10);
    expect(item.meaningVi, 'quả bóng');
    expect(item.scoreLevel, 'GOOD');
    expect(item.scoreColor, 'GREEN');
    expect(empty.data?.totalElements, 0);
    expect(empty.data?.content, isEmpty);
  });

  test(
    'history detail envelope parses full payload, nullable audio URLs, and empty syllables',
    () {
      final envelope = IpaPracticeHistoryDetailEnvelopeDto.fromJson(
        <String, Object?>{
          'success': true,
          'data': <String, Object?>{
            'practiceId': 52,
            'exampleWordId': 20,
            'phonemeId': 10,
            'phonemeSymbol': '/ɔː/',
            'word': 'ball',
            'ipaTranscription': '/bɔːl/',
            'meaningVi': 'quả bóng',
            'wordAudioUrl': null,
            'ttsUrl': '/api/v1/ipa/phonemes/tts/stream?text=ball&type=WORD',
            'overallScore': 88,
            'scoreLevel': 'GOOD',
            'scoreColor': 'GREEN',
            'fluencyScore': 85,
            'completenessScore': 95,
            'stressCorrect': true,
            'practicedAt': '2026-11-07T11:45:00',
            'phonemes': <Map<String, Object?>>[
              <String, Object?>{
                'phoneme': 'ɔː',
                'expectedPhoneme': 'ɔː',
                'recognizedPhoneme': 'ɒ',
                'accuracyScore': 72,
                'errorType': 'MISPRONUNCIATION',
                'correctionHint': 'Round your lips slightly.',
                'scoreLevel': 'NEEDS_PRACTICE',
                'color': 'ORANGE',
              },
            ],
            'syllables': <Object?>[],
          },
        },
      );

      final detail = envelope.data!;
      expect(detail.practiceId, 52);
      expect(detail.exampleWordId, 20);
      expect(detail.phonemeId, 10);
      expect(detail.phonemeSymbol, '/ɔː/');
      expect(detail.wordAudioUrl, isNull);
      expect(
        detail.ttsUrl,
        '/api/v1/ipa/phonemes/tts/stream?text=ball&type=WORD',
      );
      expect(detail.syllables, isEmpty);
      expect(
        detail.phonemes!.single.correctionHint,
        'Round your lips slightly.',
      );
    },
  );
}
