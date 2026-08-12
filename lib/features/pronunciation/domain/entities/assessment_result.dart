import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_practice_context.dart';

final class AssessmentResult {
  const AssessmentResult({
    required this.attemptId,
    required this.targetText,
    required this.model,
    required this.createdAt,
    this.score,
    this.classification,
    this.confidence,
    this.probabilities,
    this.detailedFeedback,
    this.contentMatch,
    this.audioQuality,
    this.rawPronunciationScore,
    this.rawPronunciationClassification,
    this.rawPronunciationConfidence,
    this.rawPronunciationProbabilities,
    this.finalScore,
    this.finalClassification,
    this.scoreValid,
    this.scoreStatus,
    this.practiceContext,
  });

  final String attemptId;
  final String targetText;
  final int? score;
  final PronunciationClassification? classification;
  final double? confidence;
  final AssessmentProbabilities? probabilities;
  final AssessmentModel model;
  final DateTime createdAt;
  final PronunciationDetailedFeedback? detailedFeedback;
  final PronunciationContentMatch? contentMatch;
  final PronunciationAudioQuality? audioQuality;
  final int? rawPronunciationScore;
  final PronunciationClassification? rawPronunciationClassification;
  final double? rawPronunciationConfidence;
  final AssessmentProbabilities? rawPronunciationProbabilities;
  final int? finalScore;
  final PronunciationClassification? finalClassification;
  final bool? scoreValid;
  final PronunciationScoreStatus? scoreStatus;
  final PronunciationPracticeContext? practiceContext;
}
