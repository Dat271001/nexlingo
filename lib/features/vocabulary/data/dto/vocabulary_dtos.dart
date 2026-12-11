import 'package:json_annotation/json_annotation.dart';

import 'vocabulary_word_metadata.dart';

part 'vocabulary_dtos.g.dart';

// json_serializable otherwise truncates fractional numbers when reading ints.
class VocabularyInteger implements JsonConverter<int?, Object?> {
  const VocabularyInteger();

  @override
  int? fromJson(Object? json) {
    if (json == null || json is int) return json as int?;
    throw const FormatException('Expected an integer.');
  }

  @override
  Object? toJson(int? object) => object;
}

@JsonSerializable(
  checked: true,
  genericArgumentFactories: true,
  explicitToJson: true,
)
final class VocabularyEnvelopeDto<T> {
  const VocabularyEnvelopeDto({this.success, this.message, this.data});

  final bool? success;
  final String? message;
  final T? data;

  factory VocabularyEnvelopeDto.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$VocabularyEnvelopeDtoFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$VocabularyEnvelopeDtoToJson(this, toJsonT);
}

@JsonSerializable(
  checked: true,
  genericArgumentFactories: true,
  explicitToJson: true,
)
@VocabularyInteger()
final class VocabularyPageDto<T> {
  const VocabularyPageDto({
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
  final List<T>? content;

  factory VocabularyPageDto.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$VocabularyPageDtoFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$VocabularyPageDtoToJson(this, toJsonT);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyTopicDto {
  const VocabularyTopicDto({
    this.id,
    this.nameEn,
    this.nameVi,
    this.iconUrl,
    this.vocabularyCount,
    this.masteredCount,
  });

  final int? id;
  final String? nameEn;
  final String? nameVi;
  final String? iconUrl;
  final int? vocabularyCount;
  final int? masteredCount;

  factory VocabularyTopicDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyTopicDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyTopicDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyTopicBriefDto {
  const VocabularyTopicBriefDto({this.id, this.nameEn, this.nameVi});

  final int? id;
  final String? nameEn;
  final String? nameVi;

  factory VocabularyTopicBriefDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyTopicBriefDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyTopicBriefDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyWordDto {
  const VocabularyWordDto({
    this.id,
    this.topic,
    this.word,
    this.partsOfSpeech = const [],
    this.attribution = const {},
    this.ipaTranscription,
    this.cefrLevel,
    this.definitionVi,
    this.imageUrl,
    this.audioUsUrl,
    this.audioUkUrl,
    this.nuanceNote,
    this.exampleSentences,
    this.collocations,
    this.dialogue,
    this.userProgress,
  });

  final int? id;
  final VocabularyTopicBriefDto? topic;
  final String? word;
  @JsonKey(
    readValue: readVocabularyPartsOfSpeech,
    fromJson: parseVocabularyPartsOfSpeech,
  )
  final List<String> partsOfSpeech;
  @JsonKey(fromJson: parseVocabularyAttribution)
  final Map<String, String> attribution;
  final String? ipaTranscription;
  final String? cefrLevel;
  final String? definitionVi;
  final String? imageUrl;
  final String? audioUsUrl;
  final String? audioUkUrl;
  final String? nuanceNote;
  final List<VocabularyExampleDto>? exampleSentences;
  final List<VocabularyCollocationDto>? collocations;
  final List<VocabularyDialogueLineDto>? dialogue;
  final VocabularyUserProgressDto? userProgress;

  factory VocabularyWordDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyWordDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyWordDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyExampleDto {
  const VocabularyExampleDto({this.sentence, this.translationVi});

  final String? sentence;
  final String? translationVi;

  factory VocabularyExampleDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyExampleDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyExampleDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyCollocationDto {
  const VocabularyCollocationDto({this.phrase, this.meaningVi});

  final String? phrase;
  final String? meaningVi;

  factory VocabularyCollocationDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyCollocationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyCollocationDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyDialogueLineDto {
  const VocabularyDialogueLineDto({
    this.speaker,
    this.text,
    this.translationVi,
  });

  final String? speaker;
  final String? text;
  final String? translationVi;

  factory VocabularyDialogueLineDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyDialogueLineDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyDialogueLineDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyUserProgressDto {
  const VocabularyUserProgressDto({
    this.status,
    this.lastReviewedAt,
    this.nextReviewAt,
  });

  final String? status;
  final String? lastReviewedAt;
  final String? nextReviewAt;

  factory VocabularyUserProgressDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyUserProgressDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyUserProgressDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularySummaryDto {
  const VocabularySummaryDto({
    this.total,
    this.newCount,
    this.learningCount,
    this.reviewingCount,
    this.masteredCount,
    this.proficientCount,
    this.dueTodayCount,
  });

  final int? total;
  final int? newCount;
  final int? learningCount;
  final int? reviewingCount;
  final int? masteredCount;
  final int? proficientCount;
  final int? dueTodayCount;

  factory VocabularySummaryDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularySummaryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularySummaryDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyStatsDto {
  const VocabularyStatsDto({
    this.totalXp,
    this.currentStreak,
    this.longestStreak,
  });

  final int? totalXp;
  final int? currentStreak;
  final int? longestStreak;

  factory VocabularyStatsDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyStatsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyStatsDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyProgressDto {
  const VocabularyProgressDto({
    this.id,
    this.vocabularyId,
    this.word,
    this.status,
    this.nextReviewAt,
    this.lastPracticedAt,
    this.correctCount,
    this.incorrectCount,
  });

  final int? id;
  final int? vocabularyId;
  final String? word;
  final String? status;
  final String? nextReviewAt;
  final String? lastPracticedAt;
  final int? correctCount;
  final int? incorrectCount;

  factory VocabularyProgressDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyProgressDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyProgressDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyDueWordDto {
  const VocabularyDueWordDto({
    this.progressId,
    this.status,
    this.nextReviewAt,
    this.vocabularyId,
    this.word,
    this.partsOfSpeech = const [],
    this.attribution = const {},
    this.ipaTranscription,
    this.definitionVi,
    this.imageUrl,
    this.audioUsUrl,
    this.audioUkUrl,
    this.cefrLevel,
    this.topicId,
    this.topicNameEn,
  });

  final int? progressId;
  final String? status;
  final String? nextReviewAt;
  final int? vocabularyId;
  final String? word;
  @JsonKey(
    readValue: readVocabularyPartsOfSpeech,
    fromJson: parseVocabularyPartsOfSpeech,
  )
  final List<String> partsOfSpeech;
  @JsonKey(fromJson: parseVocabularyAttribution)
  final Map<String, String> attribution;
  final String? ipaTranscription;
  final String? definitionVi;
  final String? imageUrl;
  final String? audioUsUrl;
  final String? audioUkUrl;
  final String? cefrLevel;
  final int? topicId;
  final String? topicNameEn;

  factory VocabularyDueWordDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyDueWordDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyDueWordDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyDuePageDto {
  const VocabularyDuePageDto({
    this.dueCount,
    this.items,
    this.page,
    this.size,
    this.totalElements,
    this.totalPages,
  });

  final int? dueCount;
  final List<VocabularyDueWordDto>? items;
  final int? page;
  final int? size;
  final int? totalElements;
  final int? totalPages;

  factory VocabularyDuePageDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyDuePageDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyDuePageDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyReviewReceiptDto {
  const VocabularyReviewReceiptDto({
    this.vocabularyId,
    this.previousStatus,
    this.newStatus,
    this.nextReviewAt,
    this.intervalDays,
    this.xpEarned,
    this.totalXp,
    this.currentStreak,
  });

  final int? vocabularyId;
  final String? previousStatus;
  final String? newStatus;
  final String? nextReviewAt;
  final int? intervalDays;
  final int? xpEarned;
  final int? totalXp;
  final int? currentStreak;

  factory VocabularyReviewReceiptDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyReviewReceiptDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyReviewReceiptDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyMiniGameReceiptDto {
  const VocabularyMiniGameReceiptDto({
    this.xpEarned,
    this.totalXp,
    this.currentStreak,
    this.newVocabularyStatus,
    this.levelUp,
    this.resultId,
  });

  final int? xpEarned;
  final int? totalXp;
  final int? currentStreak;
  final String? newVocabularyStatus;
  final bool? levelUp;
  final int? resultId;

  factory VocabularyMiniGameReceiptDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyMiniGameReceiptDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyMiniGameReceiptDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyMiniGameHistoryDto {
  const VocabularyMiniGameHistoryDto({
    this.id,
    this.gameType,
    this.topicId,
    this.topicName,
    this.score,
    this.xpEarned,
    this.durationSeconds,
    this.playedAt,
  });

  final int? id;
  final String? gameType;
  final int? topicId;
  final String? topicName;
  final int? score;
  final int? xpEarned;
  final int? durationSeconds;
  final String? playedAt;

  factory VocabularyMiniGameHistoryDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyMiniGameHistoryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyMiniGameHistoryDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyReviewRequestDto {
  const VocabularyReviewRequestDto({
    required this.vocabularyId,
    required this.rating,
    required this.attemptId,
    required this.durationSeconds,
  });

  final int vocabularyId;
  final String rating;
  final String attemptId;
  final int durationSeconds;

  factory VocabularyReviewRequestDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyReviewRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyReviewRequestDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true)
@VocabularyInteger()
final class VocabularyMiniGameRequestDto {
  const VocabularyMiniGameRequestDto({
    required this.vocabularyId,
    required this.gameType,
    required this.isCorrect,
    required this.attemptId,
    required this.durationSeconds,
  });

  final int vocabularyId;
  final String gameType;
  final bool isCorrect;
  final String attemptId;
  final int durationSeconds;

  factory VocabularyMiniGameRequestDto.fromJson(Map<String, dynamic> json) =>
      _$VocabularyMiniGameRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VocabularyMiniGameRequestDtoToJson(this);
}
