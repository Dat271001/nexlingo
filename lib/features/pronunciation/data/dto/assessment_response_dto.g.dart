// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assessment_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AssessmentResponseDto _$AssessmentResponseDtoFromJson(
        Map<String, dynamic> json) =>
    AssessmentResponseDto(
      attemptId: json['attemptId'] as String,
      targetText: json['targetText'] as String,
      score: (json['score'] as num).toInt(),
      classification: json['classification'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      probabilities: ProbabilitiesResponseDto.fromJson(
          json['probabilities'] as Map<String, dynamic>),
      model: AssessmentModelDto.fromJson(json['model'] as Map<String, dynamic>),
      createdAt: json['createdAt'] as String,
    );

Map<String, dynamic> _$AssessmentResponseDtoToJson(
        AssessmentResponseDto instance) =>
    <String, dynamic>{
      'attemptId': instance.attemptId,
      'targetText': instance.targetText,
      'score': instance.score,
      'classification': instance.classification,
      'confidence': instance.confidence,
      'probabilities': instance.probabilities,
      'model': instance.model,
      'createdAt': instance.createdAt,
    };
