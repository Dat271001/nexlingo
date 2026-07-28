import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_practice_context_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';

part 'attempt_list_item_dto.freezed.dart';
part 'attempt_list_item_dto.g.dart';

@freezed
abstract class AttemptListItemDto with _$AttemptListItemDto {
  const factory AttemptListItemDto({
    required String attemptId,
    required String targetText,
    required String status,
    required String createdAt,
    @Default('SENTENCE') String practiceMode,
    DialogueContextDto? dialogue,
    DialogueTurnContextDto? dialogueTurn,
    String? exerciseId,
    int? score,
    String? classification,
    double? confidence,
    String? modelVersion,
    String? contentMatchStatus,
    String? audioQualityStatus,
    String? scoreStatus,
    bool? scoreValid,
    int? finalScore,
    bool? detailedFeedbackAvailable,
    String? detailedFeedbackVersion,
    String? failureCode,
    String? completedAt,
  }) = _AttemptListItemDto;

  const AttemptListItemDto._();

  factory AttemptListItemDto.fromJson(Map<String, dynamic> json) =>
      _$AttemptListItemDtoFromJson(json);

  PronunciationAttemptSummary toEntity() {
    return PronunciationAttemptSummary(
      attemptId: attemptId,
      exerciseId: exerciseId,
      targetText: targetText,
      practiceMode: practiceMode,
      dialogue: dialogue?.toEntity(),
      dialogueTurn: dialogueTurn?.toEntity(),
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
