import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/assessment_result_card.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/phoneme_feedback_chip.dart';

import 'pronunciation_widget_test_app.dart';

void main() {
  testWidgets(
    'renders available phoneme details even when sentence score is invalid',
    (tester) async {
      await tester.pumpWidget(
        PronunciationWidgetTestApp(
          child: Scaffold(body: AssessmentResultCard(result: demoResult)),
        ),
      );

      await tester.tap(find.text('WE', findRichText: true));
      await tester.pumpAndSettle();

      expect(find.text('Phoneme details'), findsOneWidget);
      expect(find.byType(PhonemeFeedbackChip), findsOneWidget);
      expect(find.text('W: Correct (85)'), findsOneWidget);
    },
  );
}

final demoResult = AssessmentResult(
  attemptId: 'attempt-1',
  targetText: 'WE',
  scoreValid: false,
  scoreStatus: PronunciationScoreStatus.unavailableContentUnverifiable,
  model: const AssessmentModel(
    name: 'phoneme-only-demo-fallback',
    version: 'phoneme-only-mfa-logistic-v1',
    dataFreezeVersion: 'phoneme-data-freeze-v1',
    scoreMappingVersion: 'phoneme-aggregate-demo-v1',
  ),
  createdAt: DateTime.utc(2026, 7, 24),
  detailedFeedback: const PronunciationDetailedFeedback(
    available: true,
    phonemeAssessment: PronunciationPhonemeAssessment(
      available: true,
      method: 'MFA_LOGISTIC_ACOUSTIC_V1',
    ),
    words: <PronunciationWordFeedback>[
      PronunciationWordFeedback(
        index: 0,
        text: 'WE',
        score: 85,
        status: DetailedPronunciationStatus.correct,
        phonemes: <PronunciationPhonemeFeedback>[
          PronunciationPhonemeFeedback(
            index: 0,
            symbol: 'W',
            score: 85,
            status: DetailedPronunciationStatus.correct,
          ),
        ],
        displaySegments: <PronunciationDisplaySegment>[
          PronunciationDisplaySegment(
            text: 'WE',
            startChar: 0,
            endChar: 2,
            score: 85,
            status: DetailedPronunciationStatus.correct,
            phonemeIndexes: <int>[0],
          ),
        ],
      ),
    ],
  ),
);
