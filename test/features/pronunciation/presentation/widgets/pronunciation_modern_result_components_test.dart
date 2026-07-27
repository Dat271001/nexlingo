import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_history_card.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_technical_details.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_word_feedback_card.dart';

import 'pronunciation_widget_test_app.dart';

void main() {
  testWidgets('word feedback card groups phonemes and labels statuses', (
    tester,
  ) async {
    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: Scaffold(
          body: PronunciationWordFeedbackCard(
            word: PronunciationWordFeedback(
              index: 0,
              text: 'Hello',
              score: 82,
              status: DetailedPronunciationStatus.nearlyCorrect,
              phonemes: <PronunciationPhonemeFeedback>[
                PronunciationPhonemeFeedback(
                  index: 0,
                  symbol: 'HH',
                  score: 91,
                  status: DetailedPronunciationStatus.correct,
                  confidence: 0.91,
                ),
                PronunciationPhonemeFeedback(
                  index: 1,
                  symbol: 'AH',
                  status: DetailedPronunciationStatus.unassessed,
                ),
              ],
            ),
            phonemeAssessmentAvailable: true,
          ),
        ),
      ),
    );

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Nearly correct'), findsOneWidget);
    expect(find.text('HH: Correct (91)'), findsOneWidget);
    expect(find.text('AH: Not assessed'), findsOneWidget);
    expect(find.bySemanticsLabel('HH, Correct, score 91'), findsOneWidget);
  });

  testWidgets('technical details are collapsed before expansion', (
    tester,
  ) async {
    await tester.pumpWidget(
      PronunciationWidgetTestApp(
        child: Scaffold(
          body: PronunciationTechnicalDetails(
            attemptId: 'attempt-technical',
            targetText: 'Hello world',
            createdAt: DateTime.utc(2026, 7, 27),
            model: const AssessmentModel(
              name: 'phoneme-acoustic-logistic-safety-champion-v1',
              version: 'v1',
              dataFreezeVersion: 'freeze-v1',
              scoreMappingVersion: 'mapping-v1',
            ),
            contentReason: 'NO_SPEECH_DETECTED',
            phonemeEvidenceSource:
                'mfa_alignment_and_logistic_acoustic_features',
          ),
        ),
      ),
    );

    expect(find.text('Technical details'), findsOneWidget);
    expect(find.text('attempt-technical'), findsNothing);

    await tester.tap(find.text('Technical details'));
    await tester.pumpAndSettle();

    expect(find.text('attempt-technical'), findsOneWidget);
    expect(find.text('NO_SPEECH_DETECTED'), findsOneWidget);
    expect(
      find.text('mfa_alignment_and_logistic_acoustic_features'),
      findsOneWidget,
    );
  });

  testWidgets('history card shows score, classification and content status', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      PronunciationWidgetTestApp(
        child: Scaffold(
          body: PronunciationHistoryCard(
            attempt: PronunciationAttemptSummary(
              attemptId: 'attempt-history',
              targetText: 'Hello world',
              status: PronunciationAttemptStatus.completed,
              score: 91,
              classification: PronunciationClassification.correct,
              contentMatchStatus: ContentMatchStatus.matched,
              createdAt: DateTime.utc(2026, 7, 27),
            ),
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Hello world'), findsOneWidget);
    expect(find.text('91'), findsOneWidget);
    expect(find.text('Excellent'), findsOneWidget);
    expect(find.text('Content matched'), findsOneWidget);

    await tester.tap(find.text('Hello world'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
