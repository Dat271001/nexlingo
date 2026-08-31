import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_page.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_test_view.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../helpers/fakes/fake_onboarding_repository.dart';

void main() {
  testWidgets(
    'verified placement intro renders Start and Skip without auto-starting',
    (tester) async {
      final repository = _PlacementRepositorySpy();

      await tester.pumpPlacement(repository);

      expect(
        find.byKey(const Key('placementStartSurveyButton')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('placementSkipButton')), findsOneWidget);
      expect(repository.startCalls, 0);
      expect(repository.skipCalls, 0);
    },
  );

  testWidgets(
    'ambiguous placement unsupported state renders neither Start nor Skip',
    (tester) async {
      await tester.pumpAccountSetupUnsupported();

      expect(
        find.byKey(const Key('onboardingStatusRetryButton')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('placementStartSurveyButton')), findsNothing);
      expect(find.byKey(const Key('placementSkipButton')), findsNothing);
      expect(find.textContaining('PLACEMENT_TEST'), findsOneWidget);
    },
  );

  testWidgets(
    'skip success requests backend setup status re-resolution without rendering Placement Result',
    (tester) async {
      var refreshCount = 0;
      final repository = _PlacementRepositorySpy();

      await tester.pumpPlacement(
        repository,
        onSetupStatusRefreshRequested: () => refreshCount += 1,
      );
      await tester.tap(find.byKey(const Key('placementSkipButton')));
      await tester.pump();
      await tester.pump();

      expect(refreshCount, 1);
      expect(repository.skipCalls, 1);
      expect(find.byKey(const Key('placementCefrLevelText')), findsNothing);
    },
  );

  testWidgets('skip success does not perform getPlacementResult', (
    tester,
  ) async {
    final repository = _PlacementRepositorySpy();

    await tester.pumpPlacement(repository);
    await tester.tap(find.byKey(const Key('placementSkipButton')));
    await tester.pump();
    await tester.pump();

    expect(repository.skipCalls, 1);
    expect(repository.resultCalls, 0);
  });

  testWidgets(
    'result CTA requests setup status retry instead of local Goal Survey guessing',
    (tester) async {
      var refreshCount = 0;
      final repository = _PlacementRepositorySpy(
        submitQuestion: _question(isCompleted: true),
      );

      await tester.pumpPlacement(
        repository,
        onSetupStatusRefreshRequested: () => refreshCount += 1,
      );
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('went'));
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('placementCefrLevelText')), findsOneWidget);

      await tester.tap(find.byKey(const Key('placementContinueToGoalButton')));
      await tester.pump();

      expect(refreshCount, 1);
      expect(find.byKey(const Key('goalSurveySubmitButton')), findsNothing);
    },
  );

  testWidgets(
    'placement question remains visible while submit is loading and after submit failure',
    (tester) async {
      const failure = AppFailure(
        code: AppErrorCode.server,
        message: 'Could not submit answer',
      );
      final submitCompleter = Completer<Result<PlacementQuestion>>();
      final repository = _PlacementRepositorySpy(
        submitResult: submitCompleter.future,
      );

      await tester.pumpPlacement(repository);
      await tester.tap(find.byKey(const Key('placementStartSurveyButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('went'));
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pump();

      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);

      submitCompleter.complete(
        const Result<PlacementQuestion>.failure(failure),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      expect(find.text('went'), findsOneWidget);
      expect(find.text('Could not submit answer'), findsOneWidget);
    },
  );
}

extension on WidgetTester {
  Future<void> pumpPlacement(
    _PlacementRepositorySpy repository, {
    VoidCallback? onSetupStatusRefreshRequested,
  }) async {
    await pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PlacementTestView(
            repository: repository,
            audioPlaybackRepository: const _StubAudioPlaybackRepository(),
            audioRecordingRepository: const _StubAudioRecordingRepository(),
            onSetupStatusRefreshRequested:
                onSetupStatusRefreshRequested ?? () {},
          ),
        ),
      ),
    );
  }

  Future<void> pumpAccountSetupUnsupported() async {
    await pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AccountSetupPage(
          destination: AccountSetupDestination(
            kind: AccountSetupDestinationKind.unsupported,
            status: _status(
              placementTestCompleted: false,
              goalSurveyCompleted: false,
              settingsCompleted: false,
              onboardingCompleted: false,
              nextStep: 'PLACEMENT_TEST',
            ),
            failure: const AppFailure(
              code: AppErrorCode.parsing,
              message: 'Ambiguous placement state',
            ),
          ),
          onboardingRepository: FakeOnboardingRepository(),
          goalSurveyRepository: const _StubGoalSurveyRepository(),
          placementTestRepository: _PlacementRepositorySpy(),
          audioPlaybackRepository: const _StubAudioPlaybackRepository(),
          audioRecordingRepository: const _StubAudioRecordingRepository(),
          onRetry: () {},
          onCompleted: () {},
        ),
      ),
    );
    await pumpAndSettle();
  }
}

