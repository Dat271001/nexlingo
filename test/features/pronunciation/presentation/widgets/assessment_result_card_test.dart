import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/assessment_result_card.dart';

import 'pronunciation_widget_test_app.dart';

void main() {
  testWidgets('places retry action at the end of the result header', (
    tester,
  ) async {
    await tester.pumpWidget(
      PronunciationWidgetTestApp(
        child: Scaffold(
          body: AssessmentResultCard(result: _assessmentResult, onRetry: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final titleRect = tester.getRect(find.text('Assessment Result'));
    final retryRect = tester.getRect(
      find.widgetWithText(TextButton, 'Try Again'),
    );

    expect(
      (titleRect.center.dy - retryRect.center.dy).abs(),
      lessThanOrEqualTo(1),
    );
    expect(titleRect.left, lessThan(retryRect.left));
  });

  testWidgets('hides recognized sentence because ASR text can be unreliable', (
    tester,
  ) async {
    await tester.pumpWidget(
      PronunciationWidgetTestApp(
        child: Scaffold(body: AssessmentResultCard(result: _contentMismatch)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Recognized sentence: i would like coffee'), findsNothing);
  });

  testWidgets('renders returned phoneme feedback without requiring word tap', (
    tester,
  ) async {
    await tester.pumpWidget(
      PronunciationWidgetTestApp(
        child: Scaffold(body: AssessmentResultCard(result: _phonemeResult)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Phoneme details'), findsOneWidget);
    expect(find.text('HH: Correct'), findsOneWidget);
    expect(find.text('AH: Nearly correct'), findsOneWidget);
  });
}

final AssessmentResult _assessmentResult = AssessmentResult(
  attemptId: 'attempt-1',
  targetText: 'Hello world',
  score: 92,
  classification: PronunciationClassification.correct,
  confidence: 0.94,
  probabilities: const AssessmentProbabilities(
    wrong: 0.01,
    nearlyCorrect: 0.05,
    correct: 0.94,
  ),
  model: const AssessmentModel(
    name: 'wav2vec2',
    version: '1.0.0',
    dataFreezeVersion: '2026-07',
    scoreMappingVersion: '1',
  ),
  createdAt: DateTime.utc(2026, 7, 15),
);

final AssessmentResult _contentMismatch = AssessmentResult(
  attemptId: 'attempt-2',
  targetText: 'Hello world',
  score: 30,
  classification: PronunciationClassification.wrong,
  confidence: 0.70,
  probabilities: const AssessmentProbabilities(
    wrong: 0.70,
    nearlyCorrect: 0.20,
    correct: 0.10,
  ),
  model: const AssessmentModel(
    name: 'wav2vec2',
    version: '1.0.0',
    dataFreezeVersion: '2026-07',
    scoreMappingVersion: '1',
  ),
  contentMatch: const PronunciationContentMatch(
    version: 'content-match-gate-v1',
    status: ContentMatchStatus.mismatched,
    recognizedText: 'i would like coffee',
    normalizedTargetText: 'hello world',
    normalizedRecognizedText: 'i would like coffee',
    asrConfidence: 0.82,
    alignmentConfidence: 0.20,
    wordErrorRate: 1.0,
    characterErrorRate: 0.85,
    targetWordCoverage: 0.0,
    matchedWordRatio: 0.0,
    missingWordRatio: 1.0,
    substitutionRatio: 1.0,
    extraWordRatio: 0.0,
    speechCoverage: 0.91,
  ),
  scoreStatus: PronunciationScoreStatus.rejectedContentMismatch,
  createdAt: DateTime.utc(2026, 7, 15),
);

final AssessmentResult _phonemeResult = AssessmentResult(
  attemptId: 'attempt-3',
  targetText: 'Hello',
  score: 88,
  classification: PronunciationClassification.correct,
  confidence: 0.91,
  model: const AssessmentModel(
    name: 'phoneme-acoustic-logistic-safety-champion-v1',
    version: '1.0.0',
    dataFreezeVersion: '2026-07',
    scoreMappingVersion: '1',
  ),
  detailedFeedback: const PronunciationDetailedFeedback(
    available: true,
    version: 'phoneme-feedback-v1',
    words: <PronunciationWordFeedback>[
      PronunciationWordFeedback(
        index: 0,
        text: 'Hello',
        score: 88,
        status: DetailedPronunciationStatus.correct,
        phonemes: <PronunciationPhonemeFeedback>[
          PronunciationPhonemeFeedback(
            index: 0,
            symbol: 'HH',
            score: 96,
            status: DetailedPronunciationStatus.correct,
          ),
          PronunciationPhonemeFeedback(
            index: 1,
            symbol: 'AH',
            score: 73,
            status: DetailedPronunciationStatus.nearlyCorrect,
          ),
        ],
        displaySegments: <PronunciationDisplaySegment>[
          PronunciationDisplaySegment(
            text: 'Hello',
            startChar: 0,
            endChar: 5,
            status: DetailedPronunciationStatus.correct,
            phonemeIndexes: <int>[0, 1],
          ),
        ],
      ),
    ],
  ),
  createdAt: DateTime.utc(2026, 7, 15),
);
