import 'dart:async';

import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

final class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({
    bool completed = true,
    OnboardingStatus? status,
    Result<OnboardingStatus>? statusResult,
    Completer<Result<OnboardingStatus>>? statusCompleter,
    Result<void>? completeResult,
    this.statusLoader,
    this.progressLoader,
    this.roadmapLoader,
    this.roadmapRetryAction,
    this.completeAction,
    this.settingsAction,
    this.roadmapStatusLoader,
  }) : _completed = completed,
       _status = status,
       _statusResult = statusResult,
       _statusCompleter = statusCompleter,
       _completeResult = completeResult;

  final Future<Result<RoadmapProgress>> Function()? progressLoader;
  int progressCallCount = 0;

  @override
  Future<Result<RoadmapProgress>> getRoadmapProgress() async {
    progressCallCount++;
    return progressLoader == null
        ? Result.success(RoadmapProgress())
        : progressLoader!();
  }

  bool _completed;
  final OnboardingStatus? _status;
  final Result<OnboardingStatus>? _statusResult;
  final Completer<Result<OnboardingStatus>>? _statusCompleter;
  final Result<void>? _completeResult;
  int statusCallCount = 0;
  int completeCallCount = 0;
  int roadmapCallCount = 0;
  int roadmapStatusCallCount = 0;
  final Future<Result<RoadmapGenerationStatus>> Function()? roadmapStatusLoader;

  @override
  Future<Result<RoadmapGenerationStatus>> getRoadmapStatus() async {
    roadmapStatusCallCount++;
    return roadmapStatusLoader == null
        ? const Result.success(
            RoadmapGenerationStatus(kind: RoadmapGenerationKind.processing),
          )
        : roadmapStatusLoader!();
  }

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
}

OnboardingStatus _defaultStatus({required bool completed}) {
  return OnboardingStatus(
    goalSurveyCompleted: completed,
    placementTestCompleted: completed,
    settingsCompleted: completed,
    onboardingCompleted: completed,
    nextStep: OnboardingStep.fromRaw(
      completed ? 'COMPLETED' : 'PLACEMENT_TEST',
    ),
    stepNumber: completed ? 3 : 1,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: completed ? 'A2' : null,
    dailyGoalXp: completed ? 20 : null,
    dailyGoalOptions: const [10, 20, 30, 50],
    roadmapGenerated: completed,
  );
}
