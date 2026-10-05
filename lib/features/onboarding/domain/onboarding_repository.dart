import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';

import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';

abstract interface class OnboardingRepository {
  Future<Result<RoadmapProgress>> getRoadmapProgress();

  Future<Result<OnboardingStatus>> getStatus();

  Future<Result<OnboardingRoadmap>> getRoadmap();

  Future<Result<RoadmapGenerationStatus>> getRoadmapStatus();

  Future<Result<void>> retryRoadmap();

  Future<Result<void>> saveSettings(OnboardingSettingsSubmission submission);

  Future<Result<void>> completeOnboarding();
}
