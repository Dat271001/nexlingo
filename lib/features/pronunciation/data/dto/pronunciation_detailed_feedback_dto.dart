import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';

part 'pronunciation_detailed_feedback_dto.freezed.dart';
part 'pronunciation_detailed_feedback_dto.g.dart';

@freezed
abstract class DetailedFeedbackErrorResponseDto
    with _$DetailedFeedbackErrorResponseDto {
  const factory DetailedFeedbackErrorResponseDto({
    required String code,
    required String message,
  }) = _DetailedFeedbackErrorResponseDto;

  const DetailedFeedbackErrorResponseDto._();

  factory DetailedFeedbackErrorResponseDto.fromJson(
    Map<String, dynamic> json,
  ) => _$DetailedFeedbackErrorResponseDtoFromJson(json);

  PronunciationDetailedFeedbackError toEntity() {
    return PronunciationDetailedFeedbackError(code: code, message: message);
  }
}

@freezed
abstract class AlignmentResponseDto with _$AlignmentResponseDto {
  const factory AlignmentResponseDto({
    required String status,
    double? confidence,
    String? modelName,
    String? modelVersion,
  }) = _AlignmentResponseDto;

  const AlignmentResponseDto._();

  factory AlignmentResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AlignmentResponseDtoFromJson(json);

  PronunciationAlignmentInfo toEntity() {
    return PronunciationAlignmentInfo(
      status: status,
      confidence: confidence,
      modelName: modelName,
      modelVersion: modelVersion,
    );
  }
}

@freezed
abstract class PhonemeAssessmentResponseDto
    with _$PhonemeAssessmentResponseDto {
  const factory PhonemeAssessmentResponseDto({
    bool? available,
    String? method,
    String? reason,
    String? phonemeModelVersion,
    String? alignmentVersion,
    String? lexiconVersion,
    String? calibrationVersion,
    String? phoneInventoryVersion,
  }) = _PhonemeAssessmentResponseDto;

  const PhonemeAssessmentResponseDto._();

  factory PhonemeAssessmentResponseDto.fromJson(Map<String, dynamic> json) =>
      _$PhonemeAssessmentResponseDtoFromJson(json);

  PronunciationPhonemeAssessment toEntity() {
    return PronunciationPhonemeAssessment(
      available: available,
      method: method,
      reason: reason,
      phonemeModelVersion: phonemeModelVersion,
      alignmentVersion: alignmentVersion,
      lexiconVersion: lexiconVersion,
      calibrationVersion: calibrationVersion,
      phoneInventoryVersion: phoneInventoryVersion,
    );
  }
}

@freezed
abstract class WordFeedbackResponseDto with _$WordFeedbackResponseDto {
  const factory WordFeedbackResponseDto({
    int? index,
    String? text,
    int? startMs,
    int? endMs,
    int? score,
    String? status,
    double? alignmentConfidence,
    @Default(<PhonemeResponseDto>[]) List<PhonemeResponseDto> phonemes,
    @Default(<DisplaySegmentResponseDto>[])
    List<DisplaySegmentResponseDto> displaySegments,
  }) = _WordFeedbackResponseDto;

  const WordFeedbackResponseDto._();

  factory WordFeedbackResponseDto.fromJson(Map<String, dynamic> json) =>
      _$WordFeedbackResponseDtoFromJson(json);

  PronunciationWordFeedback toEntity() {
    return PronunciationWordFeedback(
      index: index,
      text: text ?? '',
      startMs: startMs,
      endMs: endMs,
      score: score,
      status: DetailedPronunciationStatus.fromApiString(status),
      alignmentConfidence: alignmentConfidence,
      phonemes: phonemes.map((phoneme) => phoneme.toEntity()).toList(),
      displaySegments: displaySegments
          .map((segment) => segment.toEntity())
          .toList(),
    );
  }
}

@freezed
abstract class PhonemeResponseDto with _$PhonemeResponseDto {
  const factory PhonemeResponseDto({
    int? index,
    String? symbol,
    int? startMs,
    int? endMs,
    int? score,
    String? status,
    double? confidence,
    double? rawScore,
    double? alignmentConfidence,
    String? likelyPronouncedAs,
  }) = _PhonemeResponseDto;

  const PhonemeResponseDto._();

  factory PhonemeResponseDto.fromJson(Map<String, dynamic> json) =>
      _$PhonemeResponseDtoFromJson(json);

  PronunciationPhonemeFeedback toEntity() {
    return PronunciationPhonemeFeedback(
      index: index,
      symbol: symbol ?? '',
      startMs: startMs,
      endMs: endMs,
      score: score,
      status: DetailedPronunciationStatus.fromApiString(status),
      confidence: confidence,
      rawScore: rawScore,
      alignmentConfidence: alignmentConfidence,
      likelyPronouncedAs: likelyPronouncedAs,
    );
  }
}

@freezed
abstract class DisplaySegmentResponseDto with _$DisplaySegmentResponseDto {
  const factory DisplaySegmentResponseDto({
    String? text,
    int? startChar,
    int? endChar,
    int? score,
    String? status,
    @Default(<int>[]) List<int> phonemeIndexes,
  }) = _DisplaySegmentResponseDto;

  const DisplaySegmentResponseDto._();

  factory DisplaySegmentResponseDto.fromJson(Map<String, dynamic> json) =>
      _$DisplaySegmentResponseDtoFromJson(json);

  PronunciationDisplaySegment toEntity() {
    return PronunciationDisplaySegment(
      text: text ?? '',
      startChar: startChar,
      endChar: endChar,
      score: score,
      status: DetailedPronunciationStatus.fromApiString(status),
      phonemeIndexes: phonemeIndexes,
    );
  }
}

PronunciationDetailedFeedback? detailedFeedbackFromDtoFields({
  required bool? available,
  required String? version,
  required String? statusThresholdVersion,
  required DetailedFeedbackErrorResponseDto? error,
  required AlignmentResponseDto? alignment,
  required PhonemeAssessmentResponseDto? phonemeAssessment,
  required List<WordFeedbackResponseDto> words,
}) {
  final hasDetailedPayload =
      available != null ||
      version != null ||
      statusThresholdVersion != null ||
      error != null ||
      alignment != null ||
      phonemeAssessment != null ||
      words.isNotEmpty;
  if (!hasDetailedPayload) {
    return null;
  }

  return PronunciationDetailedFeedback(
    available: available,
    version: version,
    statusThresholdVersion: statusThresholdVersion,
    error: error?.toEntity(),
    alignment: alignment?.toEntity(),
    phonemeAssessment: phonemeAssessment?.toEntity(),
    words: words.map((word) => word.toEntity()).toList(),
  );
}
