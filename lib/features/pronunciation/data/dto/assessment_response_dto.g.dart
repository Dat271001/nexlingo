// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assessment_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AssessmentResponseDto _$AssessmentResponseDtoFromJson(
  Map<String, dynamic> json,
) => _AssessmentResponseDto(
  attemptId: json['attemptId'] as String,
  targetText: json['targetText'] as String,
  model: AssessmentModelDto.fromJson(json['model'] as Map<String, dynamic>),
  createdAt: json['createdAt'] as String,
  score: (json['score'] as num?)?.toInt(),
  classification: json['classification'] as String?,
  confidence: (json['confidence'] as num?)?.toDouble(),
  probabilities: json['probabilities'] == null
      ? null
      : ProbabilitiesResponseDto.fromJson(
          json['probabilities'] as Map<String, dynamic>,
        ),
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
  practiceContext: json['practiceContext'] == null
      ? null
      : PracticeContextDto.fromJson(
          json['practiceContext'] as Map<String, dynamic>,
        ),
  words:
      (json['words'] as List<dynamic>?)
          ?.map(
            (e) => WordFeedbackResponseDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <WordFeedbackResponseDto>[],
);

Map<String, dynamic> _$AssessmentResponseDtoToJson(
  _AssessmentResponseDto instance,
) => <String, dynamic>{
  'attemptId': instance.attemptId,
  'targetText': instance.targetText,
  'model': instance.model,
  'createdAt': instance.createdAt,
  'score': instance.score,
  'classification': instance.classification,
  'confidence': instance.confidence,
  'probabilities': instance.probabilities,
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
  'practiceContext': instance.practiceContext,
  'words': instance.words,
};
