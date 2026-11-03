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
}
