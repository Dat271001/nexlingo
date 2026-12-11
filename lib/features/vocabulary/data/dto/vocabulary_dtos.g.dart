// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vocabulary_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VocabularyEnvelopeDto<T> _$VocabularyEnvelopeDtoFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => $checkedCreate('VocabularyEnvelopeDto', json, ($checkedConvert) {
  final val = VocabularyEnvelopeDto<T>(
    success: $checkedConvert('success', (v) => v as bool?),
    message: $checkedConvert('message', (v) => v as String?),
    data: $checkedConvert(
      'data',
      (v) => _$nullableGenericFromJson(v, fromJsonT),
    ),
  );
  return val;
});

Map<String, dynamic> _$VocabularyEnvelopeDtoToJson<T>(
  VocabularyEnvelopeDto<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': _$nullableGenericToJson(instance.data, toJsonT),
};

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) => input == null ? null : fromJson(input);

Object? _$nullableGenericToJson<T>(
  T? input,
  Object? Function(T value) toJson,
) => input == null ? null : toJson(input);

VocabularyPageDto<T> _$VocabularyPageDtoFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => $checkedCreate('VocabularyPageDto', json, ($checkedConvert) {
  final val = VocabularyPageDto<T>(
    currentPage: $checkedConvert(
      'currentPage',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    pageSize: $checkedConvert(
      'pageSize',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    totalPages: $checkedConvert(
      'totalPages',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    totalElements: $checkedConvert(
      'totalElements',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    content: $checkedConvert(
      'content',
      (v) => (v as List<dynamic>?)?.map(fromJsonT).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$VocabularyPageDtoToJson<T>(
  VocabularyPageDto<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'currentPage': const VocabularyInteger().toJson(instance.currentPage),
  'pageSize': const VocabularyInteger().toJson(instance.pageSize),
  'totalPages': const VocabularyInteger().toJson(instance.totalPages),
  'totalElements': const VocabularyInteger().toJson(instance.totalElements),
  'content': instance.content?.map(toJsonT).toList(),
};

VocabularyTopicDto _$VocabularyTopicDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('VocabularyTopicDto', json, ($checkedConvert) {
      final val = VocabularyTopicDto(
        id: $checkedConvert('id', (v) => const VocabularyInteger().fromJson(v)),
        nameEn: $checkedConvert('nameEn', (v) => v as String?),
        nameVi: $checkedConvert('nameVi', (v) => v as String?),
        iconUrl: $checkedConvert('iconUrl', (v) => v as String?),
        vocabularyCount: $checkedConvert(
          'vocabularyCount',
          (v) => const VocabularyInteger().fromJson(v),
        ),
        masteredCount: $checkedConvert(
          'masteredCount',
          (v) => const VocabularyInteger().fromJson(v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$VocabularyTopicDtoToJson(
  VocabularyTopicDto instance,
) => <String, dynamic>{
  'id': const VocabularyInteger().toJson(instance.id),
  'nameEn': instance.nameEn,
  'nameVi': instance.nameVi,
  'iconUrl': instance.iconUrl,
  'vocabularyCount': const VocabularyInteger().toJson(instance.vocabularyCount),
  'masteredCount': const VocabularyInteger().toJson(instance.masteredCount),
};

VocabularyTopicBriefDto _$VocabularyTopicBriefDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyTopicBriefDto', json, ($checkedConvert) {
  final val = VocabularyTopicBriefDto(
    id: $checkedConvert('id', (v) => const VocabularyInteger().fromJson(v)),
    nameEn: $checkedConvert('nameEn', (v) => v as String?),
    nameVi: $checkedConvert('nameVi', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$VocabularyTopicBriefDtoToJson(
  VocabularyTopicBriefDto instance,
) => <String, dynamic>{
  'id': const VocabularyInteger().toJson(instance.id),
  'nameEn': instance.nameEn,
  'nameVi': instance.nameVi,
};

VocabularyWordDto _$VocabularyWordDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyWordDto', json, ($checkedConvert) {
  final val = VocabularyWordDto(
    id: $checkedConvert('id', (v) => const VocabularyInteger().fromJson(v)),
    topic: $checkedConvert(
      'topic',
      (v) => v == null
          ? null
          : VocabularyTopicBriefDto.fromJson(v as Map<String, dynamic>),
    ),
    word: $checkedConvert('word', (v) => v as String?),
    partsOfSpeech: $checkedConvert(
      'partsOfSpeech',
      (v) => v == null ? const [] : parseVocabularyPartsOfSpeech(v),
      readValue: readVocabularyPartsOfSpeech,
    ),
    attribution: $checkedConvert(
      'attribution',
      (v) => v == null ? const {} : parseVocabularyAttribution(v),
    ),
    ipaTranscription: $checkedConvert('ipaTranscription', (v) => v as String?),
    cefrLevel: $checkedConvert('cefrLevel', (v) => v as String?),
    definitionVi: $checkedConvert('definitionVi', (v) => v as String?),
    imageUrl: $checkedConvert('imageUrl', (v) => v as String?),
    audioUsUrl: $checkedConvert('audioUsUrl', (v) => v as String?),
    audioUkUrl: $checkedConvert('audioUkUrl', (v) => v as String?),
    nuanceNote: $checkedConvert('nuanceNote', (v) => v as String?),
    exampleSentences: $checkedConvert(
      'exampleSentences',
      (v) => (v as List<dynamic>?)
          ?.map((e) => VocabularyExampleDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    collocations: $checkedConvert(
      'collocations',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => VocabularyCollocationDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    dialogue: $checkedConvert(
      'dialogue',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) =>
                VocabularyDialogueLineDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    userProgress: $checkedConvert(
      'userProgress',
      (v) => v == null
          ? null
          : VocabularyUserProgressDto.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$VocabularyWordDtoToJson(VocabularyWordDto instance) =>
    <String, dynamic>{
      'id': const VocabularyInteger().toJson(instance.id),
      'topic': instance.topic?.toJson(),
      'word': instance.word,
      'partsOfSpeech': instance.partsOfSpeech,
      'attribution': instance.attribution,
      'ipaTranscription': instance.ipaTranscription,
      'cefrLevel': instance.cefrLevel,
      'definitionVi': instance.definitionVi,
      'imageUrl': instance.imageUrl,
      'audioUsUrl': instance.audioUsUrl,
      'audioUkUrl': instance.audioUkUrl,
      'nuanceNote': instance.nuanceNote,
      'exampleSentences': instance.exampleSentences
          ?.map((e) => e.toJson())
          .toList(),
      'collocations': instance.collocations?.map((e) => e.toJson()).toList(),
      'dialogue': instance.dialogue?.map((e) => e.toJson()).toList(),
      'userProgress': instance.userProgress?.toJson(),
    };

VocabularyExampleDto _$VocabularyExampleDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyExampleDto', json, ($checkedConvert) {
  final val = VocabularyExampleDto(
    sentence: $checkedConvert('sentence', (v) => v as String?),
    translationVi: $checkedConvert('translationVi', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$VocabularyExampleDtoToJson(
  VocabularyExampleDto instance,
) => <String, dynamic>{
  'sentence': instance.sentence,
  'translationVi': instance.translationVi,
};

VocabularyCollocationDto _$VocabularyCollocationDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyCollocationDto', json, ($checkedConvert) {
  final val = VocabularyCollocationDto(
    phrase: $checkedConvert('phrase', (v) => v as String?),
    meaningVi: $checkedConvert('meaningVi', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$VocabularyCollocationDtoToJson(
  VocabularyCollocationDto instance,
) => <String, dynamic>{
  'phrase': instance.phrase,
  'meaningVi': instance.meaningVi,
};

VocabularyDialogueLineDto _$VocabularyDialogueLineDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyDialogueLineDto', json, ($checkedConvert) {
  final val = VocabularyDialogueLineDto(
    speaker: $checkedConvert('speaker', (v) => v as String?),
    text: $checkedConvert('text', (v) => v as String?),
    translationVi: $checkedConvert('translationVi', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$VocabularyDialogueLineDtoToJson(
  VocabularyDialogueLineDto instance,
) => <String, dynamic>{
  'speaker': instance.speaker,
  'text': instance.text,
  'translationVi': instance.translationVi,
};

VocabularyUserProgressDto _$VocabularyUserProgressDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyUserProgressDto', json, ($checkedConvert) {
  final val = VocabularyUserProgressDto(
    status: $checkedConvert('status', (v) => v as String?),
    lastReviewedAt: $checkedConvert('lastReviewedAt', (v) => v as String?),
    nextReviewAt: $checkedConvert('nextReviewAt', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$VocabularyUserProgressDtoToJson(
  VocabularyUserProgressDto instance,
) => <String, dynamic>{
  'status': instance.status,
  'lastReviewedAt': instance.lastReviewedAt,
  'nextReviewAt': instance.nextReviewAt,
};

VocabularySummaryDto _$VocabularySummaryDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularySummaryDto', json, ($checkedConvert) {
  final val = VocabularySummaryDto(
    total: $checkedConvert(
      'total',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    newCount: $checkedConvert(
      'newCount',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    learningCount: $checkedConvert(
      'learningCount',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    reviewingCount: $checkedConvert(
      'reviewingCount',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    masteredCount: $checkedConvert(
      'masteredCount',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    proficientCount: $checkedConvert(
      'proficientCount',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    dueTodayCount: $checkedConvert(
      'dueTodayCount',
      (v) => const VocabularyInteger().fromJson(v),
    ),
  );
  return val;
});

Map<String, dynamic> _$VocabularySummaryDtoToJson(
  VocabularySummaryDto instance,
) => <String, dynamic>{
  'total': const VocabularyInteger().toJson(instance.total),
  'newCount': const VocabularyInteger().toJson(instance.newCount),
  'learningCount': const VocabularyInteger().toJson(instance.learningCount),
  'reviewingCount': const VocabularyInteger().toJson(instance.reviewingCount),
  'masteredCount': const VocabularyInteger().toJson(instance.masteredCount),
  'proficientCount': const VocabularyInteger().toJson(instance.proficientCount),
  'dueTodayCount': const VocabularyInteger().toJson(instance.dueTodayCount),
};

VocabularyStatsDto _$VocabularyStatsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('VocabularyStatsDto', json, ($checkedConvert) {
      final val = VocabularyStatsDto(
        totalXp: $checkedConvert(
          'totalXp',
          (v) => const VocabularyInteger().fromJson(v),
        ),
        currentStreak: $checkedConvert(
          'currentStreak',
          (v) => const VocabularyInteger().fromJson(v),
        ),
        longestStreak: $checkedConvert(
          'longestStreak',
          (v) => const VocabularyInteger().fromJson(v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$VocabularyStatsDtoToJson(VocabularyStatsDto instance) =>
    <String, dynamic>{
      'totalXp': const VocabularyInteger().toJson(instance.totalXp),
      'currentStreak': const VocabularyInteger().toJson(instance.currentStreak),
      'longestStreak': const VocabularyInteger().toJson(instance.longestStreak),
    };

VocabularyProgressDto _$VocabularyProgressDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyProgressDto', json, ($checkedConvert) {
  final val = VocabularyProgressDto(
    id: $checkedConvert('id', (v) => const VocabularyInteger().fromJson(v)),
    vocabularyId: $checkedConvert(
      'vocabularyId',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    word: $checkedConvert('word', (v) => v as String?),
    status: $checkedConvert('status', (v) => v as String?),
    nextReviewAt: $checkedConvert('nextReviewAt', (v) => v as String?),
    lastPracticedAt: $checkedConvert('lastPracticedAt', (v) => v as String?),
    correctCount: $checkedConvert(
      'correctCount',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    incorrectCount: $checkedConvert(
      'incorrectCount',
      (v) => const VocabularyInteger().fromJson(v),
    ),
  );
  return val;
});

Map<String, dynamic> _$VocabularyProgressDtoToJson(
  VocabularyProgressDto instance,
) => <String, dynamic>{
  'id': const VocabularyInteger().toJson(instance.id),
  'vocabularyId': const VocabularyInteger().toJson(instance.vocabularyId),
  'word': instance.word,
  'status': instance.status,
  'nextReviewAt': instance.nextReviewAt,
  'lastPracticedAt': instance.lastPracticedAt,
  'correctCount': const VocabularyInteger().toJson(instance.correctCount),
  'incorrectCount': const VocabularyInteger().toJson(instance.incorrectCount),
};

VocabularyDueWordDto _$VocabularyDueWordDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyDueWordDto', json, ($checkedConvert) {
  final val = VocabularyDueWordDto(
    progressId: $checkedConvert(
      'progressId',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    status: $checkedConvert('status', (v) => v as String?),
    nextReviewAt: $checkedConvert('nextReviewAt', (v) => v as String?),
    vocabularyId: $checkedConvert(
      'vocabularyId',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    word: $checkedConvert('word', (v) => v as String?),
    partsOfSpeech: $checkedConvert(
      'partsOfSpeech',
      (v) => v == null ? const [] : parseVocabularyPartsOfSpeech(v),
      readValue: readVocabularyPartsOfSpeech,
    ),
    attribution: $checkedConvert(
      'attribution',
      (v) => v == null ? const {} : parseVocabularyAttribution(v),
    ),
    ipaTranscription: $checkedConvert('ipaTranscription', (v) => v as String?),
    definitionVi: $checkedConvert('definitionVi', (v) => v as String?),
    imageUrl: $checkedConvert('imageUrl', (v) => v as String?),
    audioUsUrl: $checkedConvert('audioUsUrl', (v) => v as String?),
    audioUkUrl: $checkedConvert('audioUkUrl', (v) => v as String?),
    cefrLevel: $checkedConvert('cefrLevel', (v) => v as String?),
    topicId: $checkedConvert(
      'topicId',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    topicNameEn: $checkedConvert('topicNameEn', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$VocabularyDueWordDtoToJson(
  VocabularyDueWordDto instance,
) => <String, dynamic>{
  'progressId': const VocabularyInteger().toJson(instance.progressId),
  'status': instance.status,
  'nextReviewAt': instance.nextReviewAt,
  'vocabularyId': const VocabularyInteger().toJson(instance.vocabularyId),
  'word': instance.word,
  'partsOfSpeech': instance.partsOfSpeech,
  'attribution': instance.attribution,
  'ipaTranscription': instance.ipaTranscription,
  'definitionVi': instance.definitionVi,
  'imageUrl': instance.imageUrl,
  'audioUsUrl': instance.audioUsUrl,
  'audioUkUrl': instance.audioUkUrl,
  'cefrLevel': instance.cefrLevel,
  'topicId': const VocabularyInteger().toJson(instance.topicId),
  'topicNameEn': instance.topicNameEn,
};

VocabularyDuePageDto _$VocabularyDuePageDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyDuePageDto', json, ($checkedConvert) {
  final val = VocabularyDuePageDto(
    dueCount: $checkedConvert(
      'dueCount',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>?)
          ?.map((e) => VocabularyDueWordDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    page: $checkedConvert('page', (v) => const VocabularyInteger().fromJson(v)),
    size: $checkedConvert('size', (v) => const VocabularyInteger().fromJson(v)),
    totalElements: $checkedConvert(
      'totalElements',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    totalPages: $checkedConvert(
      'totalPages',
      (v) => const VocabularyInteger().fromJson(v),
    ),
  );
  return val;
});

Map<String, dynamic> _$VocabularyDuePageDtoToJson(
  VocabularyDuePageDto instance,
) => <String, dynamic>{
  'dueCount': const VocabularyInteger().toJson(instance.dueCount),
  'items': instance.items?.map((e) => e.toJson()).toList(),
  'page': const VocabularyInteger().toJson(instance.page),
  'size': const VocabularyInteger().toJson(instance.size),
  'totalElements': const VocabularyInteger().toJson(instance.totalElements),
  'totalPages': const VocabularyInteger().toJson(instance.totalPages),
};

VocabularyReviewReceiptDto _$VocabularyReviewReceiptDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyReviewReceiptDto', json, ($checkedConvert) {
  final val = VocabularyReviewReceiptDto(
    vocabularyId: $checkedConvert(
      'vocabularyId',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    previousStatus: $checkedConvert('previousStatus', (v) => v as String?),
    newStatus: $checkedConvert('newStatus', (v) => v as String?),
    nextReviewAt: $checkedConvert('nextReviewAt', (v) => v as String?),
    intervalDays: $checkedConvert(
      'intervalDays',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    xpEarned: $checkedConvert(
      'xpEarned',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    totalXp: $checkedConvert(
      'totalXp',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    currentStreak: $checkedConvert(
      'currentStreak',
      (v) => const VocabularyInteger().fromJson(v),
    ),
  );
  return val;
});

Map<String, dynamic> _$VocabularyReviewReceiptDtoToJson(
  VocabularyReviewReceiptDto instance,
) => <String, dynamic>{
  'vocabularyId': const VocabularyInteger().toJson(instance.vocabularyId),
  'previousStatus': instance.previousStatus,
  'newStatus': instance.newStatus,
  'nextReviewAt': instance.nextReviewAt,
  'intervalDays': const VocabularyInteger().toJson(instance.intervalDays),
  'xpEarned': const VocabularyInteger().toJson(instance.xpEarned),
  'totalXp': const VocabularyInteger().toJson(instance.totalXp),
  'currentStreak': const VocabularyInteger().toJson(instance.currentStreak),
};

VocabularyMiniGameReceiptDto _$VocabularyMiniGameReceiptDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyMiniGameReceiptDto', json, ($checkedConvert) {
  final val = VocabularyMiniGameReceiptDto(
    xpEarned: $checkedConvert(
      'xpEarned',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    totalXp: $checkedConvert(
      'totalXp',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    currentStreak: $checkedConvert(
      'currentStreak',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    newVocabularyStatus: $checkedConvert(
      'newVocabularyStatus',
      (v) => v as String?,
    ),
    levelUp: $checkedConvert('levelUp', (v) => v as bool?),
    resultId: $checkedConvert(
      'resultId',
      (v) => const VocabularyInteger().fromJson(v),
    ),
  );
  return val;
});

Map<String, dynamic> _$VocabularyMiniGameReceiptDtoToJson(
  VocabularyMiniGameReceiptDto instance,
) => <String, dynamic>{
  'xpEarned': const VocabularyInteger().toJson(instance.xpEarned),
  'totalXp': const VocabularyInteger().toJson(instance.totalXp),
  'currentStreak': const VocabularyInteger().toJson(instance.currentStreak),
  'newVocabularyStatus': instance.newVocabularyStatus,
  'levelUp': instance.levelUp,
  'resultId': const VocabularyInteger().toJson(instance.resultId),
};

VocabularyMiniGameHistoryDto _$VocabularyMiniGameHistoryDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyMiniGameHistoryDto', json, ($checkedConvert) {
  final val = VocabularyMiniGameHistoryDto(
    id: $checkedConvert('id', (v) => const VocabularyInteger().fromJson(v)),
    gameType: $checkedConvert('gameType', (v) => v as String?),
    topicId: $checkedConvert(
      'topicId',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    topicName: $checkedConvert('topicName', (v) => v as String?),
    score: $checkedConvert(
      'score',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    xpEarned: $checkedConvert(
      'xpEarned',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    durationSeconds: $checkedConvert(
      'durationSeconds',
      (v) => const VocabularyInteger().fromJson(v),
    ),
    playedAt: $checkedConvert('playedAt', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$VocabularyMiniGameHistoryDtoToJson(
  VocabularyMiniGameHistoryDto instance,
) => <String, dynamic>{
  'id': const VocabularyInteger().toJson(instance.id),
  'gameType': instance.gameType,
  'topicId': const VocabularyInteger().toJson(instance.topicId),
  'topicName': instance.topicName,
  'score': const VocabularyInteger().toJson(instance.score),
  'xpEarned': const VocabularyInteger().toJson(instance.xpEarned),
  'durationSeconds': const VocabularyInteger().toJson(instance.durationSeconds),
  'playedAt': instance.playedAt,
};

VocabularyReviewRequestDto _$VocabularyReviewRequestDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyReviewRequestDto', json, ($checkedConvert) {
  final val = VocabularyReviewRequestDto(
    vocabularyId: $checkedConvert('vocabularyId', (v) => (v as num).toInt()),
    rating: $checkedConvert('rating', (v) => v as String),
    attemptId: $checkedConvert('attemptId', (v) => v as String),
    durationSeconds: $checkedConvert(
      'durationSeconds',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$VocabularyReviewRequestDtoToJson(
  VocabularyReviewRequestDto instance,
) => <String, dynamic>{
  'vocabularyId': instance.vocabularyId,
  'rating': instance.rating,
  'attemptId': instance.attemptId,
  'durationSeconds': instance.durationSeconds,
};

VocabularyMiniGameRequestDto _$VocabularyMiniGameRequestDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VocabularyMiniGameRequestDto', json, ($checkedConvert) {
  final val = VocabularyMiniGameRequestDto(
    vocabularyId: $checkedConvert('vocabularyId', (v) => (v as num).toInt()),
    gameType: $checkedConvert('gameType', (v) => v as String),
    isCorrect: $checkedConvert('isCorrect', (v) => v as bool),
    attemptId: $checkedConvert('attemptId', (v) => v as String),
    durationSeconds: $checkedConvert(
      'durationSeconds',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$VocabularyMiniGameRequestDtoToJson(
  VocabularyMiniGameRequestDto instance,
) => <String, dynamic>{
  'vocabularyId': instance.vocabularyId,
  'gameType': instance.gameType,
  'isCorrect': instance.isCorrect,
  'attemptId': instance.attemptId,
  'durationSeconds': instance.durationSeconds,
};
