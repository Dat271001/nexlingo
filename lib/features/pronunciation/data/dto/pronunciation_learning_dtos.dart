import 'package:json_annotation/json_annotation.dart';

part 'pronunciation_learning_dtos.g.dart';

@JsonSerializable()
final class IpaPhonemeResponseDto {
  const IpaPhonemeResponseDto({
    this.id,
    this.symbol,
    this.phonemeType,
    this.nameVi,
    this.audioMaleUrl,
    this.audioFemaleUrl,
    this.isCommonVnError,
    this.cefrIntroLevel,
  });

  final int? id;
  final String? symbol;
  final String? phonemeType;
  final String? nameVi;
  final String? audioMaleUrl;
  final String? audioFemaleUrl;
  final bool? isCommonVnError;
  final String? cefrIntroLevel;

  factory IpaPhonemeResponseDto.fromJson(Map<String, dynamic> json) =>
      _$IpaPhonemeResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaPhonemeResponseDtoToJson(this);
}

@JsonSerializable()
final class IpaPhonemeDetailResponseDto {
  const IpaPhonemeDetailResponseDto({
    this.id,
    this.symbol,
    this.phonemeType,
    this.nameVi,
    this.audioMaleUrl,
    this.audioFemaleUrl,
    this.audioMaleTtsUrl,
    this.audioFemaleTtsUrl,
    this.videoMouthUrl,
    this.isCommonVnError,
    this.pronunciationTipVi,
    this.cefrIntroLevel,
    this.exampleWords,
  });

  final int? id;
  final String? symbol;
  final String? phonemeType;
  final String? nameVi;
  final String? audioMaleUrl;
  final String? audioFemaleUrl;
  final String? audioMaleTtsUrl;
  final String? audioFemaleTtsUrl;
  final String? videoMouthUrl;
  final bool? isCommonVnError;
  final String? pronunciationTipVi;
  final String? cefrIntroLevel;
  final List<IpaExampleWordResponseDto>? exampleWords;

  factory IpaPhonemeDetailResponseDto.fromJson(Map<String, dynamic> json) =>
      _$IpaPhonemeDetailResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaPhonemeDetailResponseDtoToJson(this);
}

@JsonSerializable()
final class IpaExampleWordResponseDto {
  const IpaExampleWordResponseDto({
    this.id,
    this.word,
    this.ipaTranscription,
    this.audioUrl,
    this.ttsUrl,
  });

  final int? id;
  final String? word;
  final String? ipaTranscription;
  final String? audioUrl;
  final String? ttsUrl;

  factory IpaExampleWordResponseDto.fromJson(Map<String, dynamic> json) =>
      _$IpaExampleWordResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaExampleWordResponseDtoToJson(this);
}

@JsonSerializable()
final class IpaPracticeHistoryResponseDto {
  const IpaPracticeHistoryResponseDto({
    this.id,
    this.exampleWordId,
    this.phonemeId,
    this.word,
    this.ipaTranscription,
    this.meaningVi,
    this.overallScore,
    this.scoreLevel,
    this.fluencyScore,
    this.completenessScore,
    this.stressCorrect,
    this.scoreColor,
    this.practicedAt,
  });

  final int? id;
  final int? exampleWordId;
  final int? phonemeId;
  final String? word;
  final String? ipaTranscription;
  final String? meaningVi;
  final num? overallScore;
  final String? scoreLevel;
  final num? fluencyScore;
  final num? completenessScore;
  final bool? stressCorrect;
  final String? scoreColor;
  final String? practicedAt;

  factory IpaPracticeHistoryResponseDto.fromJson(Map<String, dynamic> json) =>
      _$IpaPracticeHistoryResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaPracticeHistoryResponseDtoToJson(this);
}

@JsonSerializable()
final class IpaPracticeHistoryPageDto {
  const IpaPracticeHistoryPageDto({
    this.currentPage,
    this.pageSize,
    this.totalPages,
    this.totalElements,
    this.content,
  });

  final int? currentPage;
  final int? pageSize;
  final int? totalPages;
  final int? totalElements;
  final List<IpaPracticeHistoryResponseDto>? content;

  factory IpaPracticeHistoryPageDto.fromJson(Map<String, dynamic> json) =>
      _$IpaPracticeHistoryPageDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaPracticeHistoryPageDtoToJson(this);
}

