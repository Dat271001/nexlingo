import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import '../domain/learning_progress.dart';

String progressNumber(BuildContext context, num value) => NumberFormat(
  '0.##',
  Localizations.localeOf(context).toLanguageTag(),
).format(value);
String progressDate(BuildContext context, DateTime date) => DateFormat.yMMMd(
  Localizations.localeOf(context).toLanguageTag(),
).format(date);
double? progressScore(double? value) =>
    value != null && value.isFinite && value >= 0 && value <= 100
    ? value
    : null;

String progressSkillName(BuildContext context, LearnerSkillType skill) {
  final l = context.l10n;
  return switch (skill) {
    LearnerSkillType.vocabulary => l.goalSurveyFocusSkillVocabulary,
    LearnerSkillType.pronunciation => l.goalSurveyFocusSkillPronunciation,
    LearnerSkillType.speaking => l.goalSurveyFocusSkillSpeaking,
    LearnerSkillType.reading => l.goalSurveyFocusSkillReading,
    LearnerSkillType.listening => l.goalSurveyFocusSkillListening,
    LearnerSkillType.grammar => l.goalSurveyFocusSkillGrammar,
    LearnerSkillType.writing => l.goalSurveyFocusSkillWriting,
    LearnerSkillType.unknown => l.progressSkillDetail,
  };
}

String progressMilestoneName(
  BuildContext context,
  LearningMilestone milestone,
) {
  final l = context.l10n;
  final value = milestone.target ?? double.tryParse(milestone.key);
  final count = value == null ? null : progressNumber(context, value);
  switch (milestone.type) {
    case 'STREAK':
      return count == null
          ? l.roadmapMilestone
          : l.progressStreakMilestone(count);
    case 'ACTIVITY_COUNT':
      return count == null
          ? l.roadmapMilestone
          : l.progressActivityMilestone(count);
    case 'ROADMAP_MODULE':
      return l.progressModuleMilestone;
    case 'ROADMAP_WEEK':
      return l.progressWeekMilestone;
    case 'ROADMAP':
      return l.progressRoadmapMilestone;
    case 'SKILL_MASTERY':
      final parts = milestone.key.split(':');
      final skill = switch (parts.first) {
        'VOCABULARY' => LearnerSkillType.vocabulary,
        'PRONUNCIATION' => LearnerSkillType.pronunciation,
        'SPEAKING' => LearnerSkillType.speaking,
        'READING' => LearnerSkillType.reading,
        'LISTENING' => LearnerSkillType.listening,
        'GRAMMAR' => LearnerSkillType.grammar,
        'WRITING' => LearnerSkillType.writing,
        'COMMUNICATION' => LearnerSkillType.speaking,
        _ => LearnerSkillType.unknown,
      };
      final target =
          milestone.target ??
          (parts.length == 2 ? double.tryParse(parts.last) : null);
      if (skill != LearnerSkillType.unknown && target != null) {
        return l.progressSkillMilestone(
          progressSkillName(context, skill),
          progressNumber(context, target),
        );
      }
  }
  return l.roadmapMilestone;
}
