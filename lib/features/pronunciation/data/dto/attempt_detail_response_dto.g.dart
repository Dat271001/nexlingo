// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attempt_detail_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttemptDetailResponseDto _$AttemptDetailResponseDtoFromJson(
  Map<String, dynamic> json,
) => _AttemptDetailResponseDto(
  attemptId: json['attemptId'] as String,
  targetText: json['targetText'] as String,
  status: json['status'] as String,
  createdAt: json['createdAt'] as String,
  practiceMode: json['practiceMode'] as String? ?? 'SENTENCE',
  dialogue: json['dialogue'] == null
      ? null
      : DialogueContextDto.fromJson(json['dialogue'] as Map<String, dynamic>),
  dialogueTurn: json['dialogueTurn'] == null
      ? null
      : DialogueTurnContextDto.fromJson(
          json['dialogueTurn'] as Map<String, dynamic>,
        ),
  exerciseId: json['exerciseId'] as String?,
  score: (json['score'] as num?)?.toInt(),
  classification: json['classification'] as String?,
  confidence: (json['confidence'] as num?)?.toDouble(),
  probabilities: json['probabilities'] == null
      ? null
      : ProbabilitiesResponseDto.fromJson(
          json['probabilities'] as Map<String, dynamic>,
        ),
  model: json['model'] == null
      ? null
      : AssessmentModelDto.fromJson(json['model'] as Map<String, dynamic>),
  contentMatch: json['contentMatch'] == null
      ? null
      : ContentMatchResponseDto.fromJson(
          json['contentMatch'] as Map<String, dynamic>,
        ),
  audioQuality: json['audioQuality'] == null
      ? null
      : AudioQualityResponseDto.fromJson(
          json['audioQuality'] as Map<String, dynamic>,
        ),
  rawPronunciationScore: (json['rawPronunciationScore'] as num?)?.toInt(),
  rawPronunciationClassification:
      json['rawPronunciationClassification'] as String?,
  rawPronunciationConfidence: (json['rawPronunciationConfidence'] as num?)
      ?.toDouble(),
  rawPronunciationProbabilities: json['rawPronunciationProbabilities'] == null
      ? null
      : ProbabilitiesResponseDto.fromJson(
          json['rawPronunciationProbabilities'] as Map<String, dynamic>,
        ),
  finalScore: (json['finalScore'] as num?)?.toInt(),
  finalClassification: json['finalClassification'] as String?,
  scoreValid: json['scoreValid'] as bool?,
  scoreStatus: json['scoreStatus'] as String?,
  detailedFeedbackAvailable: json['detailedFeedbackAvailable'] as bool?,
  detailedFeedbackVersion: json['detailedFeedbackVersion'] as String?,
  detailedStatusThresholdVersion:
      json['detailedStatusThresholdVersion'] as String?,
  detailedFeedbackError: json['detailedFeedbackError'] == null
      ? null
      : DetailedFeedbackErrorResponseDto.fromJson(
          json['detailedFeedbackError'] as Map<String, dynamic>,
        ),
  alignment: json['alignment'] == null
      ? null
      : AlignmentResponseDto.fromJson(
          json['alignment'] as Map<String, dynamic>,
        ),
  phonemeAssessment: json['phonemeAssessment'] == null
      ? null
      : PhonemeAssessmentResponseDto.fromJson(
          json['phonemeAssessment'] as Map<String, dynamic>,
        ),
  words:
      (json['words'] as List<dynamic>?)
          ?.map(
            (e) => WordFeedbackResponseDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <WordFeedbackResponseDto>[],
  failureCode: json['failureCode'] as String?,
  failureMessage: json['failureMessage'] as String?,
  failureRetryable: json['failureRetryable'] as bool?,
  completedAt: json['completedAt'] as String?,
);

Map<String, dynamic> _$AttemptDetailResponseDtoToJson(
  _AttemptDetailResponseDto instance,
) => <String, dynamic>{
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
  'probabilities': instance.probabilities,
  'model': instance.model,
  'contentMatch': instance.contentMatch,
  'audioQuality': instance.audioQuality,
  'rawPronunciationScore': instance.rawPronunciationScore,
  'rawPronunciationClassification': instance.rawPronunciationClassification,
  'rawPronunciationConfidence': instance.rawPronunciationConfidence,
  'rawPronunciationProbabilities': instance.rawPronunciationProbabilities,
  'finalScore': instance.finalScore,
  'finalClassification': instance.finalClassification,
  'scoreValid': instance.scoreValid,
  'scoreStatus': instance.scoreStatus,
  'detailedFeedbackAvailable': instance.detailedFeedbackAvailable,
  'detailedFeedbackVersion': instance.detailedFeedbackVersion,
  'detailedStatusThresholdVersion': instance.detailedStatusThresholdVersion,
  'detailedFeedbackError': instance.detailedFeedbackError,
  'alignment': instance.alignment,
  'phonemeAssessment': instance.phonemeAssessment,
  'words': instance.words,
  'failureCode': instance.failureCode,
  'failureMessage': instance.failureMessage,
  'failureRetryable': instance.failureRetryable,
  'completedAt': instance.completedAt,
};