@JsonSerializable()
final class IpaPracticeHistoryDetailResponseDto {
  const IpaPracticeHistoryDetailResponseDto({
    this.practiceId,
    this.exampleWordId,
    this.phonemeId,
    this.phonemeSymbol,
    this.word,
    this.ipaTranscription,
    this.meaningVi,
    this.wordAudioUrl,
    this.ttsUrl,
    this.overallScore,
    this.scoreLevel,
    this.scoreColor,
    this.fluencyScore,
    this.completenessScore,
    this.stressCorrect,
    this.practicedAt,
    this.phonemes,
    this.syllables,
  });

  final int? practiceId;
  final int? exampleWordId;
  final int? phonemeId;
  final String? phonemeSymbol;
  final String? word;
  final String? ipaTranscription;
  final String? meaningVi;
  final String? wordAudioUrl;
  final String? ttsUrl;
  final num? overallScore;
  final String? scoreLevel;
  final String? scoreColor;
  final num? fluencyScore;
  final num? completenessScore;
  final bool? stressCorrect;
  final String? practicedAt;
  final List<PhonemeScoreDto>? phonemes;
  final List<SyllableScoreDto>? syllables;

  factory IpaPracticeHistoryDetailResponseDto.fromJson(
    Map<String, dynamic> json,
  ) => _$IpaPracticeHistoryDetailResponseDtoFromJson(json);

  Map<String, dynamic> toJson() =>
      _$IpaPracticeHistoryDetailResponseDtoToJson(this);
}

@JsonSerializable()
final class IpaPhonemeBookmarkResponseDto {
  const IpaPhonemeBookmarkResponseDto({
    this.phonemeId,
    this.symbol,
    this.phonemeType,
    this.nameVi,
    this.audioMaleUrl,
    this.audioFemaleUrl,
    this.isCommonVnError,
    this.cefrIntroLevel,
    this.pronunciationTipVi,
    this.bookmarkedAt,
  });

  final int? phonemeId;
  final String? symbol;
  final String? phonemeType;
  final String? nameVi;
  final String? audioMaleUrl;
  final String? audioFemaleUrl;
  final bool? isCommonVnError;
  final String? cefrIntroLevel;
  final String? pronunciationTipVi;
  final String? bookmarkedAt;

  factory IpaPhonemeBookmarkResponseDto.fromJson(Map<String, dynamic> json) =>
      _$IpaPhonemeBookmarkResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaPhonemeBookmarkResponseDtoToJson(this);
}

@JsonSerializable()
final class IpaMasterySummaryResponseDto {
  const IpaMasterySummaryResponseDto({
    this.totalPhonemes,
    this.masteredCount,
    this.learningCount,
    this.needsPracticeCount,
    this.unlearnedCount,
    this.overallMasteryPercent,
    this.phonemes,
  });

  final int? totalPhonemes;
  final int? masteredCount;
  final int? learningCount;
  final int? needsPracticeCount;
  final int? unlearnedCount;
  final double? overallMasteryPercent;
  final List<IpaPhonemeMasteryDto>? phonemes;

  factory IpaMasterySummaryResponseDto.fromJson(Map<String, dynamic> json) =>
      _$IpaMasterySummaryResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaMasterySummaryResponseDtoToJson(this);
}

@JsonSerializable()
final class IpaPhonemeMasteryDto {
  const IpaPhonemeMasteryDto({
    this.id,
    this.symbol,
    this.phonemeType,
    this.nameVi,
    this.masteryStatus,
    this.averageScore,
    this.maxScore,
    this.practiceCount,
    this.isCommonVnError,
  });

  final int? id;
  final String? symbol;
  final String? phonemeType;
  final String? nameVi;
  final String? masteryStatus;
  final double? averageScore;
  final int? maxScore;
  final int? practiceCount;
  final bool? isCommonVnError;

  factory IpaPhonemeMasteryDto.fromJson(Map<String, dynamic> json) =>
      _$IpaPhonemeMasteryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaPhonemeMasteryDtoToJson(this);
}

