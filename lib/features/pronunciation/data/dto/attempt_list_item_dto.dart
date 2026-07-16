import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';

part 'attempt_list_item_dto.g.dart';

@JsonSerializable()
final class AttemptListItemDto {
  const AttemptListItemDto({
    required this.attemptId,
    required this.targetText,
    required this.status,
    required this.createdAt,
    this.exerciseId,
    this.score,
    this.classification,
    this.confidence,
    this.modelVersion,
    this.contentMatchStatus,
    this.audioQualityStatus,
    this.scoreStatus,
    this.scoreValid,
    this.finalScore,
    this.detailedFeedbackAvailable,
    this.detailedFeedbackVersion,
    this.failureCode,
    this.completedAt,
  });

  factory AttemptListItemDto.fromJson(Map<String, dynamic> json) =>
      _$AttemptListItemDtoFromJson(json);

  final String attemptId;
  final String? exerciseId;
  final String targetText;
  final String status;
  final int? score;
  final String? classification;
  final double? confidence;
  final String? modelVersion;
  final String? contentMatchStatus;
  final String? audioQualityStatus;
  final String? scoreStatus;
  final bool? scoreValid;
  final int? finalScore;
  final bool? detailedFeedbackAvailable;
  final String? detailedFeedbackVersion;
  final String? failureCode;
  final String createdAt;
  final String? completedAt;

  Map<String, dynamic> toJson() => _$AttemptListItemDtoToJson(this);

  PronunciationAttemptSummary toEntity() {
    return PronunciationAttemptSummary(
      attemptId: attemptId,
      exerciseId: exerciseId,
      targetText: targetText,
      status: PronunciationAttemptStatus.fromApiString(status),
      score: score,
      classification: classification == null
          ? null
          : PronunciationClassification.fromString(classification!),
      confidence: confidence,
      modelVersion: modelVersion,
      contentMatchStatus: contentMatchStatus == null
          ? null
          : ContentMatchStatus.fromApiString(contentMatchStatus),
      audioQualityStatus: audioQualityStatus == null
          ? null
          : AudioQualityStatus.fromApiString(audioQualityStatus),
      scoreStatus: scoreStatus == null
          ? null
          : PronunciationScoreStatus.fromApiString(scoreStatus),
      scoreValid: scoreValid,
      finalScore: finalScore,
      detailedFeedbackAvailable: detailedFeedbackAvailable,
      detailedFeedbackVersion: detailedFeedbackVersion,
      failureCode: failureCode,
      createdAt: DateTime.parse(createdAt),
      completedAt: completedAt == null ? null : DateTime.parse(completedAt!),
    );
  }
}
