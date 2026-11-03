import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';

/// Recognize explicit final-test markers only, not arbitrary "test" modules.
bool isFinalAssessmentModule(String? type) => const {
  'FINAL_TEST',
  'FINAL_ASSESSMENT',
}.contains(type?.trim().toUpperCase());

final class FinalEligibility {
  const FinalEligibility({
    required this.eligible,
    this.reason,
    this.roadmapVersion,
    this.activeSessionId,
    this.latestReportId,
  });
  final bool eligible;
  final String? reason;
  final int? roadmapVersion, activeSessionId, latestReportId;
}

final class FinalReport {
  const FinalReport({
    required this.id,
    required this.status,
    this.roadmapVersion,
    this.nextRoadmapVersion,
    this.cefrBefore,
    this.cefrAfter,
    this.skills,
    this.overview,
    this.feedback,
    this.recommendation,
    this.strengths = const [],
    this.weaknesses = const [],
  });
  final int id;
  final int? roadmapVersion, nextRoadmapVersion;
  final String status;
  final String? cefrBefore, cefrAfter;
  final Object? skills, overview, feedback, recommendation;
  final List<String> strengths, weaknesses;
  bool get ready => status == 'READY';
  bool get pending => status == 'PENDING';
}

enum FinalAssessmentFailure {
  notEligible,
  invalidContract,
  alreadyGenerated,
  completionUncertain,
  sessionChanged,
}

abstract interface class FinalAssessmentRepository {
  Future<Result<FinalEligibility>> eligibility();
  Future<Result<PlacementQuestion>> start();
  Future<Result<PlacementQuestion>> nextQuestion(int sessionId);
  Future<Result<PlacementQuestion>> submit(PlacementAnswerSubmission answer);
  Future<Result<PlacementQuestion>> submitAudio(
    PlacementPronunciationSubmission answer,
  );
  Future<Result<int>> complete(int sessionId);
  Future<Result<FinalReport>> report(int id);
  Future<Result<List<FinalReport>>> reports();
  Future<Result<RoadmapGenerationStatus>> generateRoadmap(int reportId);
}
