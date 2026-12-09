import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';

import '../../adaptive_learning/domain/entities/today_plan.dart';

String planDate(BuildContext context, DateTime date) => DateFormat.MMMMEEEEd(
  Localizations.localeOf(context).toLanguageTag(),
).format(date);

double? planPercent(double? value) =>
    value != null && value.isFinite ? value.clamp(0, 100).toDouble() : null;

String? planMinutesLabel(BuildContext context, TodayPlan? plan) {
  final l = context.l10n;
  return switch ((plan?.completedMinutes, plan?.budgetMinutes)) {
    (final done?, final budget?) when budget > 0 => l.todayPlanMinutesProgress(
      done,
      budget,
    ),
    (final done?, _) => l.todayPlanMinutesDone(done),
    (_, final budget?) => l.todayPlanBudget(budget),
    _ =>
      plan?.estimatedMinutes == null
          ? null
          : l.todayPlanEstimate(plan!.estimatedMinutes!),
  };
}

String planSkillLabel(BuildContext context, LearnerSkillType skill) {
  final l = context.l10n;
  return switch (skill) {
    LearnerSkillType.vocabulary => l.todayPlanSkillVocabulary,
    LearnerSkillType.grammar => l.todayPlanSkillGrammar,
    LearnerSkillType.pronunciation => l.todayPlanSkillPronunciation,
    LearnerSkillType.speaking => l.todayPlanSkillCommunication,
    LearnerSkillType.listening => l.todayPlanSkillListening,
    LearnerSkillType.reading => l.todayPlanSkillReading,
    LearnerSkillType.writing => l.todayPlanSkillWriting,
    LearnerSkillType.unknown => l.todayPlanSkillUnknown,
  };
}

/// Kept for older feature-local callers; Today Plan UI uses the backend skill.
String planCategory(BuildContext context, PlanActivityType type) =>
    planSkillLabel(context, switch (type) {
      PlanActivityType.vocabularyReview ||
      PlanActivityType.vocabularyTopic => LearnerSkillType.vocabulary,
      PlanActivityType.pronunciation => LearnerSkillType.pronunciation,
      PlanActivityType.speaking => LearnerSkillType.speaking,
      PlanActivityType.skillExercise ||
      PlanActivityType.roadmapModule ||
      PlanActivityType.assignment ||
      PlanActivityType.unknown => LearnerSkillType.unknown,
    });

String planTitle(BuildContext context, TodayPlanActivity activity) {
  final title = activity.title?.trim();
  return title == null || title.isEmpty
      ? planSkillLabel(context, activity.skill)
      : title;
}

String planReason(BuildContext context, PlanReason reason) => switch (reason) {
  PlanReason.srsDue => context.l10n.todayPlanReasonSrs,
  PlanReason.roadmapNext => context.l10n.todayPlanReasonRoadmap,
  PlanReason.weakPhoneme => context.l10n.todayPlanReasonPhoneme,
  PlanReason.weakSkill => context.l10n.todayPlanReasonSkill,
  PlanReason.goalFocus => context.l10n.todayPlanReasonGoal,
  PlanReason.assignmentOverdue => context.l10n.todayPlanReasonOverdue,
  PlanReason.assignmentDue => context.l10n.todayPlanReasonDue,
  PlanReason.courseSyllabus => context.l10n.todayPlanReasonCourse,
  PlanReason.keepStreak => context.l10n.todayPlanReasonStreak,
  PlanReason.skillRefresh => context.l10n.todayPlanReasonRefresh,
  PlanReason.unknown => context.l10n.todayPlanReasonDefault,
};

String planExplanation(BuildContext context, TodayPlanActivity activity) {
  final description = activity.description?.trim();
  if (description != null && description.isNotEmpty) return description;
  final l = context.l10n;
  return switch (activity.skill) {
    LearnerSkillType.vocabulary => l.todayPlanSkillVocabularyDescription,
    LearnerSkillType.grammar => l.todayPlanSkillGrammarDescription,
    LearnerSkillType.pronunciation => l.todayPlanSkillPronunciationDescription,
    LearnerSkillType.speaking => l.todayPlanSkillCommunicationDescription,
    LearnerSkillType.listening => l.todayPlanSkillListeningDescription,
    LearnerSkillType.reading => l.todayPlanSkillReadingDescription,
    LearnerSkillType.writing => l.todayPlanSkillWritingDescription,
    LearnerSkillType.unknown => l.todayPlanSkillUnknownDescription,
  };
}

IconData planIcon(LearnerSkillType skill) => switch (skill) {
  LearnerSkillType.vocabulary => Icons.layers_outlined,
  LearnerSkillType.grammar => Icons.rule_rounded,
  LearnerSkillType.pronunciation => Icons.volume_up_outlined,
  LearnerSkillType.speaking => Icons.forum_outlined,
  LearnerSkillType.listening => Icons.headphones_outlined,
  LearnerSkillType.reading => Icons.menu_book_outlined,
  LearnerSkillType.writing => Icons.edit_note_outlined,
  LearnerSkillType.unknown => Icons.auto_stories_outlined,
};

Color planAccent(BuildContext context, LearnerSkillType skill) {
  final colors = Theme.of(context).colorScheme;
  return switch (skill) {
    LearnerSkillType.vocabulary => context.appColors.success,
    LearnerSkillType.grammar => colors.primary,
    LearnerSkillType.pronunciation => context.appColors.info,
    LearnerSkillType.speaking => context.appColors.warning,
    LearnerSkillType.listening => colors.secondary,
    LearnerSkillType.reading => colors.tertiary,
    LearnerSkillType.writing => context.appColors.link,
    LearnerSkillType.unknown => colors.primary,
  };
}

LearningArtwork planArtwork(LearnerSkillType skill) => switch (skill) {
  LearnerSkillType.vocabulary => LearningArtwork.flashcards,
  LearnerSkillType.pronunciation => LearningArtwork.pronunciation,
  LearnerSkillType.speaking => LearningArtwork.conversation,
  LearnerSkillType.listening ||
  LearnerSkillType.reading ||
  LearnerSkillType.grammar ||
  LearnerSkillType.writing => LearningArtwork.assignment,
  LearnerSkillType.unknown => LearningArtwork.roadmap,
};
