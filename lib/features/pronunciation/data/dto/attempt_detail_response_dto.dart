import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_model_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/probabilities_response_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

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
      failureCode: failureCode,
      failureMessage: failureMessage,
      failureRetryable: failureRetryable,
      createdAt: DateTime.parse(createdAt),
      completedAt: completedAt == null ? null : DateTime.parse(completedAt!),
    );
  }
}
