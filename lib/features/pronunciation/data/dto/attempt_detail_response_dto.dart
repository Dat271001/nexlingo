import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_model_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/probabilities_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_audio_quality_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_content_match_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_detailed_feedback_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_practice_context_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';

part 'attempt_detail_response_dto.freezed.dart';
part 'attempt_detail_response_dto.g.dart';

@freezed
abstract class AttemptDetailResponseDto with _$AttemptDetailResponseDto {
  const factory AttemptDetailResponseDto({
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
    ProbabilitiesResponseDto? probabilities,
    AssessmentModelDto? model,
    ContentMatchResponseDto? contentMatch,
    AudioQualityResponseDto? audioQuality,
    int? rawPronunciationScore,
    String? rawPronunciationClassification,
    double? rawPronunciationConfidence,
    ProbabilitiesResponseDto? rawPronunciationProbabilities,
    int? finalScore,
    String? finalClassification,
    bool? scoreValid,
    String? scoreStatus,
    bool? detailedFeedbackAvailable,
    String? detailedFeedbackVersion,
    String? detailedStatusThresholdVersion,
    DetailedFeedbackErrorResponseDto? detailedFeedbackError,
    AlignmentResponseDto? alignment,
    PhonemeAssessmentResponseDto? phonemeAssessment,
    @Default(<WordFeedbackResponseDto>[]) List<WordFeedbackResponseDto> words,
    String? failureCode,
    String? failureMessage,
    bool? failureRetryable,
    String? completedAt,
  }) = _AttemptDetailResponseDto;

  const AttemptDetailResponseDto._();

  factory AttemptDetailResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AttemptDetailResponseDtoFromJson(json);

  PronunciationAttemptDetail toEntity() {
    return PronunciationAttemptDetail(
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
