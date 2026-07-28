// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pronunciation_content_match_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ContentMatchResponseDto _$ContentMatchResponseDtoFromJson(
  Map<String, dynamic> json,
) => _ContentMatchResponseDto(
  version: json['version'] as String,
  status: json['status'] as String,
  recognizedText: json['recognizedText'] as String,
  normalizedTargetText: json['normalizedTargetText'] as String,
  normalizedRecognizedText: json['normalizedRecognizedText'] as String,
  asrConfidence: (json['asrConfidence'] as num).toDouble(),
  alignmentConfidence: (json['alignmentConfidence'] as num).toDouble(),
  wordErrorRate: (json['wordErrorRate'] as num).toDouble(),
  characterErrorRate: (json['characterErrorRate'] as num).toDouble(),
  targetWordCoverage: (json['targetWordCoverage'] as num).toDouble(),
  matchedWordRatio: (json['matchedWordRatio'] as num).toDouble(),
  missingWordRatio: (json['missingWordRatio'] as num).toDouble(),
  substitutionRatio: (json['substitutionRatio'] as num).toDouble(),
  extraWordRatio: (json['extraWordRatio'] as num).toDouble(),
  speechCoverage: (json['speechCoverage'] as num).toDouble(),
  wordOperations:
      (json['wordOperations'] as List<dynamic>?)
          ?.map(
            (e) => WordOperationResponseDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <WordOperationResponseDto>[],
  missingWords:
      (json['missingWords'] as List<dynamic>?)
          ?.map(
            (e) => MissingWordResponseDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <MissingWordResponseDto>[],
  substitutedWords:
      (json['substitutedWords'] as List<dynamic>?)
          ?.map(
            (e) =>
                SubstitutedWordResponseDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <SubstitutedWordResponseDto>[],
  extraWords:
      (json['extraWords'] as List<dynamic>?)
          ?.map((e) => ExtraWordResponseDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ExtraWordResponseDto>[],
);

Map<String, dynamic> _$ContentMatchResponseDtoToJson(
  _ContentMatchResponseDto instance,
) => <String, dynamic>{
  'version': instance.version,
  'status': instance.status,
  'recognizedText': instance.recognizedText,
  'normalizedTargetText': instance.normalizedTargetText,
  'normalizedRecognizedText': instance.normalizedRecognizedText,
  'asrConfidence': instance.asrConfidence,
  'alignmentConfidence': instance.alignmentConfidence,
  'wordErrorRate': instance.wordErrorRate,
  'characterErrorRate': instance.characterErrorRate,
  'targetWordCoverage': instance.targetWordCoverage,
  'matchedWordRatio': instance.matchedWordRatio,
  'missingWordRatio': instance.missingWordRatio,
  'substitutionRatio': instance.substitutionRatio,
  'extraWordRatio': instance.extraWordRatio,
  'speechCoverage': instance.speechCoverage,
  'wordOperations': instance.wordOperations,
  'missingWords': instance.missingWords,
  'substitutedWords': instance.substitutedWords,
  'extraWords': instance.extraWords,
};

_WordOperationResponseDto _$WordOperationResponseDtoFromJson(
  Map<String, dynamic> json,
) => _WordOperationResponseDto(
  kind: json['kind'] as String,
  targetIndex: (json['targetIndex'] as num?)?.toInt(),
  targetWord: json['targetWord'] as String?,
  recognizedIndex: (json['recognizedIndex'] as num?)?.toInt(),
  recognizedWord: json['recognizedWord'] as String?,
);

Map<String, dynamic> _$WordOperationResponseDtoToJson(
  _WordOperationResponseDto instance,
) => <String, dynamic>{
  'kind': instance.kind,
  'targetIndex': instance.targetIndex,
  'targetWord': instance.targetWord,
  'recognizedIndex': instance.recognizedIndex,
  'recognizedWord': instance.recognizedWord,
};

_MissingWordResponseDto _$MissingWordResponseDtoFromJson(
  Map<String, dynamic> json,
) => _MissingWordResponseDto(
  targetIndex: (json['targetIndex'] as num).toInt(),
  word: json['word'] as String,
);

Map<String, dynamic> _$MissingWordResponseDtoToJson(
  _MissingWordResponseDto instance,
) => <String, dynamic>{
  'targetIndex': instance.targetIndex,
  'word': instance.word,
};

_SubstitutedWordResponseDto _$SubstitutedWordResponseDtoFromJson(
  Map<String, dynamic> json,
) => _SubstitutedWordResponseDto(
  targetIndex: (json['targetIndex'] as num).toInt(),
  targetWord: json['targetWord'] as String,
  recognizedIndex: (json['recognizedIndex'] as num).toInt(),
  recognizedWord: json['recognizedWord'] as String,
);

Map<String, dynamic> _$SubstitutedWordResponseDtoToJson(
  _SubstitutedWordResponseDto instance,
) => <String, dynamic>{
  'targetIndex': instance.targetIndex,
  'targetWord': instance.targetWord,
  'recognizedIndex': instance.recognizedIndex,
  'recognizedWord': instance.recognizedWord,
};

_ExtraWordResponseDto _$ExtraWordResponseDtoFromJson(
  Map<String, dynamic> json,
) => _ExtraWordResponseDto(
  recognizedIndex: (json['recognizedIndex'] as num).toInt(),
  word: json['word'] as String,
);

Map<String, dynamic> _$ExtraWordResponseDtoToJson(
  _ExtraWordResponseDto instance,
) => <String, dynamic>{
  'recognizedIndex': instance.recognizedIndex,
  'word': instance.word,
};
