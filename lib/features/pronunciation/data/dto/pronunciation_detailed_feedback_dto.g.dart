// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pronunciation_detailed_feedback_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DetailedFeedbackErrorResponseDto _$DetailedFeedbackErrorResponseDtoFromJson(
  Map<String, dynamic> json,
) => _DetailedFeedbackErrorResponseDto(
  code: json['code'] as String,
  message: json['message'] as String,
);

Map<String, dynamic> _$DetailedFeedbackErrorResponseDtoToJson(
  _DetailedFeedbackErrorResponseDto instance,
) => <String, dynamic>{'code': instance.code, 'message': instance.message};

_AlignmentResponseDto _$AlignmentResponseDtoFromJson(
  Map<String, dynamic> json,
) => _AlignmentResponseDto(
  status: json['status'] as String,
  confidence: (json['confidence'] as num?)?.toDouble(),
  modelName: json['modelName'] as String?,
  modelVersion: json['modelVersion'] as String?,
);

Map<String, dynamic> _$AlignmentResponseDtoToJson(
  _AlignmentResponseDto instance,
) => <String, dynamic>{
  'status': instance.status,
  'confidence': instance.confidence,
  'modelName': instance.modelName,
  'modelVersion': instance.modelVersion,
};

_PhonemeAssessmentResponseDto _$PhonemeAssessmentResponseDtoFromJson(
  Map<String, dynamic> json,
) => _PhonemeAssessmentResponseDto(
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
  _PhonemeAssessmentResponseDto instance,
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

_WordFeedbackResponseDto _$WordFeedbackResponseDtoFromJson(
  Map<String, dynamic> json,
) => _WordFeedbackResponseDto(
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
      const <PhonemeResponseDto>[],
  displaySegments:
      (json['displaySegments'] as List<dynamic>?)
          ?.map(
            (e) =>
                DisplaySegmentResponseDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <DisplaySegmentResponseDto>[],
);

Map<String, dynamic> _$WordFeedbackResponseDtoToJson(
  _WordFeedbackResponseDto instance,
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

_PhonemeResponseDto _$PhonemeResponseDtoFromJson(Map<String, dynamic> json) =>
    _PhonemeResponseDto(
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

Map<String, dynamic> _$PhonemeResponseDtoToJson(_PhonemeResponseDto instance) =>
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

_DisplaySegmentResponseDto _$DisplaySegmentResponseDtoFromJson(
  Map<String, dynamic> json,
) => _DisplaySegmentResponseDto(
  text: json['text'] as String?,
  startChar: (json['startChar'] as num?)?.toInt(),
  endChar: (json['endChar'] as num?)?.toInt(),
  score: (json['score'] as num?)?.toInt(),
  status: json['status'] as String?,
  phonemeIndexes:
      (json['phonemeIndexes'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
);

Map<String, dynamic> _$DisplaySegmentResponseDtoToJson(
  _DisplaySegmentResponseDto instance,
) => <String, dynamic>{
  'text': instance.text,
  'startChar': instance.startChar,
  'endChar': instance.endChar,
  'score': instance.score,
  'status': instance.status,
  'phonemeIndexes': instance.phonemeIndexes,
};
