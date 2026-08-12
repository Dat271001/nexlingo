// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attempt_list_item_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttemptListItemDto _$AttemptListItemDtoFromJson(Map<String, dynamic> json) =>
    _AttemptListItemDto(
      attemptId: json['attemptId'] as String,
      targetText: json['targetText'] as String,
      status: json['status'] as String,
      createdAt: json['createdAt'] as String,
      practiceMode: json['practiceMode'] as String? ?? 'SENTENCE',
      dialogue: json['dialogue'] == null
          ? null
          : DialogueContextDto.fromJson(
              json['dialogue'] as Map<String, dynamic>,
            ),
      dialogueTurn: json['dialogueTurn'] == null
          ? null
          : DialogueTurnContextDto.fromJson(
              json['dialogueTurn'] as Map<String, dynamic>,
            ),
      exerciseId: json['exerciseId'] as String?,
      score: (json['score'] as num?)?.toInt(),
      classification: json['classification'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
      modelVersion: json['modelVersion'] as String?,
      contentMatchStatus: json['contentMatchStatus'] as String?,
      audioQualityStatus: json['audioQualityStatus'] as String?,
      scoreStatus: json['scoreStatus'] as String?,
      scoreValid: json['scoreValid'] as bool?,
      finalScore: (json['finalScore'] as num?)?.toInt(),
      detailedFeedbackAvailable: json['detailedFeedbackAvailable'] as bool?,
      detailedFeedbackVersion: json['detailedFeedbackVersion'] as String?,
      failureCode: json['failureCode'] as String?,
      completedAt: json['completedAt'] as String?,
    );

Map<String, dynamic> _$AttemptListItemDtoToJson(_AttemptListItemDto instance) =>
    <String, dynamic>{
      'attemptId': instance.attemptId,
      'targetText': instance.targetText,
      'status': instance.status,
      'createdAt': instance.createdAt,
      'practiceMode': instance.practiceMode,
      'dialogue': instance.dialogue,
      'dialogueTurn': instance.dialogueTurn,
      'exerciseId': instance.exerciseId,
      'score': instance.score,
      'classification': instance.classification,
      'confidence': instance.confidence,
      'modelVersion': instance.modelVersion,
      'contentMatchStatus': instance.contentMatchStatus,
      'audioQualityStatus': instance.audioQualityStatus,
      'scoreStatus': instance.scoreStatus,
      'scoreValid': instance.scoreValid,
      'finalScore': instance.finalScore,
      'detailedFeedbackAvailable': instance.detailedFeedbackAvailable,
      'detailedFeedbackVersion': instance.detailedFeedbackVersion,
      'failureCode': instance.failureCode,
      'completedAt': instance.completedAt,
    };
