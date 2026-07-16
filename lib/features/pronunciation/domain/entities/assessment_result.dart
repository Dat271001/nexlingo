import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';

final class AssessmentResult {
  const AssessmentResult({
    required this.attemptId,
    required this.targetText,
    required this.score,
    required this.classification,
    required this.confidence,
    required this.probabilities,
    required this.model,
    required this.createdAt,
    this.detailedFeedback,
    this.contentMatch,
    this.rawPronunciationScore,
    this.rawPronunciationClassification,
    this.rawPronunciationConfidence,
    this.rawPronunciationProbabilities,
    this.finalScore,
    this.finalClassification,
    this.scoreValid,
    this.scoreStatus,
  });

  final String attemptId;
  final String targetText;
  final int score;
  final PronunciationClassification classification;
  final double confidence;
  final AssessmentProbabilities probabilities;
  final AssessmentModel model;
  final DateTime createdAt;
  final PronunciationDetailedFeedback? detailedFeedback;
  final PronunciationContentMatch? contentMatch;
  final int? rawPronunciationScore;
  final PronunciationClassification? rawPronunciationClassification;
  final double? rawPronunciationConfidence;
  final AssessmentProbabilities? rawPronunciationProbabilities;
  final int? finalScore;
  final PronunciationClassification? finalClassification;
  final bool? scoreValid;
  final PronunciationScoreStatus? scoreStatus;
}