@JsonSerializable()
final class IpaMinimalPairResponseDto {
  const IpaMinimalPairResponseDto({
    this.id,
    this.title,
    this.description,
    this.phoneme1Id,
    this.phoneme1Symbol,
    this.word1,
    this.ipa1,
    this.audio1Url,
    this.phoneme2Id,
    this.phoneme2Symbol,
    this.word2,
    this.ipa2,
    this.audio2Url,
  });

  final int? id;
  final String? title;
  final String? description;
  final int? phoneme1Id;
  final String? phoneme1Symbol;
  final String? word1;
  final String? ipa1;
  final String? audio1Url;
  final int? phoneme2Id;
  final String? phoneme2Symbol;
  final String? word2;
  final String? ipa2;
  final String? audio2Url;

  factory IpaMinimalPairResponseDto.fromJson(Map<String, dynamic> json) =>
      _$IpaMinimalPairResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaMinimalPairResponseDtoToJson(this);
}

@JsonSerializable()
final class PronunciationResultResponseDto {
  const PronunciationResultResponseDto({
    this.practiceId,
    this.exampleWordId,
    this.phonemeId,
    this.overallScore,
    this.fluencyScore,
    this.completenessScore,
    this.stressCorrect,
    this.phonemes,
    this.syllables,
    this.scoreLevel,
  });

  final int? practiceId;
  final int? exampleWordId;
  final int? phonemeId;
  final num? overallScore;
  final num? fluencyScore;
  final num? completenessScore;
  final bool? stressCorrect;
  final List<PhonemeScoreDto>? phonemes;
  final List<SyllableScoreDto>? syllables;
  final String? scoreLevel;

  factory PronunciationResultResponseDto.fromJson(Map<String, dynamic> json) =>
      _$PronunciationResultResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PronunciationResultResponseDtoToJson(this);
}

@JsonSerializable()
final class PhonemeScoreDto {
  const PhonemeScoreDto({
    this.phoneme,
    this.accuracyScore,
    this.color,
    this.expectedPhoneme,
    this.recognizedPhoneme,
    this.errorType,
    this.correctionHint,
    this.scoreLevel,
  });

  final String? phoneme;
  final String? expectedPhoneme,
      recognizedPhoneme,
      errorType,
      correctionHint,
      scoreLevel;
  final num? accuracyScore;
  final String? color;

  factory PhonemeScoreDto.fromJson(Map<String, dynamic> json) =>
      _$PhonemeScoreDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PhonemeScoreDtoToJson(this);
}

@JsonSerializable()
final class SyllableScoreDto {
  const SyllableScoreDto({
    this.syllable,
    this.accuracyScore,
    this.scoreLevel,
    this.color,
  });
  final String? syllable, scoreLevel, color;
  final num? accuracyScore;
  factory SyllableScoreDto.fromJson(Map<String, dynamic> json) =>
      _$SyllableScoreDtoFromJson(json);
  Map<String, dynamic> toJson() => _$SyllableScoreDtoToJson(this);
}

@JsonSerializable()
final class PronunciationRuleResponseDto {
  const PronunciationRuleResponseDto({
    this.id,
    this.category,
    this.titleVi,
    this.summaryVi,
    this.orderIndex,
  });

  final int? id;
  final String? category;
  final String? titleVi;
  final String? summaryVi;
  final int? orderIndex;

  factory PronunciationRuleResponseDto.fromJson(Map<String, dynamic> json) =>
      _$PronunciationRuleResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PronunciationRuleResponseDtoToJson(this);
}

@JsonSerializable()
final class PronunciationRuleDetailResponseDto {
  const PronunciationRuleDetailResponseDto({
    this.id,
    this.category,
    this.titleVi,
    this.summaryVi,
    this.contentMarkdown,
    this.examples,
    this.orderIndex,
  });

  final int? id;
  final String? category;
  final String? titleVi;
  final String? summaryVi;
  final String? contentMarkdown;
  final List<PronunciationRuleExampleDto>? examples;
  final int? orderIndex;

  factory PronunciationRuleDetailResponseDto.fromJson(
    Map<String, dynamic> json,
  ) => _$PronunciationRuleDetailResponseDtoFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PronunciationRuleDetailResponseDtoToJson(this);
}

@JsonSerializable()
final class PronunciationRuleExampleDto {
  const PronunciationRuleExampleDto({
    this.word,
    this.ipa,
    this.meaning,
    this.audioUrl,
  });

