import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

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
  });

  final String attemptId;
  final String targetText;
  final int score;
  final PronunciationClassification classification;
  final double confidence;
  final AssessmentProbabilities probabilities;
  final AssessmentModel model;
  final DateTime createdAt;
}