OnboardingStatus _status({
  required bool placementTestCompleted,
  required bool goalSurveyCompleted,
  required bool settingsCompleted,
  required bool onboardingCompleted,
  required String nextStep,
}) {
  return OnboardingStatus(
    placementTestCompleted: placementTestCompleted,
    goalSurveyCompleted: goalSurveyCompleted,
    settingsCompleted: settingsCompleted,
    onboardingCompleted: onboardingCompleted,
    nextStep: OnboardingStep.fromRaw(nextStep),
    stepNumber: 1,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: null,
    dailyGoalXp: null,
    roadmapGenerated: false,
  );
}

final class _PlacementRepositorySpy implements PlacementTestRepository {
  _PlacementRepositorySpy({
    PlacementQuestion? startQuestion,
    PlacementQuestion? submitQuestion,
    Future<Result<PlacementQuestion>>? submitResult,
  }) : _startQuestion = startQuestion ?? _question(),
       _submitQuestion = submitQuestion ?? _question(id: 2, index: 2),
       _submitResult = submitResult;

  final PlacementQuestion _startQuestion;
  final PlacementQuestion _submitQuestion;
  final Future<Result<PlacementQuestion>>? _submitResult;
  int startCalls = 0;
  int skipCalls = 0;
  int submitCalls = 0;
  int completeCalls = 0;
  int resultCalls = 0;

  @override
  Future<Result<void>> completePlacementTest(int sessionId) async {
    completeCalls += 1;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementResult>> getPlacementResult() async {
    resultCalls += 1;
    return Result<PlacementResult>.success(_placementResult());
  }

  @override
  Future<Result<void>> skipPlacementTest() async {
    skipCalls += 1;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() async {
    startCalls += 1;
    return Result<PlacementQuestion>.success(_startQuestion);
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) {
    submitCalls += 1;
    final result = _submitResult;
    if (result != null) return result;
    return Future<Result<PlacementQuestion>>.value(
      Result<PlacementQuestion>.success(_submitQuestion),
    );
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  ) async {
    return Result<PlacementQuestion>.success(_submitQuestion);
  }
}

PlacementQuestion _question({
  int id = 1,
  int index = 1,
  bool isCompleted = false,
}) {
  return PlacementQuestion(
    sessionId: 91,
    id: id,
    type: PlacementQuestionType.multipleChoice,
    rawType: 'MULTIPLE_CHOICE',
    cefrLevel: 'A2',
    skill: 'GRAMMAR',
    timeoutSeconds: 30,
    content: const PlacementQuestionContent(
      prompt: 'What is the past tense of go?',
      passage: null,
      audioUrl: null,
      word: null,
      ipaTranscription: null,
      instruction: null,
      audioGuideUrl: null,
      explanation: null,
      raw: <String, dynamic>{},
    ),
    answers: const <PlacementAnswer>[
      PlacementAnswer(id: '0', label: 'A', value: 'went'),
      PlacementAnswer(id: '1', label: 'B', value: 'goed'),
    ],
    progress: const PlacementProgress(current: 1, total: 12),
    previousAnswerCorrect: null,
    previousCorrectAnswer: null,
    previousExplanation: null,
    isCompleted: isCompleted,
    result: null,
  );
}

PlacementResult _placementResult() {
  return const PlacementResult(
    cefrLevel: 'A2',
    totalQuestions: 12,
    correctAnswers: 8,
    vocabScore: 8,
    grammarScore: 7,
    readingScore: 6,
    listeningScore: 5,
    pronunciationScore: 4,
    radarChartData: <String, int>{},
    message: 'Your placement result is ready.',
    cefrDescription: 'Elementary',
    strengths: <String>['Grammar'],
    weaknesses: <String>['Listening'],
    roadmapGenerated: true,
    suggestedModules: <String>[],
    diagnosticTips: <String>[],
  );
}

final class _StubAudioPlaybackRepository implements AudioPlaybackRepository {
  const _StubAudioPlaybackRepository();

  @override
  Stream<PlaybackState> get playbackState =>
      const Stream<PlaybackState>.empty();

  @override
  Future<Result<void>> pause() async => const Result<void>.success(null);

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> playFromUrl(String url) async {
    return const Result<void>.success(null);
  }

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  Future<Result<void>> stop() async => const Result<void>.success(null);
}

final class _StubAudioRecordingRepository implements AudioRecordingRepository {
  const _StubAudioRecordingRepository();

  @override
  Stream<double> get amplitude => const Stream<double>.empty();

  @override
  Future<Result<void>> cancelRecording() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    return const Result<void>.success(null);
  }

  @override
  Stream<Duration> get recordingDuration => const Stream<Duration>.empty();

  @override
  Future<Result<void>> startRecording() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async {
    return Result<RecordedAudio>.success(
      RecordedAudio(
        filePath: 'recording.wav',
        duration: const Duration(seconds: 1),
        format: AudioFormat.standard(),
      ),
    );
  }
}

final class _StubGoalSurveyRepository implements GoalSurveyRepository {
  const _StubGoalSurveyRepository();

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) async {
    return const Result<void>.success(null);
  }
}
