// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attempt_detail_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttemptDetailResponseDto _$AttemptDetailResponseDtoFromJson(
        Map<String, dynamic> json) =>
    AttemptDetailResponseDto(
      attemptId: json['attemptId'] as String,
      targetText: json['targetText'] as String,
      status: json['status'] as String,
      createdAt: json['createdAt'] as String,
      exerciseId: json['exerciseId'] as String?,
      score: (json['score'] as num?)?.toInt(),
      classification: json['classification'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
      probabilities: json['probabilities'] == null
          ? null
          : ProbabilitiesResponseDto.fromJson(
              json['probabilities'] as Map<String, dynamic>),
      model: json['model'] == null
          ? null
          : AssessmentModelDto.fromJson(json['model'] as Map<String, dynamic>),
      failureCode: json['failureCode'] as String?,
      failureMessage: json['failureMessage'] as String?,
      failureRetryable: json['failureRetryable'] as bool?,
      completedAt: json['completedAt'] as String?,
    );

Map<String, dynamic> _$AttemptDetailResponseDtoToJson(
        AttemptDetailResponseDto instance) =>
    <String, dynamic>{
      'attemptId': instance.attemptId,
      'exerciseId': instance.exerciseId,
      'targetText': instance.targetText,
      'status': instance.status,
      'score': instance.score,
      'classification': instance.classification,
      'confidence': instance.confidence,
      'probabilities': instance.probabilities,
      'model': instance.model,
      'failureCode': instance.failureCode,
      'failureMessage': instance.failureMessage,
      'failureRetryable': instance.failureRetryable,
      'createdAt': instance.createdAt,
      'completedAt': instance.completedAt,
    };
