import 'package:json_annotation/json_annotation.dart';

part 'adaptive_dtos.g.dart';

@JsonSerializable(
  checked: true,
  genericArgumentFactories: true,
  createToJson: false,
)
final class AdaptiveEnvelopeDto<T> {
  const AdaptiveEnvelopeDto({this.success, this.data});
  final bool? success;
  final T? data;
  factory AdaptiveEnvelopeDto.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) => _$AdaptiveEnvelopeDtoFromJson(json, fromJsonT);
}

@JsonSerializable(checked: true, createToJson: false)
final class TodayPlanDto {
  const TodayPlanDto({
    this.date,
    this.timezone,
    this.revision,
    this.generatedAt,
    this.expiresAt,
    this.profileVersion,
    this.rulesVersion,
    this.budgetMinutes,
    this.estimatedMinutes,
    this.completedMinutes,
    this.progressPercent,
    this.isCompleted,
    this.nextRecommendationId,
    this.emptyReason,
    this.activities,
  });
  final String? date,
      timezone,
      generatedAt,
      expiresAt,
      rulesVersion,
      nextRecommendationId,
      emptyReason;
  final int? revision,
      profileVersion,
      budgetMinutes,
      estimatedMinutes,
      completedMinutes;
  final double? progressPercent;
  final bool? isCompleted;
  final List<TodayPlanActivityDto>? activities;
  factory TodayPlanDto.fromJson(Map<String, dynamic> json) =>
      _$TodayPlanDtoFromJson(json);
}

@JsonSerializable(checked: true, createToJson: false)
final class TodayPlanActivityDto {
  const TodayPlanActivityDto({
    this.recommendationId,
    this.type,
    this.title,
    this.description,
    this.skill,
    this.estimatedMinutes,
    this.target,
    this.navigation,
    this.reasonCode,
    this.reasonParams,
    this.priority,
    this.status,
    this.completedUnits,
    this.totalUnits,
    this.progressPercent,
    this.isCompleted,
    this.completedAt,
  });
  final String? recommendationId,
      type,
      title,
      description,
      skill,
      priority,
      status,
      completedAt;
  final int? estimatedMinutes, completedUnits, totalUnits;
  // JSON-like payloads are interpreted only by the data mapper.
  final Object? target, navigation, reasonParams, reasonCode;
  final double? progressPercent;
  final bool? isCompleted;
  factory TodayPlanActivityDto.fromJson(Map<String, dynamic> json) =>
      _$TodayPlanActivityDtoFromJson(json);
}

@JsonSerializable(checked: true, createToJson: false)
final class LearnerProfileDto {
  const LearnerProfileDto({
    this.cefr,
    this.cefrSource,
    this.cefrAssessedAt,
    this.overallMastery,
    this.profileVersion,
    this.totalActivities,
    this.skills,
  });
  final String? cefr, cefrSource, cefrAssessedAt;
  final double? overallMastery;
  final int? profileVersion, totalActivities;
  final List<LearnerSkillDto>? skills;
  factory LearnerProfileDto.fromJson(Map<String, dynamic> json) =>
      _$LearnerProfileDtoFromJson(json);
}

@JsonSerializable(checked: true, createToJson: false)
final class LearnerSkillDto {
  const LearnerSkillDto({
    this.skill,
    this.cefrLevel,
    this.source,
    this.mastery,
    this.recentScore,
    this.confidence,
    this.trend,
    this.evidenceCount,
    this.lastPracticedAt,
  });
  final String? skill, cefrLevel, source, trend, lastPracticedAt;
  final double? mastery, recentScore, confidence;
  final int? evidenceCount;
  factory LearnerSkillDto.fromJson(Map<String, dynamic> json) =>
      _$LearnerSkillDtoFromJson(json);
}
