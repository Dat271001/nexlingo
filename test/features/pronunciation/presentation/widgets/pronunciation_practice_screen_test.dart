import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_failure_details.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_practice_target.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart';

import 'pronunciation_bloc_test_fixtures.dart';
import 'pronunciation_widget_test_app.dart';

void main() {
  tearDown(() async {
    if (getIt.isRegistered<PronunciationPracticeBloc>()) {
      await getIt.unregister<PronunciationPracticeBloc>();
    }
  });

  testWidgets('renders a successful assessment result', (tester) async {
    final fixture = _fixture();
    getIt.registerFactory<PronunciationPracticeBloc>(() => fixture.bloc);

    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: PronunciationPracticeScreen(exerciseId: 'exercise-1'),
      ),
    );
    await _pumpUntilReady(tester, fixture.bloc);
    _emitState(
      fixture.bloc,
      PronunciationPracticeState(
        status: PronunciationPracticeStatus.assessmentSuccess,
        exercise: testExercise,
        practiceTarget: testPracticeTarget,
        assessmentResult: assessmentResult,
      ),
    );
    await tester.pump();

    expect(find.text('Assessment Result'), findsOneWidget);
    expect(find.text('Pronunciation details'), findsOneWidget);
  });

  testWidgets('surfaces detailed analysis failure with the fast result', (
    tester,
  ) async {
    final fixture = _fixture();
    getIt.registerFactory<PronunciationPracticeBloc>(() => fixture.bloc);

    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: PronunciationPracticeScreen(exerciseId: 'exercise-1'),
      ),
    );
    await _pumpUntilReady(tester, fixture.bloc);
    _emitState(
      fixture.bloc,
      PronunciationPracticeState(
        status: PronunciationPracticeStatus.assessmentSuccess,
        exercise: testExercise,
        practiceTarget: testPracticeTarget,
        assessmentResult: assessmentResult,
        failure: const AppFailure(
          code: AppErrorCode.server,
          message: 'Detailed pronunciation analysis failed.',
          cause: PronunciationFailureDetails(
            code: 'PHONEME_ANALYSIS_FAILED',
            message: 'Detailed pronunciation analysis failed.',
            attemptId: 'attempt-1',
          ),
        ),
        failureDetails: const PronunciationFailureDetails(
          code: 'PHONEME_ANALYSIS_FAILED',
          message: 'Detailed pronunciation analysis failed.',
          attemptId: 'attempt-1',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Assessment Result'), findsOneWidget);
    expect(
      find.text('Detailed pronunciation analysis failed.'),
      findsOneWidget,
    );
  });

  testWidgets('explains that a recoverable failure kept the recording', (
    tester,
  ) async {
    final fixture = _fixture();
    getIt.registerFactory<PronunciationPracticeBloc>(() => fixture.bloc);

    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: PronunciationPracticeScreen(exerciseId: 'exercise-1'),
      ),
    );
    await _pumpUntilReady(tester, fixture.bloc);
    _emitState(
      fixture.bloc,
      PronunciationPracticeState(
        status: PronunciationPracticeStatus.recoverableError,
        exercise: testExercise,
        practiceTarget: testPracticeTarget,
        recordedAudio: testRecordedAudio,
        failure: const AppFailure(
          code: AppErrorCode.timeout,
          message: 'The assessment timed out.',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Your recording was kept.'), findsOneWidget);
  });

  testWidgets('cancels an upload when cancellation is available', (
    tester,
  ) async {
    final fixture = _fixture();
    getIt.registerFactory<PronunciationPracticeBloc>(() => fixture.bloc);

    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: PronunciationPracticeScreen(exerciseId: 'exercise-1'),
      ),
    );
    await _pumpUntilReady(tester, fixture.bloc);
    _emitState(
      fixture.bloc,
      PronunciationPracticeState(
        status: PronunciationPracticeStatus.uploading,
        exercise: testExercise,
        practiceTarget: testPracticeTarget,
        recordedAudio: testRecordedAudio,
        uploadProgress: 0.42,
        uploadCanBeCancelled: true,
      ),
    );
    await tester.pump();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel upload'));
    await tester.pump();

    expect(fixture.bloc.state.status, PronunciationPracticeStatus.recorded);
  });

  testWidgets('disables upload cancellation when it is unavailable', (
    tester,
  ) async {
    final fixture = _fixture();
    getIt.registerFactory<PronunciationPracticeBloc>(() => fixture.bloc);

    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: PronunciationPracticeScreen(exerciseId: 'exercise-1'),
      ),
    );
    await _pumpUntilReady(tester, fixture.bloc);
    _emitState(
      fixture.bloc,
      PronunciationPracticeState(
        status: PronunciationPracticeStatus.uploading,
        exercise: testExercise,
        practiceTarget: testPracticeTarget,
        recordedAudio: testRecordedAudio,
        uploadProgress: 0.42,
      ),
    );
    await tester.pump();

    final button = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Cancel upload'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('shows upload cancellation feedback after cancelling completes', (
    tester,
  ) async {
    final fixture = _fixture();
    getIt.registerFactory<PronunciationPracticeBloc>(() => fixture.bloc);

    await tester.pumpWidget(
      const PronunciationWidgetTestApp(
        child: PronunciationPracticeScreen(exerciseId: 'exercise-1'),
      ),
    );
    await _pumpUntilReady(tester, fixture.bloc);
    _emitState(
      fixture.bloc,
      PronunciationPracticeState(
        status: PronunciationPracticeStatus.uploading,
        exercise: testExercise,
        practiceTarget: testPracticeTarget,
        recordedAudio: testRecordedAudio,
        uploadProgress: 0.42,
        uploadCanBeCancelled: true,
      ),
    );
    await tester.pump();
    _emitState(
      fixture.bloc,
      PronunciationPracticeState(
        status: PronunciationPracticeStatus.uploadCancelling,
        exercise: testExercise,
        practiceTarget: testPracticeTarget,
        recordedAudio: testRecordedAudio,
      ),
    );
    await tester.pump();
    _emitState(
      fixture.bloc,
      PronunciationPracticeState(
        status: PronunciationPracticeStatus.recorded,
        exercise: testExercise,
        practiceTarget: testPracticeTarget,
        recordedAudio: testRecordedAudio,
      ),
    );
    await tester.pump();

    expect(find.text('Upload cancelled'), findsOneWidget);
  });
}

