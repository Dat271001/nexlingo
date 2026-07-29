import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_model_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/probabilities_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_audio_quality_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_content_match_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_detailed_feedback_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_practice_context_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';

part 'assessment_response_dto.freezed.dart';
part 'assessment_response_dto.g.dart';

@freezed
abstract class AssessmentResponseDto with _$AssessmentResponseDto {
  const factory AssessmentResponseDto({
    required String attemptId,
    required String targetText,
    required AssessmentModelDto model,
    required String createdAt,
    int? score,
    String? classification,
    double? confidence,
    ProbabilitiesResponseDto? probabilities,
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
    PracticeContextDto? practiceContext,
    @Default(<WordFeedbackResponseDto>[]) List<WordFeedbackResponseDto> words,
  }) = _AssessmentResponseDto;

  const AssessmentResponseDto._();

  factory AssessmentResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AssessmentResponseDtoFromJson(json);

  AssessmentResult toEntity() {
    return AssessmentResult(
      attemptId: attemptId,
      targetText: targetText,
      score: score,
      classification: classification == null
          ? null
          : PronunciationClassification.fromString(classification!),
      confidence: confidence,
      probabilities: probabilities?.toEntity(),
      model: model.toEntity(),
      createdAt: DateTime.parse(createdAt),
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
      practiceContext: practiceContext?.toEntity(),
      detailedFeedback: detailedFeedbackFromDtoFields(
        available: detailedFeedbackAvailable,
        version: detailedFeedbackVersion,
        statusThresholdVersion: detailedStatusThresholdVersion,
        error: detailedFeedbackError,
        alignment: alignment,
        phonemeAssessment: phonemeAssessment,
        words: words,
      ),
    );
  }
}
