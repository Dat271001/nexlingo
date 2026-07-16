import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_model_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/probabilities_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_detailed_feedback_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

part 'assessment_response_dto.g.dart';

@JsonSerializable()
final class AssessmentResponseDto {
  const AssessmentResponseDto({
    required this.attemptId,
    required this.targetText,
    required this.score,
    required this.classification,
    required this.confidence,
    required this.probabilities,
    required this.model,
    required this.createdAt,
    this.detailedFeedbackAvailable,
    this.detailedFeedbackVersion,
    this.detailedStatusThresholdVersion,
    this.detailedFeedbackError,
    this.alignment,
    this.words,
  });

  factory AssessmentResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AssessmentResponseDtoFromJson(json);

  final String attemptId;
  final String targetText;
  final int score;
  final String classification;
  final double confidence;
  final ProbabilitiesResponseDto probabilities;
  final AssessmentModelDto model;
  final String createdAt;
  final bool? detailedFeedbackAvailable;
  final String? detailedFeedbackVersion;
  final String? detailedStatusThresholdVersion;
  final DetailedFeedbackErrorResponseDto? detailedFeedbackError;
  final AlignmentResponseDto? alignment;
  final List<WordFeedbackResponseDto>? words;

  Map<String, dynamic> toJson() => _$AssessmentResponseDtoToJson(this);

  AssessmentResult toEntity() {
    return AssessmentResult(
      attemptId: attemptId,
      targetText: targetText,
      score: score,
      classification: PronunciationClassification.fromString(classification),
      confidence: confidence,
      probabilities: probabilities.toEntity(),
      model: model.toEntity(),
      createdAt: DateTime.parse(createdAt),
      detailedFeedback: detailedFeedbackFromDtoFields(
        available: detailedFeedbackAvailable,
        version: detailedFeedbackVersion,
        statusThresholdVersion: detailedStatusThresholdVersion,
        error: detailedFeedbackError,
        alignment: alignment,
        words: words,
      ),
    );
  }
}
