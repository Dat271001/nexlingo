import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/placement_test/domain/entities/assessment_skill_result.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';

/// Completion evidence is separate from the asynchronously generated report.
final class FinalAssessmentCompletion {
  const FinalAssessmentCompletion({
    required this.assessmentId,
    this.overallCefr,
    this.assessmentModel,
    this.skills = const [],
  });
  final int assessmentId;
  final String? overallCefr, assessmentModel;
  final List<AssessmentSkillResult> skills;
}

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
    this.skipped = false,
    this.placementSkipped = false,
  });
  final int id;
  final int? roadmapVersion, nextRoadmapVersion;
  final String status;
  final String? cefrBefore, cefrAfter;
  final Object? skills, overview, feedback, recommendation;
  final List<String> strengths, weaknesses;
  final bool skipped, placementSkipped;
  bool get ready => status == 'READY';
  bool get pending => status == 'PENDING';
}

enum FinalAssessmentFailure {
  notEligible,
  invalidContract,
  alreadyGenerated,
  completionUncertain,
  sessionChanged,
  requestRejected,
}

final class NextRoadmapOptions {
  const NextRoadmapOptions({
    this.targetCefr,
    this.dailyStudyMinutes,
    this.focusSkills = const [],
  });
  static const levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  static const skills = [
    'VOCABULARY',
    'SPEAKING',
    'PRONUNCIATION',
    'READING',
    'LISTENING',
    'GRAMMAR',
  ];
  final String? targetCefr;
  final int? dailyStudyMinutes;
  final List<String> focusSkills;

  bool isValid({String? achievedCefr}) =>
      (dailyStudyMinutes == null ||
          (dailyStudyMinutes! >= 5 && dailyStudyMinutes! <= 120)) &&
      focusSkills.every(skills.contains) &&
      focusSkills.toSet().length == focusSkills.length &&
      (targetCefr == null ||
          (levels.contains(achievedCefr) &&
              levels.contains(targetCefr) &&
              levels.indexOf(targetCefr!) >= levels.indexOf(achievedCefr!)));
}

abstract interface class FinalAssessmentRepository {
  Future<Result<FinalEligibility>> eligibility();
  Future<Result<PlacementQuestion>> start();
  Future<Result<PlacementQuestion>> nextQuestion(int sessionId);
  Future<Result<PlacementQuestion>> submit(PlacementAnswerSubmission answer);
  Future<Result<PlacementQuestion>> submitAudio(
    PlacementPronunciationSubmission answer,
  );
  Future<Result<FinalAssessmentCompletion>> complete(int sessionId);
  Future<Result<FinalReport>> report(int id);
  Future<Result<List<FinalReport>>> reports();
  Future<Result<RoadmapGenerationStatus>> generateRoadmap(
    int reportId, {
    NextRoadmapOptions? options,
  });
}
