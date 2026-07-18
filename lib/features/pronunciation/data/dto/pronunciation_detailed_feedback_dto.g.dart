// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pronunciation_detailed_feedback_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DetailedFeedbackErrorResponseDto _$DetailedFeedbackErrorResponseDtoFromJson(
  Map<String, dynamic> json,
) => DetailedFeedbackErrorResponseDto(
  code: json['code'] as String,
  message: json['message'] as String,
);

Map<String, dynamic> _$DetailedFeedbackErrorResponseDtoToJson(
  DetailedFeedbackErrorResponseDto instance,
) => <String, dynamic>{'code': instance.code, 'message': instance.message};

AlignmentResponseDto _$AlignmentResponseDtoFromJson(
  Map<String, dynamic> json,
) => AlignmentResponseDto(
  status: json['status'] as String,
  confidence: (json['confidence'] as num?)?.toDouble(),
  modelName: json['modelName'] as String?,
  modelVersion: json['modelVersion'] as String?,
);

Map<String, dynamic> _$AlignmentResponseDtoToJson(
  AlignmentResponseDto instance,
) => <String, dynamic>{
  'status': instance.status,
  'confidence': instance.confidence,
  'modelName': instance.modelName,
  'modelVersion': instance.modelVersion,
};

PhonemeAssessmentResponseDto _$PhonemeAssessmentResponseDtoFromJson(
  Map<String, dynamic> json,
) => PhonemeAssessmentResponseDto(
  available: json['available'] as bool?,
  method: json['method'] as String?,
  reason: json['reason'] as String?,
  phonemeModelVersion: json['phonemeModelVersion'] as String?,
  alignmentVersion: json['alignmentVersion'] as String?,
  lexiconVersion: json['lexiconVersion'] as String?,
  calibrationVersion: json['calibrationVersion'] as String?,
  phoneInventoryVersion: json['phoneInventoryVersion'] as String?,
);

Map<String, dynamic> _$PhonemeAssessmentResponseDtoToJson(
  PhonemeAssessmentResponseDto instance,
) => <String, dynamic>{
  'available': instance.available,
  'method': instance.method,
  'reason': instance.reason,
  'phonemeModelVersion': instance.phonemeModelVersion,
  'alignmentVersion': instance.alignmentVersion,
  'lexiconVersion': instance.lexiconVersion,
  'calibrationVersion': instance.calibrationVersion,
  'phoneInventoryVersion': instance.phoneInventoryVersion,
};

WordFeedbackResponseDto _$WordFeedbackResponseDtoFromJson(
  Map<String, dynamic> json,
) => WordFeedbackResponseDto(
  index: (json['index'] as num?)?.toInt(),
  text: json['text'] as String?,
  startMs: (json['startMs'] as num?)?.toInt(),
  endMs: (json['endMs'] as num?)?.toInt(),
  score: (json['score'] as num?)?.toInt(),
  status: json['status'] as String?,
  alignmentConfidence: (json['alignmentConfidence'] as num?)?.toDouble(),
  phonemes:
      (json['phonemes'] as List<dynamic>?)
          ?.map((e) => PhonemeResponseDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  displaySegments:
      (json['displaySegments'] as List<dynamic>?)
          ?.map(
            (e) =>
                DisplaySegmentResponseDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      [],
);

Map<String, dynamic> _$WordFeedbackResponseDtoToJson(
  WordFeedbackResponseDto instance,
) => <String, dynamic>{
  'index': instance.index,
  'text': instance.text,
  'startMs': instance.startMs,
  'endMs': instance.endMs,
  'score': instance.score,
  'status': instance.status,
  'alignmentConfidence': instance.alignmentConfidence,
  'phonemes': instance.phonemes,
  'displaySegments': instance.displaySegments,
};

PhonemeResponseDto _$PhonemeResponseDtoFromJson(Map<String, dynamic> json) =>
    PhonemeResponseDto(
      index: (json['index'] as num?)?.toInt(),
      symbol: json['symbol'] as String?,
      startMs: (json['startMs'] as num?)?.toInt(),
      endMs: (json['endMs'] as num?)?.toInt(),
      score: (json['score'] as num?)?.toInt(),
      status: json['status'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
      rawScore: (json['rawScore'] as num?)?.toDouble(),
      alignmentConfidence: (json['alignmentConfidence'] as num?)?.toDouble(),
      likelyPronouncedAs: json['likelyPronouncedAs'] as String?,
    );

Map<String, dynamic> _$PhonemeResponseDtoToJson(PhonemeResponseDto instance) =>
    <String, dynamic>{
      'index': instance.index,
      'symbol': instance.symbol,
      'startMs': instance.startMs,
      'endMs': instance.endMs,
      'score': instance.score,
      'status': instance.status,
      'confidence': instance.confidence,
      'rawScore': instance.rawScore,
      'alignmentConfidence': instance.alignmentConfidence,
      'likelyPronouncedAs': instance.likelyPronouncedAs,
    };

DisplaySegmentResponseDto _$DisplaySegmentResponseDtoFromJson(
  Map<String, dynamic> json,
) => DisplaySegmentResponseDto(
  text: json['text'] as String?,
  startChar: (json['startChar'] as num?)?.toInt(),
  endChar: (json['endChar'] as num?)?.toInt(),
  score: (json['score'] as num?)?.toInt(),
  status: json['status'] as String?,
  phonemeIndexes:
      (json['phonemeIndexes'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      [],
);

Map<String, dynamic> _$DisplaySegmentResponseDtoToJson(
  DisplaySegmentResponseDto instance,
) => <String, dynamic>{
  'text': instance.text,
  'startChar': instance.startChar,
  'endChar': instance.endChar,
  'score': instance.score,
  'status': instance.status,
  'phonemeIndexes': instance.phonemeIndexes,
};
