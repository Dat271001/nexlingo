import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_attempt_detail_screen.dart';

import 'pronunciation_bloc_test_fixtures.dart';
import 'pronunciation_widget_test_app.dart';

void main() {
  tearDown(() async {
    if (getIt.isRegistered<PronunciationDetailBloc>()) {
      await getIt.unregister<PronunciationDetailBloc>();
    }
  });

  testWidgets('renders populated attempt detail metadata', (tester) async {
    final repository = StubAttemptRepository(
      detailResult: Result.success(
        PronunciationAttemptDetail(
          attemptId: 'attempt-1',
          targetText: 'Hello world',
          status: PronunciationAttemptStatus.completed,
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
          detailedFeedback: const PronunciationDetailedFeedback(
            available: true,
            version: 'detailed-feedback-v1',
            words: <PronunciationWordFeedback>[
              PronunciationWordFeedback(
                index: 0,
                text: 'Hello',
                status: DetailedPronunciationStatus.correct,
                displaySegments: <PronunciationDisplaySegment>[
                  PronunciationDisplaySegment(
                    text: 'Hello',
                    startChar: 0,
                    endChar: 5,
                    status: DetailedPronunciationStatus.correct,
                  ),
                ],
              ),
            ],
          ),
          createdAt: DateTime.utc(2026, 7, 15),
        ),
      ),
    );
    getIt.registerFactory<PronunciationDetailBloc>(
      () => PronunciationDetailBloc(repository: repository),
    );

    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: PronunciationAttemptDetailScreen(attemptId: 'attempt-1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Attempt detail'), findsOneWidget);
    expect(find.text('92'), findsOneWidget);
    expect(find.text('Pronunciation details'), findsOneWidget);
    expect(find.text('Hello', findRichText: true), findsOneWidget);

    await tester.ensureVisible(find.text('Technical details'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Technical details'));
    await tester.pumpAndSettle();

    expect(find.text('attempt-1'), findsOneWidget);
    expect(find.text('94.0%'), findsNWidgets(2));
    expect(find.text('wav2vec2'), findsOneWidget);
    expect(find.text('2026-07'), findsOneWidget);
    expect(find.text('detailed-feedback-v1'), findsOneWidget);
  });
}
