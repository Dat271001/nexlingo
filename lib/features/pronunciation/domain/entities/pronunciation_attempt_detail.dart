import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';

final class PronunciationAttemptDetail {
  const PronunciationAttemptDetail({
    required this.attemptId,
    required this.targetText,
    required this.status,
    required this.createdAt,
    this.exerciseId,
    this.score,
    this.classification,
    this.confidence,
    this.probabilities,
    this.model,
    this.detailedFeedback,
    this.failureCode,
    this.failureMessage,
    this.failureRetryable,
    this.completedAt,
  });

  final String attemptId;
  final String? exerciseId;
  final String targetText;
  final PronunciationAttemptStatus status;
  final int? score;
  final PronunciationClassification? classification;
  final double? confidence;
  final AssessmentProbabilities? probabilities;
  final AssessmentModel? model;
  final PronunciationDetailedFeedback? detailedFeedback;
  final String? failureCode;
  final String? failureMessage;
  final bool? failureRetryable;
  final DateTime createdAt;
  final DateTime? completedAt;
}
