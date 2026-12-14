// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pronunciation_learning_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IpaPhonemeResponseDto _$IpaPhonemeResponseDtoFromJson(
  Map<String, dynamic> json,
) => IpaPhonemeResponseDto(
  id: (json['id'] as num?)?.toInt(),
  symbol: json['symbol'] as String?,
  phonemeType: json['phonemeType'] as String?,
  nameVi: json['nameVi'] as String?,
  audioMaleUrl: json['audioMaleUrl'] as String?,
  audioFemaleUrl: json['audioFemaleUrl'] as String?,
  isCommonVnError: json['isCommonVnError'] as bool?,
  cefrIntroLevel: json['cefrIntroLevel'] as String?,
);

Map<String, dynamic> _$IpaPhonemeResponseDtoToJson(
  IpaPhonemeResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'symbol': instance.symbol,
  'phonemeType': instance.phonemeType,
  'nameVi': instance.nameVi,
  'audioMaleUrl': instance.audioMaleUrl,
  'audioFemaleUrl': instance.audioFemaleUrl,
  'isCommonVnError': instance.isCommonVnError,
  'cefrIntroLevel': instance.cefrIntroLevel,
};

IpaPhonemeDetailResponseDto _$IpaPhonemeDetailResponseDtoFromJson(
  Map<String, dynamic> json,
) => IpaPhonemeDetailResponseDto(
  id: (json['id'] as num?)?.toInt(),
  symbol: json['symbol'] as String?,
  phonemeType: json['phonemeType'] as String?,
  nameVi: json['nameVi'] as String?,
  audioMaleUrl: json['audioMaleUrl'] as String?,
  audioFemaleUrl: json['audioFemaleUrl'] as String?,
  audioMaleTtsUrl: json['audioMaleTtsUrl'] as String?,
  audioFemaleTtsUrl: json['audioFemaleTtsUrl'] as String?,
  videoMouthUrl: json['videoMouthUrl'] as String?,
  isCommonVnError: json['isCommonVnError'] as bool?,
  pronunciationTipVi: json['pronunciationTipVi'] as String?,
  cefrIntroLevel: json['cefrIntroLevel'] as String?,
  exampleWords: (json['exampleWords'] as List<dynamic>?)
      ?.map(
        (e) => IpaExampleWordResponseDto.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$IpaPhonemeDetailResponseDtoToJson(
  IpaPhonemeDetailResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'symbol': instance.symbol,
  'phonemeType': instance.phonemeType,
  'nameVi': instance.nameVi,
  'audioMaleUrl': instance.audioMaleUrl,
  'audioFemaleUrl': instance.audioFemaleUrl,
  'audioMaleTtsUrl': instance.audioMaleTtsUrl,
  'audioFemaleTtsUrl': instance.audioFemaleTtsUrl,
  'videoMouthUrl': instance.videoMouthUrl,
  'isCommonVnError': instance.isCommonVnError,
  'pronunciationTipVi': instance.pronunciationTipVi,
  'cefrIntroLevel': instance.cefrIntroLevel,
  'exampleWords': instance.exampleWords,
};

IpaExampleWordResponseDto _$IpaExampleWordResponseDtoFromJson(
  Map<String, dynamic> json,
) => IpaExampleWordResponseDto(
  id: (json['id'] as num?)?.toInt(),
  word: json['word'] as String?,
  ipaTranscription: json['ipaTranscription'] as String?,
  audioUrl: json['audioUrl'] as String?,
  ttsUrl: json['ttsUrl'] as String?,
);

Map<String, dynamic> _$IpaExampleWordResponseDtoToJson(
  IpaExampleWordResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'word': instance.word,
  'ipaTranscription': instance.ipaTranscription,
  'audioUrl': instance.audioUrl,
  'ttsUrl': instance.ttsUrl,
};

IpaPracticeHistoryResponseDto _$IpaPracticeHistoryResponseDtoFromJson(
  Map<String, dynamic> json,
) => IpaPracticeHistoryResponseDto(
  id: (json['id'] as num?)?.toInt(),
  exampleWordId: (json['exampleWordId'] as num?)?.toInt(),
  phonemeId: (json['phonemeId'] as num?)?.toInt(),
  word: json['word'] as String?,
  ipaTranscription: json['ipaTranscription'] as String?,
  meaningVi: json['meaningVi'] as String?,
  overallScore: json['overallScore'] as num?,
  scoreLevel: json['scoreLevel'] as String?,
  fluencyScore: json['fluencyScore'] as num?,
  completenessScore: json['completenessScore'] as num?,
  stressCorrect: json['stressCorrect'] as bool?,
  scoreColor: json['scoreColor'] as String?,
  practicedAt: json['practicedAt'] as String?,
);

Map<String, dynamic> _$IpaPracticeHistoryResponseDtoToJson(
  IpaPracticeHistoryResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'exampleWordId': instance.exampleWordId,
  'phonemeId': instance.phonemeId,
  'word': instance.word,
  'ipaTranscription': instance.ipaTranscription,
  'meaningVi': instance.meaningVi,
  'overallScore': instance.overallScore,
  'scoreLevel': instance.scoreLevel,
  'fluencyScore': instance.fluencyScore,
  'completenessScore': instance.completenessScore,
  'stressCorrect': instance.stressCorrect,
  'scoreColor': instance.scoreColor,
  'practicedAt': instance.practicedAt,
};

IpaPracticeHistoryPageDto _$IpaPracticeHistoryPageDtoFromJson(
  Map<String, dynamic> json,
) => IpaPracticeHistoryPageDto(
  currentPage: (json['currentPage'] as num?)?.toInt(),
  pageSize: (json['pageSize'] as num?)?.toInt(),
  totalPages: (json['totalPages'] as num?)?.toInt(),
  totalElements: (json['totalElements'] as num?)?.toInt(),
  content: (json['content'] as List<dynamic>?)
      ?.map(
        (e) =>
            IpaPracticeHistoryResponseDto.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$IpaPracticeHistoryPageDtoToJson(
  IpaPracticeHistoryPageDto instance,
) => <String, dynamic>{
  'currentPage': instance.currentPage,
  'pageSize': instance.pageSize,
  'totalPages': instance.totalPages,
  'totalElements': instance.totalElements,
  'content': instance.content,
};

IpaPracticeHistoryDetailResponseDto
_$IpaPracticeHistoryDetailResponseDtoFromJson(Map<String, dynamic> json) =>
    IpaPracticeHistoryDetailResponseDto(
      practiceId: (json['practiceId'] as num?)?.toInt(),
      exampleWordId: (json['exampleWordId'] as num?)?.toInt(),
      phonemeId: (json['phonemeId'] as num?)?.toInt(),
      phonemeSymbol: json['phonemeSymbol'] as String?,
      word: json['word'] as String?,
      ipaTranscription: json['ipaTranscription'] as String?,
      meaningVi: json['meaningVi'] as String?,
      wordAudioUrl: json['wordAudioUrl'] as String?,
      ttsUrl: json['ttsUrl'] as String?,
      overallScore: json['overallScore'] as num?,
      scoreLevel: json['scoreLevel'] as String?,
      scoreColor: json['scoreColor'] as String?,
      fluencyScore: json['fluencyScore'] as num?,
      completenessScore: json['completenessScore'] as num?,
      stressCorrect: json['stressCorrect'] as bool?,
      practicedAt: json['practicedAt'] as String?,
      phonemes: (json['phonemes'] as List<dynamic>?)
          ?.map((e) => PhonemeScoreDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      syllables: (json['syllables'] as List<dynamic>?)
          ?.map((e) => SyllableScoreDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$IpaPracticeHistoryDetailResponseDtoToJson(
  IpaPracticeHistoryDetailResponseDto instance,
) => <String, dynamic>{
  'practiceId': instance.practiceId,
  'exampleWordId': instance.exampleWordId,
  'phonemeId': instance.phonemeId,
  'phonemeSymbol': instance.phonemeSymbol,
  'word': instance.word,
  'ipaTranscription': instance.ipaTranscription,
  'meaningVi': instance.meaningVi,
  'wordAudioUrl': instance.wordAudioUrl,
  'ttsUrl': instance.ttsUrl,
  'overallScore': instance.overallScore,
  'scoreLevel': instance.scoreLevel,
  'scoreColor': instance.scoreColor,
  'fluencyScore': instance.fluencyScore,
  'completenessScore': instance.completenessScore,
  'stressCorrect': instance.stressCorrect,
  'practicedAt': instance.practicedAt,
  'phonemes': instance.phonemes,
  'syllables': instance.syllables,
};

IpaPhonemeBookmarkResponseDto _$IpaPhonemeBookmarkResponseDtoFromJson(
  Map<String, dynamic> json,
) => IpaPhonemeBookmarkResponseDto(
  phonemeId: (json['phonemeId'] as num?)?.toInt(),
  symbol: json['symbol'] as String?,
  phonemeType: json['phonemeType'] as String?,
  nameVi: json['nameVi'] as String?,
  audioMaleUrl: json['audioMaleUrl'] as String?,
  audioFemaleUrl: json['audioFemaleUrl'] as String?,
  isCommonVnError: json['isCommonVnError'] as bool?,
  cefrIntroLevel: json['cefrIntroLevel'] as String?,
  pronunciationTipVi: json['pronunciationTipVi'] as String?,
  bookmarkedAt: json['bookmarkedAt'] as String?,
);

Map<String, dynamic> _$IpaPhonemeBookmarkResponseDtoToJson(
  IpaPhonemeBookmarkResponseDto instance,
) => <String, dynamic>{
  'phonemeId': instance.phonemeId,
  'symbol': instance.symbol,
  'phonemeType': instance.phonemeType,
  'nameVi': instance.nameVi,
  'audioMaleUrl': instance.audioMaleUrl,
  'audioFemaleUrl': instance.audioFemaleUrl,
  'isCommonVnError': instance.isCommonVnError,
  'cefrIntroLevel': instance.cefrIntroLevel,
  'pronunciationTipVi': instance.pronunciationTipVi,
  'bookmarkedAt': instance.bookmarkedAt,
};

IpaMasterySummaryResponseDto _$IpaMasterySummaryResponseDtoFromJson(
  Map<String, dynamic> json,
) => IpaMasterySummaryResponseDto(
  totalPhonemes: (json['totalPhonemes'] as num?)?.toInt(),
  masteredCount: (json['masteredCount'] as num?)?.toInt(),
  learningCount: (json['learningCount'] as num?)?.toInt(),
  needsPracticeCount: (json['needsPracticeCount'] as num?)?.toInt(),
  unlearnedCount: (json['unlearnedCount'] as num?)?.toInt(),
  overallMasteryPercent: (json['overallMasteryPercent'] as num?)?.toDouble(),
  phonemes: (json['phonemes'] as List<dynamic>?)
      ?.map((e) => IpaPhonemeMasteryDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$IpaMasterySummaryResponseDtoToJson(
  IpaMasterySummaryResponseDto instance,
) => <String, dynamic>{
  'totalPhonemes': instance.totalPhonemes,
  'masteredCount': instance.masteredCount,
  'learningCount': instance.learningCount,
  'needsPracticeCount': instance.needsPracticeCount,
  'unlearnedCount': instance.unlearnedCount,
  'overallMasteryPercent': instance.overallMasteryPercent,
  'phonemes': instance.phonemes,
};

IpaPhonemeMasteryDto _$IpaPhonemeMasteryDtoFromJson(
  Map<String, dynamic> json,
) => IpaPhonemeMasteryDto(
  id: (json['id'] as num?)?.toInt(),
  symbol: json['symbol'] as String?,
  phonemeType: json['phonemeType'] as String?,
  nameVi: json['nameVi'] as String?,
  masteryStatus: json['masteryStatus'] as String?,
  averageScore: (json['averageScore'] as num?)?.toDouble(),
  maxScore: (json['maxScore'] as num?)?.toInt(),
  practiceCount: (json['practiceCount'] as num?)?.toInt(),
  isCommonVnError: json['isCommonVnError'] as bool?,
);

Map<String, dynamic> _$IpaPhonemeMasteryDtoToJson(
  IpaPhonemeMasteryDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'symbol': instance.symbol,
  'phonemeType': instance.phonemeType,
  'nameVi': instance.nameVi,
  'masteryStatus': instance.masteryStatus,
  'averageScore': instance.averageScore,
  'maxScore': instance.maxScore,
  'practiceCount': instance.practiceCount,
  'isCommonVnError': instance.isCommonVnError,
};

IpaMinimalPairResponseDto _$IpaMinimalPairResponseDtoFromJson(
  Map<String, dynamic> json,
) => IpaMinimalPairResponseDto(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String?,
  description: json['description'] as String?,
  phoneme1Id: (json['phoneme1Id'] as num?)?.toInt(),
  phoneme1Symbol: json['phoneme1Symbol'] as String?,
  word1: json['word1'] as String?,
  ipa1: json['ipa1'] as String?,
  audio1Url: json['audio1Url'] as String?,
  phoneme2Id: (json['phoneme2Id'] as num?)?.toInt(),
  phoneme2Symbol: json['phoneme2Symbol'] as String?,
  word2: json['word2'] as String?,
  ipa2: json['ipa2'] as String?,
  audio2Url: json['audio2Url'] as String?,
);

Map<String, dynamic> _$IpaMinimalPairResponseDtoToJson(
  IpaMinimalPairResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'phoneme1Id': instance.phoneme1Id,
  'phoneme1Symbol': instance.phoneme1Symbol,
  'word1': instance.word1,
  'ipa1': instance.ipa1,
  'audio1Url': instance.audio1Url,
  'phoneme2Id': instance.phoneme2Id,
  'phoneme2Symbol': instance.phoneme2Symbol,
  'word2': instance.word2,
  'ipa2': instance.ipa2,
  'audio2Url': instance.audio2Url,
};

PronunciationResultResponseDto _$PronunciationResultResponseDtoFromJson(
  Map<String, dynamic> json,
) => PronunciationResultResponseDto(
  practiceId: (json['practiceId'] as num?)?.toInt(),
  exampleWordId: (json['exampleWordId'] as num?)?.toInt(),
  phonemeId: (json['phonemeId'] as num?)?.toInt(),
  overallScore: json['overallScore'] as num?,
  fluencyScore: json['fluencyScore'] as num?,
  completenessScore: json['completenessScore'] as num?,
  stressCorrect: json['stressCorrect'] as bool?,
  phonemes: (json['phonemes'] as List<dynamic>?)
      ?.map((e) => PhonemeScoreDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  syllables: (json['syllables'] as List<dynamic>?)
      ?.map((e) => SyllableScoreDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  scoreLevel: json['scoreLevel'] as String?,
);

Map<String, dynamic> _$PronunciationResultResponseDtoToJson(
  PronunciationResultResponseDto instance,
) => <String, dynamic>{
  'practiceId': instance.practiceId,
  'exampleWordId': instance.exampleWordId,
  'phonemeId': instance.phonemeId,
  'overallScore': instance.overallScore,
  'fluencyScore': instance.fluencyScore,
  'completenessScore': instance.completenessScore,
  'stressCorrect': instance.stressCorrect,
  'phonemes': instance.phonemes,
  'syllables': instance.syllables,
  'scoreLevel': instance.scoreLevel,
};

PhonemeScoreDto _$PhonemeScoreDtoFromJson(Map<String, dynamic> json) =>
    PhonemeScoreDto(
      phoneme: json['phoneme'] as String?,
      accuracyScore: json['accuracyScore'] as num?,
      color: json['color'] as String?,
      expectedPhoneme: json['expectedPhoneme'] as String?,
      recognizedPhoneme: json['recognizedPhoneme'] as String?,
      errorType: json['errorType'] as String?,
      correctionHint: json['correctionHint'] as String?,
      scoreLevel: json['scoreLevel'] as String?,
    );

Map<String, dynamic> _$PhonemeScoreDtoToJson(PhonemeScoreDto instance) =>
    <String, dynamic>{
      'phoneme': instance.phoneme,
      'expectedPhoneme': instance.expectedPhoneme,
      'recognizedPhoneme': instance.recognizedPhoneme,
      'errorType': instance.errorType,
      'correctionHint': instance.correctionHint,
      'scoreLevel': instance.scoreLevel,
      'accuracyScore': instance.accuracyScore,
      'color': instance.color,
    };

SyllableScoreDto _$SyllableScoreDtoFromJson(Map<String, dynamic> json) =>
    SyllableScoreDto(
      syllable: json['syllable'] as String?,
      accuracyScore: json['accuracyScore'] as num?,
      scoreLevel: json['scoreLevel'] as String?,
      color: json['color'] as String?,
    );

Map<String, dynamic> _$SyllableScoreDtoToJson(SyllableScoreDto instance) =>
    <String, dynamic>{
      'syllable': instance.syllable,
      'scoreLevel': instance.scoreLevel,
      'color': instance.color,
      'accuracyScore': instance.accuracyScore,
    };

PronunciationRuleResponseDto _$PronunciationRuleResponseDtoFromJson(
  Map<String, dynamic> json,
) => PronunciationRuleResponseDto(
  id: (json['id'] as num?)?.toInt(),
  category: json['category'] as String?,
  titleVi: json['titleVi'] as String?,
  summaryVi: json['summaryVi'] as String?,
  orderIndex: (json['orderIndex'] as num?)?.toInt(),
);

Map<String, dynamic> _$PronunciationRuleResponseDtoToJson(
  PronunciationRuleResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'category': instance.category,
  'titleVi': instance.titleVi,
  'summaryVi': instance.summaryVi,
  'orderIndex': instance.orderIndex,
};

PronunciationRuleDetailResponseDto _$PronunciationRuleDetailResponseDtoFromJson(
  Map<String, dynamic> json,
) => PronunciationRuleDetailResponseDto(
  id: (json['id'] as num?)?.toInt(),
  category: json['category'] as String?,
  titleVi: json['titleVi'] as String?,
  summaryVi: json['summaryVi'] as String?,
  contentMarkdown: json['contentMarkdown'] as String?,
  examples: (json['examples'] as List<dynamic>?)
      ?.map(
        (e) => PronunciationRuleExampleDto.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  orderIndex: (json['orderIndex'] as num?)?.toInt(),
);

Map<String, dynamic> _$PronunciationRuleDetailResponseDtoToJson(
  PronunciationRuleDetailResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'category': instance.category,
  'titleVi': instance.titleVi,
  'summaryVi': instance.summaryVi,
  'contentMarkdown': instance.contentMarkdown,
  'examples': instance.examples,
  'orderIndex': instance.orderIndex,
};

PronunciationRuleExampleDto _$PronunciationRuleExampleDtoFromJson(
  Map<String, dynamic> json,
) => PronunciationRuleExampleDto(
  word: json['word'] as String?,
  ipa: json['ipa'] as String?,
  meaning: json['meaning'] as String?,
  audioUrl: json['audioUrl'] as String?,
);

Map<String, dynamic> _$PronunciationRuleExampleDtoToJson(
  PronunciationRuleExampleDto instance,
) => <String, dynamic>{
  'word': instance.word,
  'ipa': instance.ipa,
  'meaning': instance.meaning,
  'audioUrl': instance.audioUrl,
};

IpaPhonemeListEnvelopeDto _$IpaPhonemeListEnvelopeDtoFromJson(
  Map<String, dynamic> json,
) => IpaPhonemeListEnvelopeDto(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => IpaPhonemeResponseDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$IpaPhonemeListEnvelopeDtoToJson(
  IpaPhonemeListEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

IpaPhonemeDetailEnvelopeDto _$IpaPhonemeDetailEnvelopeDtoFromJson(
  Map<String, dynamic> json,
) => IpaPhonemeDetailEnvelopeDto(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : IpaPhonemeDetailResponseDto.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$IpaPhonemeDetailEnvelopeDtoToJson(
  IpaPhonemeDetailEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

BooleanMapEnvelopeDto _$BooleanMapEnvelopeDtoFromJson(
  Map<String, dynamic> json,
) => BooleanMapEnvelopeDto(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] as Map<String, dynamic>?,
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$BooleanMapEnvelopeDtoToJson(
  BooleanMapEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

IpaPracticeHistoryEnvelopeDto _$IpaPracticeHistoryEnvelopeDtoFromJson(
  Map<String, dynamic> json,
) => IpaPracticeHistoryEnvelopeDto(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : IpaPracticeHistoryPageDto.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$IpaPracticeHistoryEnvelopeDtoToJson(
  IpaPracticeHistoryEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

IpaPracticeHistoryDetailEnvelopeDto
_$IpaPracticeHistoryDetailEnvelopeDtoFromJson(Map<String, dynamic> json) =>
    IpaPracticeHistoryDetailEnvelopeDto(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : IpaPracticeHistoryDetailResponseDto.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
      timestamp: json['timestamp'] as String?,
    );

Map<String, dynamic> _$IpaPracticeHistoryDetailEnvelopeDtoToJson(
  IpaPracticeHistoryDetailEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

IpaBookmarksEnvelopeDto _$IpaBookmarksEnvelopeDtoFromJson(
  Map<String, dynamic> json,
) => IpaBookmarksEnvelopeDto(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) =>
            IpaPhonemeBookmarkResponseDto.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$IpaBookmarksEnvelopeDtoToJson(
  IpaBookmarksEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

IpaMasteryEnvelopeDto _$IpaMasteryEnvelopeDtoFromJson(
  Map<String, dynamic> json,
) => IpaMasteryEnvelopeDto(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : IpaMasterySummaryResponseDto.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$IpaMasteryEnvelopeDtoToJson(
  IpaMasteryEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

IpaMinimalPairsEnvelopeDto _$IpaMinimalPairsEnvelopeDtoFromJson(
  Map<String, dynamic> json,
) => IpaMinimalPairsEnvelopeDto(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => IpaMinimalPairResponseDto.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$IpaMinimalPairsEnvelopeDtoToJson(
  IpaMinimalPairsEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

IpaPracticeResultEnvelopeDto _$IpaPracticeResultEnvelopeDtoFromJson(
  Map<String, dynamic> json,
) => IpaPracticeResultEnvelopeDto(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : PronunciationResultResponseDto.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$IpaPracticeResultEnvelopeDtoToJson(
  IpaPracticeResultEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

PronunciationRulesEnvelopeDto _$PronunciationRulesEnvelopeDtoFromJson(
  Map<String, dynamic> json,
) => PronunciationRulesEnvelopeDto(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => PronunciationRuleResponseDto.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$PronunciationRulesEnvelopeDtoToJson(
  PronunciationRulesEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

PronunciationRuleDetailEnvelopeDto _$PronunciationRuleDetailEnvelopeDtoFromJson(
  Map<String, dynamic> json,
) => PronunciationRuleDetailEnvelopeDto(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : PronunciationRuleDetailResponseDto.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$PronunciationRuleDetailEnvelopeDtoToJson(
  PronunciationRuleDetailEnvelopeDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};
