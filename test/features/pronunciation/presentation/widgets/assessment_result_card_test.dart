import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/assessment_result_card.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/phoneme_feedback_chip.dart';

import 'pronunciation_widget_test_app.dart';

void main() {
  testWidgets(
    'renders target sentence and keeps technical metadata collapsed',
    (tester) async {
      await tester.pumpWidget(
        PronunciationWidgetTestApp(
          child: Scaffold(
            body: SingleChildScrollView(
              child: AssessmentResultCard(result: richResult),
            ),
          ),
        ),
      );

      expect(find.text('Target sentence'), findsOneWidget);
      expect(find.text('Hello world'), findsOneWidget);
      expect(find.text('Overall result'), findsOneWidget);
      expect(find.text('Technical details'), findsOneWidget);
      expect(find.text('attempt-rich'), findsNothing);

      await tester.ensureVisible(find.text('Technical details'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Technical details'));
      await tester.pumpAndSettle();

      expect(find.text('attempt-rich'), findsOneWidget);
      expect(
        find.text('mfa_alignment_and_logistic_acoustic_features'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'renders available phoneme details even when sentence score is invalid',
    (tester) async {
      await tester.pumpWidget(
        PronunciationWidgetTestApp(
          child: Scaffold(
            body: SingleChildScrollView(
              child: AssessmentResultCard(result: demoResult),
            ),
          ),
        ),
      );

      expect(find.byType(PhonemeFeedbackChip), findsOneWidget);
      expect(find.text('W: Correct (85)'), findsOneWidget);
    },
  );

  testWidgets('renders terminal content mismatch reason without phonemes', (
    tester,
  ) async {
    await tester.pumpWidget(
      PronunciationWidgetTestApp(
        child: Scaffold(
          body: SingleChildScrollView(
            child: AssessmentResultCard(result: contentMismatchResult),
          ),
        ),
      ),
    );

    expect(find.text('CONTENT_MISMATCH'), findsOneWidget);
    expect(find.byType(PhonemeFeedbackChip), findsNothing);
  });
}

final richResult = AssessmentResult(
  attemptId: 'attempt-rich',
  targetText: 'Hello world',
  score: 91,
  classification: PronunciationClassification.correct,
  scoreValid: true,
  scoreStatus: PronunciationScoreStatus.valid,
  contentMatch: const PronunciationContentMatch(
    version: 'content-match-v1',
    status: ContentMatchStatus.matched,
    recognizedText: 'Hello world',
    normalizedTargetText: 'hello world',
    normalizedRecognizedText: 'hello world',
    asrConfidence: 0.91,
    alignmentConfidence: 0.88,
    wordErrorRate: 0,
    characterErrorRate: 0,
    targetWordCoverage: 1,
    matchedWordRatio: 1,
    missingWordRatio: 0,
    substitutionRatio: 0,
    extraWordRatio: 0,
    speechCoverage: 1,
  ),
  model: const AssessmentModel(
    name: 'phoneme-acoustic-logistic-safety-champion-v1',
    version: 'phoneme-only-mfa-logistic-v1',
    dataFreezeVersion: 'phoneme-data-freeze-v1',
    scoreMappingVersion: 'phoneme-aggregate-demo-v1',
  ),
  createdAt: DateTime.utc(2026, 7, 27),
  detailedFeedback: const PronunciationDetailedFeedback(
    available: true,
    version: 'detailed-feedback-v1',
    phonemeAssessment: PronunciationPhonemeAssessment(
      available: true,
      method: 'mfa_alignment_and_logistic_acoustic_features',
    ),
    words: <PronunciationWordFeedback>[
      PronunciationWordFeedback(
        index: 0,
        text: 'Hello',
        score: 91,
        status: DetailedPronunciationStatus.correct,
        phonemes: <PronunciationPhonemeFeedback>[
          PronunciationPhonemeFeedback(
            index: 0,
            symbol: 'HH',
            score: 90,
            status: DetailedPronunciationStatus.correct,
            confidence: 0.89,
          ),
        ],
      ),
    ],
  ),
);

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

final contentMismatchResult = AssessmentResult(
  attemptId: 'attempt-content-mismatch',
  targetText: 'Hello world',
  scoreValid: false,
  scoreStatus: PronunciationScoreStatus.rejectedContentMismatch,
  model: const AssessmentModel(
    name: 'phoneme-only-demo-fallback',
    version: 'phoneme-only-mfa-logistic-v1',
    dataFreezeVersion: 'phoneme-data-freeze-v1',
    scoreMappingVersion: 'phoneme-aggregate-demo-v1',
  ),
  createdAt: DateTime.utc(2026, 7, 31),
  detailedFeedback: const PronunciationDetailedFeedback(
    available: false,
    phonemeAssessment: PronunciationPhonemeAssessment(
      available: false,
      reason: 'CONTENT_MISMATCH',
    ),
  ),
);