PracticeBlocFixture _fixture() {
  return PracticeBlocFixture(
    assessmentResult: Completer<Result<AssessmentResult>>().future,
  );
}

Future<void> _pumpUntilReady(
  WidgetTester tester,
  PronunciationPracticeBloc bloc,
) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (bloc.state.status == PronunciationPracticeStatus.ready) {
      return;
    }
    await tester.pump(const Duration(milliseconds: 10));
  }
  throw StateError('Exercise did not reach the ready state.');
}

void _emitState(
  PronunciationPracticeBloc bloc,
  PronunciationPracticeState state,
) {
  // The final BLoC cannot be replaced by MockBloc; transition tests live in
  // pronunciation_practice_bloc_test.dart, while this suite verifies rendering.
  // ignore: invalid_use_of_protected_member
  bloc.emit(state);
}

final AssessmentResult assessmentResult = AssessmentResult(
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

final PronunciationPracticeTarget testPracticeTarget =
    PronunciationPracticeTarget.sentence(testExercise);

const RecordedAudio testRecordedAudio = RecordedAudio(
  filePath: 'test-recording.wav',
  duration: Duration(seconds: 2),
  format: AudioFormat(
    mimeType: 'audio/wav',
    sampleRate: 16000,
    channels: 1,
    bitDepth: 16,
  ),
);
