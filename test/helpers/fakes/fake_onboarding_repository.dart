import 'dart:async';

import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';

final class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({
    bool completed = true,
    OnboardingStatus? status,
    Result<OnboardingStatus>? statusResult,
    Completer<Result<OnboardingStatus>>? statusCompleter,
    Result<void>? completeResult,
    this.statusLoader,
    this.roadmapLoader,
    this.roadmapRetryAction,
    this.completeAction,
    this.settingsAction,
  }) : _completed = completed,
       _status = status,
       _statusResult = statusResult,
       _statusCompleter = statusCompleter,
       _completeResult = completeResult;

  bool _completed;
  final OnboardingStatus? _status;
  final Result<OnboardingStatus>? _statusResult;
  final Completer<Result<OnboardingStatus>>? _statusCompleter;
  final Result<void>? _completeResult;
  int statusCallCount = 0;
  int completeCallCount = 0;
  int roadmapCallCount = 0;
  int roadmapRetryCallCount = 0;
  int settingsCallCount = 0;
  OnboardingSettingsSubmission? lastSettings;
  final Future<Result<OnboardingRoadmap>> Function()? roadmapLoader;
  final Future<Result<void>> Function()? roadmapRetryAction;
  final Future<Result<void>> Function()? completeAction;
  final Future<Result<void>> Function()? settingsAction;
  final Future<Result<OnboardingStatus>> Function()? statusLoader;

  void completeStatus(OnboardingStatus status) {
    _statusCompleter?.complete(Result<OnboardingStatus>.success(status));
  }

  @override
  Future<Result<void>> completeOnboarding() async {
    completeCallCount += 1;
    if (completeAction != null) return completeAction!();
    final result = _completeResult;
    if (result != null) {
      return result;
    }
    _completed = true;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementResult>> completePlacementTest(int sessionId) async {
    return Result<PlacementResult>.success(_placementResult());
  }

  @override
  Future<Result<PlacementQuestion>> getNextQuestion(int sessionId) async {
    return Result<PlacementQuestion>.success(_placementQuestion());
  }

  @override
  Future<Result<PlacementResult>> getPlacementResult() async {
    return Result<PlacementResult>.success(_placementResult());
  }

  @override
  Future<Result<OnboardingStatus>> getStatus() async {
    statusCallCount += 1;
    if (statusLoader != null) return statusLoader!();
    final delayed = _statusCompleter;
    if (delayed != null) {
      return delayed.future;
    }
    final statusResult = _statusResult;
    if (statusResult != null) return statusResult;
    final status = _status;
    if (status != null) return Result<OnboardingStatus>.success(status);
    return Result<OnboardingStatus>.success(
      _defaultStatus(completed: _completed),
    );
  }

  @override
  Future<Result<void>> saveSettings(
    OnboardingSettingsSubmission submission,
  ) async {
    settingsCallCount++;
    lastSettings = submission;
    if (settingsAction != null) return settingsAction!();
    return const Result<void>.success(null);
  }

  @override
  Future<Result<OnboardingRoadmap>> getRoadmap() async {
    roadmapCallCount++;
    return roadmapLoader == null
        ? const Result.success(
            OnboardingRoadmap(cefrLevel: 'A2', totalWeeks: 8),
          )
        : roadmapLoader!();
  }

  @override
  Future<Result<void>> retryRoadmap() async {
    roadmapRetryCallCount++;
    return roadmapRetryAction == null
        ? const Result.success(null)
        : roadmapRetryAction!();
  }

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() async {
    return Result<PlacementQuestion>.success(_placementQuestion());
  }

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) async {
    return Result<PlacementQuestion>.success(_placementQuestion());
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  ) async {
    return Result<PlacementQuestion>.success(_placementQuestion());
  }
}

OnboardingStatus _defaultStatus({required bool completed}) {
  return OnboardingStatus(
    goalSurveyCompleted: completed,
    placementTestCompleted: completed,
    settingsCompleted: completed,
    onboardingCompleted: completed,
    nextStep: OnboardingStep.fromRaw(completed ? 'COMPLETE' : 'PLACEMENT_TEST'),
    stepNumber: completed ? 3 : 1,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: completed ? 'A2' : null,
    dailyGoalXp: completed ? 20 : null,
    roadmapGenerated: completed,
  );
}

PlacementQuestion _placementQuestion() {
  return const PlacementQuestion(
    sessionId: 1,
    id: 1,
    type: PlacementQuestionType.multipleChoice,
    rawType: 'MULTIPLE_CHOICE',
    cefrLevel: 'A1',
    skill: 'GRAMMAR',
    timeoutSeconds: 30,
    content: PlacementQuestionContent(
      prompt: 'Choose the correct answer.',
      passage: null,
      audioUrl: null,
      word: null,
      ipaTranscription: null,
      instruction: null,
      audioGuideUrl: null,
      explanation: null,
      raw: <String, dynamic>{},
    ),
    answers: <PlacementAnswer>[
      PlacementAnswer(id: '0', label: 'A', value: 'A'),
    ],
    progress: PlacementProgress(current: 1, total: 1),
    previousAnswerCorrect: null,
    previousCorrectAnswer: null,
    previousExplanation: null,
    isCompleted: false,
    result: null,
  );
}

PlacementResult _placementResult() {
  return const PlacementResult(
    cefrLevel: 'A2',
    totalQuestions: 1,
    correctAnswers: 1,
    vocabScore: 1,
    grammarScore: 1,
    readingScore: 0,
    listeningScore: 0,
    pronunciationScore: 0,
    radarChartData: <String, int>{},
    message: 'Done',
    cefrDescription: 'Elementary',
    strengths: <String>[],
    weaknesses: <String>[],
    roadmapGenerated: true,
    suggestedModules: <String>[],
    diagnosticTips: <String>[],
  );
}
