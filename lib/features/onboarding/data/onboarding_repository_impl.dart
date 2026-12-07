import 'package:flutter/foundation.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_api_envelopes.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_failure_mapper.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

final class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl({
    required OnboardingRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final OnboardingRemoteDataSource _remoteDataSource;

  @override
  Future<Result<RoadmapProgress>> getRoadmapProgress() =>
      _mapOnboardingCall(() async {
        final dto = await _remoteDataSource.getRoadmapProgress();
        return RoadmapProgress(
          roadmapVersion: dto.roadmapVersion,
          cefrLevel: dto.cefrLevel,
          currentCefrLevel: dto.currentCefrLevel,
          targetCefrLevel: dto.targetCefrLevel,
          totalWeeks: dto.totalWeeks,
          completedWeeks: dto.completedWeeks,
          currentWeek: dto.currentWeek,
          currentDay: dto.currentDay,
          totalModules: dto.totalModules,
          completedModules: dto.completedModules,
          percentCompleted: dto.percentCompleted,
          nextSuggestedModule: dto.nextSuggestedModule,
          milestones: _mapMilestones(dto.milestones),
        );
      });

  @override
  Future<Result<RoadmapGenerationStatus>> getRoadmapStatus() =>
      _mapOnboardingCall(() async {
        final dto = await _remoteDataSource.getRoadmapStatus();
        return RoadmapGenerationStatus(
          kind: switch (dto.status?.trim().toUpperCase()) {
            'PENDING' => RoadmapGenerationKind.pending,
            'PROCESSING' => RoadmapGenerationKind.processing,
            'READY' => RoadmapGenerationKind.ready,
            'FAILED' => RoadmapGenerationKind.failed,
            _ => RoadmapGenerationKind.unknown,
          },
          retryAfterMs: dto.retryAfterMs,
        );
      });

  @override
  Future<Result<void>> retryRoadmap() =>
      _mapOnboardingCall(_remoteDataSource.retryRoadmap);

  @override
  Future<Result<OnboardingRoadmap>> getRoadmap() =>
      _mapOnboardingCall(() async {
        final dto = await _remoteDataSource.getRoadmap();
        return OnboardingRoadmap(
          cefrLevel: dto.cefrLevel,
          totalWeeks: dto.totalWeeks,
          milestones: _mapMilestones(dto.milestones),
        );
      });

  @override
  Future<Result<void>> completeOnboarding() {
    return _mapOnboardingCall(_remoteDataSource.completeOnboarding);
  }

  @override
  Future<Result<OnboardingStatus>> getStatus() {
    return _mapOnboardingCall(() async {
      final dto = await _remoteDataSource.getStatus();
      return _mapOnboardingStatus(dto);
    });
  }

  @override
  Future<Result<void>> saveSettings(OnboardingSettingsSubmission submission) {
    if (submission.dailyGoalXp <= 0) {
      return Future.value(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Invalid daily goal.',
          ),
        ),
      );
    }
    return _mapOnboardingCall(
      () => _remoteDataSource.saveSettings(
        OnboardingSettingsRequestDto(
          dailyGoalXp: submission.dailyGoalXp,
          reminderTime: submission.reminderTime,
        ),
      ),
    );
  }
}

Future<Result<T>> _mapOnboardingCall<T>(Future<T> Function() action) async {
  try {
    return Result<T>.success(await action());
  } on OnboardingApiResponseContractException catch (error) {
    return Result<T>.failure(
      AppFailure(
        code: AppErrorCode.parsing,
        message: 'Response data could not be parsed',
        cause: error,
      ),
    );
  } catch (error) {
    return Result<T>.failure(mapOnboardingFailure(error));
  }
}

OnboardingStatus _mapOnboardingStatus(OnboardingStatusResponseDto dto) {
  return OnboardingStatus(
    goalSurveyCompleted: dto.goalSurveyCompleted,
    placementTestCompleted: dto.placementTestCompleted,
    settingsCompleted: dto.settingsCompleted,
    onboardingCompleted: dto.onboardingCompleted,
    nextStep: OnboardingStep.fromRaw(dto.nextStep),
    stepNumber: dto.stepNumber,
    totalSteps: dto.totalSteps,
    userName: dto.userName,
    placementCefrLevel: dto.placementCefrLevel,
    dailyGoalXp: dto.dailyGoalXp,
    dailyGoalOptions: List.unmodifiable(
      dto.dailyGoalOptions.where((value) => value > 0).toSet(),
    ),
    roadmapGenerated: dto.roadmapGenerated ?? false,
    roadmapStatus: dto.roadmapStatus,
    roadmapRetryAfterMs: dto.roadmapRetryAfterMs,
    activePlacementSessionId: dto.activePlacementSessionId,
  );
}

List<OnboardingMilestone> _mapMilestones(List<OnboardingMilestoneDto> values) =>
    List.unmodifiable(
      values.map(
        (week) => OnboardingMilestone(
          weekNumber: week.weekNumber,
          title: week.title,
          description: week.description,
          status: week.status,
          progressPercent: week.progressPercent,
          isAccessible: week.isAccessible,
          isCompleted: week.isCompleted,
          unlockCondition: _mapUnlockCondition(week.unlockCondition),
          currentDay: week.currentDay,
          days: _mapDays(week.days),
          modules: List.unmodifiable(
            week.modules.map(
              (module) => OnboardingRoadmapModule(
                type: module.type,
                title: module.title,
                topicId: module.topicId,
                itemCount: module.itemCount,
                cefrLevel: module.cefrLevel,
                moduleKey: module.moduleKey,
                contentVersion: module.contentVersion,
                contentItemIds: List.unmodifiable(module.contentItemIds),
                kind: RoadmapModuleKind.fromApi(module.type),
                isAccessible: module.isAccessible,
                isCompleted: module.isCompleted,
                unlockCondition: _mapUnlockCondition(module.unlockCondition),
                status: _moduleStatus(module.status),
                doneCount: module.doneCount,
                totalCount: module.totalCount,
                progressPercent: module.progressPercent,
                days: _mapDays(module.days),
              ),
            ),
          ),
        ),
      ),
    );

List<RoadmapLearningDay> _mapDays(List<RoadmapLearningDayDto> values) =>
    List.unmodifiable(
      values.map(
        (day) => RoadmapLearningDay(
          dayNumber: day.dayNumber,
          totalCount: day.totalCount,
          doneCount: day.doneCount,
          isCompleted: day.isCompleted,
          contentItemIds: List.unmodifiable(day.contentItemIds),
          remainingContentItemIds: day.remainingContentItemIds == null
              ? null
              : List.unmodifiable(day.remainingContentItemIds!),
        ),
      ),
    );

RoadmapUnlockCondition? _mapUnlockCondition(RoadmapUnlockConditionDto? dto) =>
    dto == null
    ? null
    : RoadmapUnlockCondition(
        reasonCode: dto.reasonCode,
        prerequisiteWeek: dto.prerequisiteWeek,
      );

RoadmapModuleStatus _moduleStatus(String? raw) {
  final value = switch (raw?.trim().toUpperCase()) {
    'COMPLETED' => RoadmapModuleStatus.completed,
    'IN_PROGRESS' => RoadmapModuleStatus.inProgress,
    'AVAILABLE' => RoadmapModuleStatus.available,
    'LOCKED' => RoadmapModuleStatus.locked,
    _ => RoadmapModuleStatus.unknown,
  };
  if (raw != null && value == RoadmapModuleStatus.unknown && kDebugMode) {
    debugPrint('[Nexlingo][DEBUG] Unsupported roadmap module status.');
  }
  return value;
}
