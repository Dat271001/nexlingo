import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';

part 'pronunciation_content_match_dto.g.dart';

@JsonSerializable()
final class ContentMatchResponseDto {
  const ContentMatchResponseDto({
    required this.version,
    required this.status,
    required this.recognizedText,
    required this.normalizedTargetText,
    required this.normalizedRecognizedText,
    required this.asrConfidence,
    required this.alignmentConfidence,
    required this.wordErrorRate,
    required this.characterErrorRate,
    required this.targetWordCoverage,
    required this.matchedWordRatio,
    required this.missingWordRatio,
    required this.substitutionRatio,
    required this.extraWordRatio,
    required this.speechCoverage,
    required this.wordOperations,
    required this.missingWords,
    required this.substitutedWords,
    required this.extraWords,
  });

  factory ContentMatchResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ContentMatchResponseDtoFromJson(json);

  final String version;
  final String status;
  final String recognizedText;
  final String normalizedTargetText;
  final String normalizedRecognizedText;
  final double asrConfidence;
  final double alignmentConfidence;
  final double wordErrorRate;
  final double characterErrorRate;
  final double targetWordCoverage;
  final double matchedWordRatio;
  final double missingWordRatio;
  final double substitutionRatio;
  final double extraWordRatio;
  final double speechCoverage;
  @JsonKey(defaultValue: <WordOperationResponseDto>[])
  final List<WordOperationResponseDto> wordOperations;
  @JsonKey(defaultValue: <MissingWordResponseDto>[])
  final List<MissingWordResponseDto> missingWords;
  @JsonKey(defaultValue: <SubstitutedWordResponseDto>[])
  final List<SubstitutedWordResponseDto> substitutedWords;
  @JsonKey(defaultValue: <ExtraWordResponseDto>[])
  final List<ExtraWordResponseDto> extraWords;

  Map<String, dynamic> toJson() => _$ContentMatchResponseDtoToJson(this);

  PronunciationContentMatch toEntity() {
    return PronunciationContentMatch(
      version: version,
      status: ContentMatchStatus.fromApiString(status),
      recognizedText: recognizedText,
      normalizedTargetText: normalizedTargetText,
      normalizedRecognizedText: normalizedRecognizedText,
      asrConfidence: asrConfidence,
      alignmentConfidence: alignmentConfidence,
      wordErrorRate: wordErrorRate,
      characterErrorRate: characterErrorRate,
      targetWordCoverage: targetWordCoverage,
      matchedWordRatio: matchedWordRatio,
      missingWordRatio: missingWordRatio,
      substitutionRatio: substitutionRatio,
      extraWordRatio: extraWordRatio,
      speechCoverage: speechCoverage,
      wordOperations: wordOperations
          .map((operation) => operation.toEntity())
          .toList(),
      missingWords: missingWords.map((word) => word.toEntity()).toList(),
      substitutedWords: substitutedWords
          .map((word) => word.toEntity())
          .toList(),
      extraWords: extraWords.map((word) => word.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
final class WordOperationResponseDto {
  const WordOperationResponseDto({
    required this.kind,
    this.targetIndex,
    this.targetWord,
    this.recognizedIndex,
    this.recognizedWord,
  });

  factory WordOperationResponseDto.fromJson(Map<String, dynamic> json) =>
      _$WordOperationResponseDtoFromJson(json);

  final String kind;
  final int? targetIndex;
  final String? targetWord;
  final int? recognizedIndex;
  final String? recognizedWord;

  Map<String, dynamic> toJson() => _$WordOperationResponseDtoToJson(this);

  PronunciationWordOperation toEntity() {
    return PronunciationWordOperation(
      kind: kind,
      targetIndex: targetIndex,
      targetWord: targetWord,
      recognizedIndex: recognizedIndex,
      recognizedWord: recognizedWord,
    );
  }
}

@JsonSerializable()
final class MissingWordResponseDto {
  const MissingWordResponseDto({required this.targetIndex, required this.word});

  factory MissingWordResponseDto.fromJson(Map<String, dynamic> json) =>
      _$MissingWordResponseDtoFromJson(json);

  final int targetIndex;
  final String word;

  Map<String, dynamic> toJson() => _$MissingWordResponseDtoToJson(this);

  PronunciationMissingWord toEntity() {
    return PronunciationMissingWord(targetIndex: targetIndex, word: word);
  }
}

@JsonSerializable()
final class SubstitutedWordResponseDto {
  const SubstitutedWordResponseDto({
    required this.targetIndex,
    required this.targetWord,
    required this.recognizedIndex,
    required this.recognizedWord,
  });

  factory SubstitutedWordResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SubstitutedWordResponseDtoFromJson(json);

  final int targetIndex;
  final String targetWord;
  final int recognizedIndex;
  final String recognizedWord;

  Map<String, dynamic> toJson() => _$SubstitutedWordResponseDtoToJson(this);

  PronunciationSubstitutedWord toEntity() {
    return PronunciationSubstitutedWord(
      targetIndex: targetIndex,
      targetWord: targetWord,
      recognizedIndex: recognizedIndex,
      recognizedWord: recognizedWord,
    );
  }
}

@JsonSerializable()
final class ExtraWordResponseDto {
  const ExtraWordResponseDto({
    required this.recognizedIndex,
    required this.word,
  });

  factory ExtraWordResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ExtraWordResponseDtoFromJson(json);

  final int recognizedIndex;
  final String word;

  Map<String, dynamic> toJson() => _$ExtraWordResponseDtoToJson(this);

  PronunciationExtraWord toEntity() {
    return PronunciationExtraWord(recognizedIndex: recognizedIndex, word: word);
  }
}
