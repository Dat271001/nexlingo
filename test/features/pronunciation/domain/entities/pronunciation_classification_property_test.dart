import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

void main() {
  group('PronunciationClassification Property Tests', () {
    test('Property 16: Classification Enum Mapping - round trip conversion', () {
      // Property: fromString(toApiString(x)) == x for all valid classifications
      final classifications = [
        PronunciationClassification.wrong,
        PronunciationClassification.nearlyCorrect,
        PronunciationClassification.correct,
      ];

      for (final classification in classifications) {
        for (var i = 0; i < 100; i++) {
          final apiString = classification.toApiString();
          final parsed = PronunciationClassification.fromString(apiString);
          expect(
            parsed,
            equals(classification),
            reason:
                'Round trip failed for $classification (iteration $i): $apiString',
          );
        }
      }
    });

    test(
      'Property 16: Classification Enum Mapping - case insensitive parsing',
      () {
        // Property: fromString is case-insensitive
        final testCases = [
          ('WRONG', PronunciationClassification.wrong),
          ('wrong', PronunciationClassification.wrong),
          ('Wrong', PronunciationClassification.wrong),
          ('NEARLY_CORRECT', PronunciationClassification.nearlyCorrect),
          ('nearly_correct', PronunciationClassification.nearlyCorrect),
          ('Nearly_Correct', PronunciationClassification.nearlyCorrect),
          ('CORRECT', PronunciationClassification.correct),
          ('correct', PronunciationClassification.correct),
          ('Correct', PronunciationClassification.correct),
        ];

        for (final testCase in testCases) {
          for (var i = 0; i < 100; i++) {
            final (input, expected) = testCase;
            final result = PronunciationClassification.fromString(input);
            expect(
              result,
              equals(expected),
              reason:
                  'Case-insensitive parsing failed for "$input" (iteration $i)',
            );
          }
        }
      },
    );
  });
}