  final String? word;
  final String? ipa;
  final String? meaning;
  final String? audioUrl;

  factory PronunciationRuleExampleDto.fromJson(Map<String, dynamic> json) =>
      _$PronunciationRuleExampleDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PronunciationRuleExampleDtoToJson(this);
}

@JsonSerializable()
final class IpaPhonemeListEnvelopeDto {
  const IpaPhonemeListEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  final List<IpaPhonemeResponseDto>? data;
  final String? timestamp;

  factory IpaPhonemeListEnvelopeDto.fromJson(Map<String, dynamic> json) =>
      _$IpaPhonemeListEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaPhonemeListEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class IpaPhonemeDetailEnvelopeDto {
  const IpaPhonemeDetailEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  final IpaPhonemeDetailResponseDto? data;
  final String? timestamp;

  factory IpaPhonemeDetailEnvelopeDto.fromJson(Map<String, dynamic> json) =>
      _$IpaPhonemeDetailEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaPhonemeDetailEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class BooleanMapEnvelopeDto {
  const BooleanMapEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  // Bookmark responses also include numeric phoneme identity metadata.
  final Map<String, dynamic>? data;
  final String? timestamp;

  factory BooleanMapEnvelopeDto.fromJson(Map<String, dynamic> json) =>
      _$BooleanMapEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BooleanMapEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class IpaPracticeHistoryEnvelopeDto {
  const IpaPracticeHistoryEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  final IpaPracticeHistoryPageDto? data;
  final String? timestamp;

  factory IpaPracticeHistoryEnvelopeDto.fromJson(Map<String, dynamic> json) =>
      _$IpaPracticeHistoryEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaPracticeHistoryEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class IpaPracticeHistoryDetailEnvelopeDto {
  const IpaPracticeHistoryDetailEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  final IpaPracticeHistoryDetailResponseDto? data;
  final String? timestamp;

  factory IpaPracticeHistoryDetailEnvelopeDto.fromJson(
    Map<String, dynamic> json,
  ) => _$IpaPracticeHistoryDetailEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() =>
      _$IpaPracticeHistoryDetailEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class IpaBookmarksEnvelopeDto {
  const IpaBookmarksEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  final List<IpaPhonemeBookmarkResponseDto>? data;
  final String? timestamp;

  factory IpaBookmarksEnvelopeDto.fromJson(Map<String, dynamic> json) =>
      _$IpaBookmarksEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaBookmarksEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class IpaMasteryEnvelopeDto {
  const IpaMasteryEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  final IpaMasterySummaryResponseDto? data;
  final String? timestamp;

  factory IpaMasteryEnvelopeDto.fromJson(Map<String, dynamic> json) =>
      _$IpaMasteryEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaMasteryEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class IpaMinimalPairsEnvelopeDto {
  const IpaMinimalPairsEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  final List<IpaMinimalPairResponseDto>? data;
  final String? timestamp;

  factory IpaMinimalPairsEnvelopeDto.fromJson(Map<String, dynamic> json) =>
      _$IpaMinimalPairsEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaMinimalPairsEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class IpaPracticeResultEnvelopeDto {
  const IpaPracticeResultEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  final PronunciationResultResponseDto? data;
  final String? timestamp;

  factory IpaPracticeResultEnvelopeDto.fromJson(Map<String, dynamic> json) =>
      _$IpaPracticeResultEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$IpaPracticeResultEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class PronunciationRulesEnvelopeDto {
  const PronunciationRulesEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  final List<PronunciationRuleResponseDto>? data;
  final String? timestamp;

  factory PronunciationRulesEnvelopeDto.fromJson(Map<String, dynamic> json) =>
      _$PronunciationRulesEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PronunciationRulesEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class PronunciationRuleDetailEnvelopeDto {
  const PronunciationRuleDetailEnvelopeDto({
    this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  final bool? success;
  final String? message;
  final PronunciationRuleDetailResponseDto? data;
  final String? timestamp;

  factory PronunciationRuleDetailEnvelopeDto.fromJson(
    Map<String, dynamic> json,
  ) => _$PronunciationRuleDetailEnvelopeDtoFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PronunciationRuleDetailEnvelopeDtoToJson(this);
}
