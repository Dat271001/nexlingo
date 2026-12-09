// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'adaptive_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdaptiveEnvelopeDto<T> _$AdaptiveEnvelopeDtoFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => $checkedCreate('AdaptiveEnvelopeDto', json, ($checkedConvert) {
  final val = AdaptiveEnvelopeDto<T>(
    success: $checkedConvert('success', (v) => v as bool?),
    data: $checkedConvert(
      'data',
      (v) => _$nullableGenericFromJson(v, fromJsonT),
    ),
  );
  return val;
});

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) => input == null ? null : fromJson(input);

TodayPlanDto _$TodayPlanDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TodayPlanDto', json, ($checkedConvert) {
      final val = TodayPlanDto(
        date: $checkedConvert('date', (v) => v as String?),
        timezone: $checkedConvert('timezone', (v) => v as String?),
        revision: $checkedConvert('revision', (v) => (v as num?)?.toInt()),
        generatedAt: $checkedConvert('generatedAt', (v) => v as String?),
        expiresAt: $checkedConvert('expiresAt', (v) => v as String?),
        profileVersion: $checkedConvert(
          'profileVersion',
          (v) => (v as num?)?.toInt(),
        ),
        rulesVersion: $checkedConvert('rulesVersion', (v) => v as String?),
        budgetMinutes: $checkedConvert(
          'budgetMinutes',
          (v) => (v as num?)?.toInt(),
        ),
        estimatedMinutes: $checkedConvert(
          'estimatedMinutes',
          (v) => (v as num?)?.toInt(),
        ),
        completedMinutes: $checkedConvert(
          'completedMinutes',
          (v) => (v as num?)?.toInt(),
        ),
        progressPercent: $checkedConvert(
          'progressPercent',
          (v) => (v as num?)?.toDouble(),
        ),
        isCompleted: $checkedConvert('isCompleted', (v) => v as bool?),
        nextRecommendationId: $checkedConvert(
          'nextRecommendationId',
          (v) => v as String?,
        ),
        emptyReason: $checkedConvert('emptyReason', (v) => v as String?),
        activities: $checkedConvert(
          'activities',
          (v) => (v as List<dynamic>?)
              ?.map(
                (e) => TodayPlanActivityDto.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

TodayPlanActivityDto _$TodayPlanActivityDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TodayPlanActivityDto', json, ($checkedConvert) {
  final val = TodayPlanActivityDto(
    recommendationId: $checkedConvert('recommendationId', (v) => v as String?),
    type: $checkedConvert('type', (v) => v as String?),
    title: $checkedConvert('title', (v) => v as String?),
    description: $checkedConvert('description', (v) => v as String?),
    skill: $checkedConvert('skill', (v) => v as String?),
    estimatedMinutes: $checkedConvert(
      'estimatedMinutes',
      (v) => (v as num?)?.toInt(),
    ),
    target: $checkedConvert('target', (v) => v),
    navigation: $checkedConvert('navigation', (v) => v),
    reasonCode: $checkedConvert('reasonCode', (v) => v),
    reasonParams: $checkedConvert('reasonParams', (v) => v),
    priority: $checkedConvert('priority', (v) => v as String?),
    status: $checkedConvert('status', (v) => v as String?),
    completedUnits: $checkedConvert(
      'completedUnits',
      (v) => (v as num?)?.toInt(),
    ),
    totalUnits: $checkedConvert('totalUnits', (v) => (v as num?)?.toInt()),
    progressPercent: $checkedConvert(
      'progressPercent',
      (v) => (v as num?)?.toDouble(),
    ),
    isCompleted: $checkedConvert('isCompleted', (v) => v as bool?),
    completedAt: $checkedConvert('completedAt', (v) => v as String?),
  );
  return val;
});

LearnerProfileDto _$LearnerProfileDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LearnerProfileDto', json, ($checkedConvert) {
      final val = LearnerProfileDto(
        cefr: $checkedConvert('cefr', (v) => v as String?),
        cefrSource: $checkedConvert('cefrSource', (v) => v as String?),
        cefrAssessedAt: $checkedConvert('cefrAssessedAt', (v) => v as String?),
        overallMastery: $checkedConvert(
          'overallMastery',
          (v) => (v as num?)?.toDouble(),
        ),
        profileVersion: $checkedConvert(
          'profileVersion',
          (v) => (v as num?)?.toInt(),
        ),
        totalActivities: $checkedConvert(
          'totalActivities',
          (v) => (v as num?)?.toInt(),
        ),
        skills: $checkedConvert(
          'skills',
          (v) => (v as List<dynamic>?)
              ?.map((e) => LearnerSkillDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

LearnerSkillDto _$LearnerSkillDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LearnerSkillDto', json, ($checkedConvert) {
  final val = LearnerSkillDto(
    skill: $checkedConvert('skill', (v) => v as String?),
    cefrLevel: $checkedConvert('cefrLevel', (v) => v as String?),
    source: $checkedConvert('source', (v) => v as String?),
    mastery: $checkedConvert('mastery', (v) => (v as num?)?.toDouble()),
    recentScore: $checkedConvert('recentScore', (v) => (v as num?)?.toDouble()),
    confidence: $checkedConvert('confidence', (v) => (v as num?)?.toDouble()),
    trend: $checkedConvert('trend', (v) => v as String?),
    evidenceCount: $checkedConvert(
      'evidenceCount',
      (v) => (v as num?)?.toInt(),
    ),
    lastPracticedAt: $checkedConvert('lastPracticedAt', (v) => v as String?),
  );
  return val;
});
