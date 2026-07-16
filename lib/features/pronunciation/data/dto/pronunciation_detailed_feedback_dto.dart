import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';

part 'pronunciation_detailed_feedback_dto.g.dart';

@JsonSerializable()
final class DetailedFeedbackErrorResponseDto {
  const DetailedFeedbackErrorResponseDto({
    required this.code,
    required this.message,
  });

  factory DetailedFeedbackErrorResponseDto.fromJson(
    Map<String, dynamic> json,
  ) => _$DetailedFeedbackErrorResponseDtoFromJson(json);

  final String code;
  final String message;

  Map<String, dynamic> toJson() =>
      _$DetailedFeedbackErrorResponseDtoToJson(this);

  PronunciationDetailedFeedbackError toEntity() {
    return PronunciationDetailedFeedbackError(code: code, message: message);
  }
}

@JsonSerializable()
final class AlignmentResponseDto {
  const AlignmentResponseDto({
    required this.status,
    this.confidence,
    this.modelName,
    this.modelVersion,
  });

  factory AlignmentResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AlignmentResponseDtoFromJson(json);

  final String status;
  final double? confidence;
  final String? modelName;
  final String? modelVersion;

  Map<String, dynamic> toJson() => _$AlignmentResponseDtoToJson(this);

  PronunciationAlignmentInfo toEntity() {
    return PronunciationAlignmentInfo(
      status: status,
      confidence: confidence,
      modelName: modelName,
      modelVersion: modelVersion,
    );
  }
}

@JsonSerializable()
final class WordFeedbackResponseDto {
  const WordFeedbackResponseDto({
    this.index,
    this.text,
    this.startMs,
    this.endMs,
    this.score,
    this.status,
    this.alignmentConfidence,
    this.phonemes = const <PhonemeResponseDto>[],
    this.displaySegments = const <DisplaySegmentResponseDto>[],
  });

  factory WordFeedbackResponseDto.fromJson(Map<String, dynamic> json) =>
      _$WordFeedbackResponseDtoFromJson(json);

  final int? index;
  final String? text;
  final int? startMs;
  final int? endMs;
  final int? score;
  final String? status;
  final double? alignmentConfidence;
  @JsonKey(defaultValue: <PhonemeResponseDto>[])
  final List<PhonemeResponseDto> phonemes;
  @JsonKey(defaultValue: <DisplaySegmentResponseDto>[])
  final List<DisplaySegmentResponseDto> displaySegments;

  Map<String, dynamic> toJson() => _$WordFeedbackResponseDtoToJson(this);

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

@JsonSerializable()
final class PhonemeResponseDto {
  const PhonemeResponseDto({
    this.index,
    this.symbol,
    this.startMs,
    this.endMs,
    this.score,
    this.status,
    this.confidence,
  });

  factory PhonemeResponseDto.fromJson(Map<String, dynamic> json) =>
      _$PhonemeResponseDtoFromJson(json);

  final int? index;
  final String? symbol;
  final int? startMs;
  final int? endMs;
  final int? score;
  final String? status;
  final double? confidence;

  Map<String, dynamic> toJson() => _$PhonemeResponseDtoToJson(this);

  PronunciationPhonemeFeedback toEntity() {
    return PronunciationPhonemeFeedback(
      index: index,
      symbol: symbol ?? '',
      startMs: startMs,
      endMs: endMs,
      score: score,
      status: DetailedPronunciationStatus.fromApiString(status),
      confidence: confidence,
    );
  }
}

@JsonSerializable()
final class DisplaySegmentResponseDto {
  const DisplaySegmentResponseDto({
    this.text,
    this.startChar,
    this.endChar,
    this.score,
    this.status,
    this.phonemeIndexes = const <int>[],
  });

  factory DisplaySegmentResponseDto.fromJson(Map<String, dynamic> json) =>
      _$DisplaySegmentResponseDtoFromJson(json);

  final String? text;
  final int? startChar;
  final int? endChar;
  final int? score;
  final String? status;
  @JsonKey(defaultValue: <int>[])
  final List<int> phonemeIndexes;

  Map<String, dynamic> toJson() => _$DisplaySegmentResponseDtoToJson(this);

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
  required List<WordFeedbackResponseDto>? words,
}) {
  final hasDetailedPayload =
      available != null ||
      version != null ||
      statusThresholdVersion != null ||
      error != null ||
      alignment != null ||
      words != null;
  if (!hasDetailedPayload) {
    return null;
  }

  return PronunciationDetailedFeedback(
    available: available,
    version: version,
    statusThresholdVersion: statusThresholdVersion,
    error: error?.toEntity(),
    alignment: alignment?.toEntity(),
    words:
        words?.map((word) => word.toEntity()).toList() ??
        const <PronunciationWordFeedback>[],
  );
}
