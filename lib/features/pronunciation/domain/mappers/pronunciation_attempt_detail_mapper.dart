import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';

AssessmentResult? mapPronunciationAttemptDetailToAssessmentResult(
  PronunciationAttemptDetail detail,
) {
  final model = detail.model;
  if (model == null) {
    return null;
  }

  return AssessmentResult(
    attemptId: detail.attemptId,
    targetText: detail.targetText,
    score: detail.score,
    classification: detail.classification,
    confidence: detail.confidence,
    probabilities: detail.probabilities,
    model: model,
    createdAt: detail.createdAt,
    detailedFeedback: detail.detailedFeedback,
    contentMatch: detail.contentMatch,
    audioQuality: detail.audioQuality,
    rawPronunciationScore: detail.rawPronunciationScore,
    rawPronunciationClassification: detail.rawPronunciationClassification,
    rawPronunciationConfidence: detail.rawPronunciationConfidence,
    rawPronunciationProbabilities: detail.rawPronunciationProbabilities,
    finalScore: detail.finalScore,
    finalClassification: detail.finalClassification,
    scoreValid: detail.scoreValid,
    scoreStatus: detail.scoreStatus,
  );
}
