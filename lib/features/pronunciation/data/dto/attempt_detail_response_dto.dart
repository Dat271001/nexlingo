import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_model_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/probabilities_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_audio_quality_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_content_match_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_detailed_feedback_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';

part 'attempt_detail_response_dto.g.dart';

@JsonSerializable()
final class AttemptDetailResponseDto {
  const AttemptDetailResponseDto({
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
    this.detailedFeedbackAvailable,
    this.detailedFeedbackVersion,
    this.detailedStatusThresholdVersion,
    this.detailedFeedbackError,
    this.alignment,
    this.phonemeAssessment,
    this.words,
    this.failureCode,
    this.failureMessage,
    this.failureRetryable,
    this.completedAt,
  });

  factory AttemptDetailResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AttemptDetailResponseDtoFromJson(json);

  final String attemptId;
  final String? exerciseId;
  final String targetText;
  final String status;
  final int? score;
  final String? classification;
  final double? confidence;
  final ProbabilitiesResponseDto? probabilities;
  final AssessmentModelDto? model;
  final ContentMatchResponseDto? contentMatch;
  final AudioQualityResponseDto? audioQuality;
  final int? rawPronunciationScore;
  final String? rawPronunciationClassification;
  final double? rawPronunciationConfidence;
  final ProbabilitiesResponseDto? rawPronunciationProbabilities;
  final int? finalScore;
  final String? finalClassification;
  final bool? scoreValid;
  final String? scoreStatus;
  final bool? detailedFeedbackAvailable;
  final String? detailedFeedbackVersion;
  final String? detailedStatusThresholdVersion;
  final DetailedFeedbackErrorResponseDto? detailedFeedbackError;
  final AlignmentResponseDto? alignment;
  final PhonemeAssessmentResponseDto? phonemeAssessment;
  final List<WordFeedbackResponseDto>? words;
  final String? failureCode;
  final String? failureMessage;
  final bool? failureRetryable;
  final String createdAt;
  final String? completedAt;

  Map<String, dynamic> toJson() => _$AttemptDetailResponseDtoToJson(this);

  PronunciationAttemptDetail toEntity() {
    return PronunciationAttemptDetail(
      attemptId: attemptId,
      exerciseId: exerciseId,
      targetText: targetText,
      status: PronunciationAttemptStatus.fromApiString(status),
      score: score,
      classification: classification == null
          ? null
          : PronunciationClassification.fromString(classification!),
      confidence: confidence,
      probabilities: probabilities?.toEntity(),
      model: model?.toEntity(),
      contentMatch: contentMatch?.toEntity(),
      audioQuality: audioQuality?.toEntity(),
      rawPronunciationScore: rawPronunciationScore,
      rawPronunciationClassification: rawPronunciationClassification == null
          ? null
          : PronunciationClassification.fromString(
              rawPronunciationClassification!,
            ),
      rawPronunciationConfidence: rawPronunciationConfidence,
      rawPronunciationProbabilities: rawPronunciationProbabilities?.toEntity(),
      finalScore: finalScore,
      finalClassification: finalClassification == null
          ? null
          : PronunciationClassification.fromString(finalClassification!),
      scoreValid: scoreValid,
      scoreStatus: scoreStatus == null
          ? null
          : PronunciationScoreStatus.fromApiString(scoreStatus),
      detailedFeedback: detailedFeedbackFromDtoFields(
        available: detailedFeedbackAvailable,
        version: detailedFeedbackVersion,
        statusThresholdVersion: detailedStatusThresholdVersion,
        error: detailedFeedbackError,
        alignment: alignment,
        phonemeAssessment: phonemeAssessment,
        words: words,
      ),
      failureCode: failureCode,
      failureMessage: failureMessage,
      failureRetryable: failureRetryable,
      createdAt: DateTime.parse(createdAt),
      completedAt: completedAt == null ? null : DateTime.parse(completedAt!),
    );
  }
}
