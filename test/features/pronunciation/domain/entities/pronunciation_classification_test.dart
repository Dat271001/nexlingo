import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

void main() {
  group('PronunciationClassification', () {
    group('fromString', () {
      test('parses WRONG case-insensitively', () {
        expect(
          PronunciationClassification.fromString('WRONG'),
          equals(PronunciationClassification.wrong),
        );
        expect(
          PronunciationClassification.fromString('wrong'),
          equals(PronunciationClassification.wrong),
        );
        expect(
          PronunciationClassification.fromString('Wrong'),
          equals(PronunciationClassification.wrong),
        );
      });

      test('parses NEARLY_CORRECT case-insensitively', () {
        expect(
          PronunciationClassification.fromString('NEARLY_CORRECT'),
          equals(PronunciationClassification.nearlyCorrect),
        );
        expect(
          PronunciationClassification.fromString('nearly_correct'),
          equals(PronunciationClassification.nearlyCorrect),
        );
        expect(
          PronunciationClassification.fromString('Nearly_Correct'),
          equals(PronunciationClassification.nearlyCorrect),
        );
      });

      test('parses CORRECT case-insensitively', () {
        expect(
          PronunciationClassification.fromString('CORRECT'),
          equals(PronunciationClassification.correct),
        );
        expect(
          PronunciationClassification.fromString('correct'),
          equals(PronunciationClassification.correct),
        );
        expect(
          PronunciationClassification.fromString('Correct'),
          equals(PronunciationClassification.correct),
        );
      });

      test('throws ArgumentError for unknown classification', () {
        expect(
          () => PronunciationClassification.fromString('INVALID'),
          throwsArgumentError,
        );
        expect(
          () => PronunciationClassification.fromString(''),
          throwsArgumentError,
        );
      });
    });

    group('toApiString', () {
      test('returns uppercase API format', () {
        expect(
          PronunciationClassification.wrong.toApiString(),
          equals('WRONG'),
        );
        expect(
          PronunciationClassification.nearlyCorrect.toApiString(),
          equals('NEARLY_CORRECT'),
        );
        expect(
          PronunciationClassification.correct.toApiString(),
          equals('CORRECT'),
        );
      });
    });
  });
}
