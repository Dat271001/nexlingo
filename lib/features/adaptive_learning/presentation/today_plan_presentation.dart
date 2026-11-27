import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_stage_title.dart';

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

String planCategory(BuildContext context, PlanActivityType type) =>
    switch (type) {
      PlanActivityType.vocabularyReview ||
      PlanActivityType.vocabularyTopic => context.l10n.vocabTitle,
      PlanActivityType.pronunciation => context.l10n.homeQuickPronunciation,
      PlanActivityType.speaking => context.l10n.homeSpeakingAction,
      PlanActivityType.roadmapModule => context.l10n.roadmapTab,
      PlanActivityType.assignment => context.l10n.todayPlanAssignment,
      PlanActivityType.skillExercise => context.l10n.practiceTitle,
      PlanActivityType.unknown => context.l10n.todayPlanActivity,
    };
String planTitle(BuildContext context, TodayPlanActivity activity) =>
    (activity.type == PlanActivityType.roadmapModule && activity.title != null
        ? roadmapStageReference(context.l10n, activity.title)
        : activity.title) ??
    switch (activity.type) {
      PlanActivityType.vocabularyReview => context.l10n.homeReviewWords,
      PlanActivityType.vocabularyTopic => context.l10n.homeExploreWords,
      PlanActivityType.roadmapModule => context.l10n.vocabContinueLearning,
      _ => planCategory(context, activity.type),
    };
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
  if (activity.reasonCode == PlanReason.unknown ||
      activity.reasonCode == PlanReason.courseSyllabus) {
    return planReason(context, activity.reasonCode);
  }
  final recall = activity.reasonParams.recallPct;
  if (activity.type == PlanActivityType.vocabularyReview && recall != null) {
    return context.l10n.todayPlanRecall(recall.round());
  }
  return planReason(context, activity.reasonCode);
}

IconData planIcon(PlanActivityType type) => switch (type) {
  PlanActivityType.vocabularyReview ||
  PlanActivityType.vocabularyTopic => Icons.layers_outlined,
  PlanActivityType.pronunciation => Icons.volume_up_outlined,
  PlanActivityType.speaking => Icons.chat_bubble_outline_rounded,
  PlanActivityType.roadmapModule => Icons.route_outlined,
  PlanActivityType.assignment => Icons.assignment_outlined,
  PlanActivityType.skillExercise => Icons.menu_book_rounded,
  PlanActivityType.unknown => Icons.auto_stories_outlined,
};
Color planAccent(BuildContext context, PlanActivityType type) => switch (type) {
  PlanActivityType.vocabularyReview ||
  PlanActivityType.vocabularyTopic => context.appColors.success,
  PlanActivityType.speaking ||
  PlanActivityType.assignment => context.appColors.warning,
  _ => Theme.of(context).colorScheme.primary,
};
