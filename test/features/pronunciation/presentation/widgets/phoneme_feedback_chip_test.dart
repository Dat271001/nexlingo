import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/phoneme_feedback_chip.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_detailed_feedback_section.dart';

import 'pronunciation_widget_test_app.dart';

void main() {
  testWidgets('renders server score and accessible Correct status', (
    tester,
  ) async {
    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: Scaffold(
          body: PhonemeFeedbackChip(
            phoneme: PronunciationPhonemeFeedback(
              index: 0,
              symbol: 'HH',
              score: 92,
              status: DetailedPronunciationStatus.correct,
            ),
          ),
        ),
      ),
    );

    expect(find.text('HH: Correct (92)'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(PhonemeFeedbackChip)),
      matchesSemantics(label: 'HH, Correct, score 92'),
    );
  });

  testWidgets(
    'does not display a placeholder score for an unassessed phoneme',
    (tester) async {
      await tester.pumpWidget(
        const PronunciationWidgetTestApp(
          child: Scaffold(
            body: PhonemeFeedbackChip(
              phoneme: PronunciationPhonemeFeedback(
                index: 1,
                symbol: 'AH',
                status: DetailedPronunciationStatus.unassessed,
              ),
            ),
          ),
        ),
      );

      expect(find.text('AH: Not assessed'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(PhonemeFeedbackChip)),
        matchesSemantics(label: 'AH, Not assessed'),
      );
    },
  );

  testWidgets('does not render chips when phoneme assessment is unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: PronunciationDetailedFeedbackSection(
          targetText: 'Hello',
          detailedFeedback: PronunciationDetailedFeedback(
            available: true,
            phonemeAssessment: PronunciationPhonemeAssessment(available: false),
            words: <PronunciationWordFeedback>[
              PronunciationWordFeedback(
                index: 0,
                text: 'Hello',
                phonemes: <PronunciationPhonemeFeedback>[
                  PronunciationPhonemeFeedback(
                    index: 0,
                    symbol: 'HH',
                    score: 92,
                    status: DetailedPronunciationStatus.correct,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Hello', findRichText: true));
    await tester.pumpAndSettle();

    expect(find.byType(PhonemeFeedbackChip), findsNothing);
    expect(find.text('Phoneme details'), findsNothing);
  });

  testWidgets('shows server phoneme fallback reason when details are empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: Scaffold(
          body: SingleChildScrollView(
            child: PronunciationDetailedFeedbackSection(
              targetText: 'Hello',
              detailedFeedback: PronunciationDetailedFeedback(
                available: false,
                phonemeAssessment: PronunciationPhonemeAssessment(
                  available: false,
                  reason: 'AUDIO_QUALITY_REJECTED',
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('AUDIO_QUALITY_REJECTED'), findsOneWidget);
    expect(find.byType(PhonemeFeedbackChip), findsNothing);
  });
}
