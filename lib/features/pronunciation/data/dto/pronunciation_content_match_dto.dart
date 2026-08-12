import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';

part 'pronunciation_content_match_dto.freezed.dart';
part 'pronunciation_content_match_dto.g.dart';

@freezed
abstract class ContentMatchResponseDto with _$ContentMatchResponseDto {
  const factory ContentMatchResponseDto({
    required String version,
    required String status,
    required String recognizedText,
    required String normalizedTargetText,
    required String normalizedRecognizedText,
    required double asrConfidence,
    required double alignmentConfidence,
    required double wordErrorRate,
    required double characterErrorRate,
    required double targetWordCoverage,
    required double matchedWordRatio,
    required double missingWordRatio,
    required double substitutionRatio,
    required double extraWordRatio,
    required double speechCoverage,
    @Default(<WordOperationResponseDto>[])
    List<WordOperationResponseDto> wordOperations,
    @Default(<MissingWordResponseDto>[])
    List<MissingWordResponseDto> missingWords,
    @Default(<SubstitutedWordResponseDto>[])
    List<SubstitutedWordResponseDto> substitutedWords,
    @Default(<ExtraWordResponseDto>[]) List<ExtraWordResponseDto> extraWords,
  }) = _ContentMatchResponseDto;

  const ContentMatchResponseDto._();

  factory ContentMatchResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ContentMatchResponseDtoFromJson(json);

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

@freezed
abstract class WordOperationResponseDto with _$WordOperationResponseDto {
  const factory WordOperationResponseDto({
    required String kind,
    int? targetIndex,
    String? targetWord,
    int? recognizedIndex,
    String? recognizedWord,
  }) = _WordOperationResponseDto;

  const WordOperationResponseDto._();

  factory WordOperationResponseDto.fromJson(Map<String, dynamic> json) =>
      _$WordOperationResponseDtoFromJson(json);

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

@freezed
abstract class MissingWordResponseDto with _$MissingWordResponseDto {
  const factory MissingWordResponseDto({
    required int targetIndex,
    required String word,
  }) = _MissingWordResponseDto;

  const MissingWordResponseDto._();

  factory MissingWordResponseDto.fromJson(Map<String, dynamic> json) =>
      _$MissingWordResponseDtoFromJson(json);

  PronunciationMissingWord toEntity() {
    return PronunciationMissingWord(targetIndex: targetIndex, word: word);
  }
}

@freezed
abstract class SubstitutedWordResponseDto with _$SubstitutedWordResponseDto {
  const factory SubstitutedWordResponseDto({
    required int targetIndex,
    required String targetWord,
    required int recognizedIndex,
    required String recognizedWord,
  }) = _SubstitutedWordResponseDto;

  const SubstitutedWordResponseDto._();

  factory SubstitutedWordResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SubstitutedWordResponseDtoFromJson(json);

  PronunciationSubstitutedWord toEntity() {
    return PronunciationSubstitutedWord(
      targetIndex: targetIndex,
      targetWord: targetWord,
      recognizedIndex: recognizedIndex,
      recognizedWord: recognizedWord,
    );
  }
}

@freezed
abstract class ExtraWordResponseDto with _$ExtraWordResponseDto {
  const factory ExtraWordResponseDto({
    required int recognizedIndex,
    required String word,
  }) = _ExtraWordResponseDto;

  const ExtraWordResponseDto._();

  factory ExtraWordResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ExtraWordResponseDtoFromJson(json);

  PronunciationExtraWord toEntity() {
    return PronunciationExtraWord(recognizedIndex: recognizedIndex, word: word);
  }
}
