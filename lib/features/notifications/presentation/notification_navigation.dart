import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/config/platform_features.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/features/learning/domain/learning_module_type.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/navigation/assignment_navigation.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_words_page.dart';

import '../domain/notification_target.dart';

Future<void> openNotificationLocation(
  GoRouter router,
  String location, {
  MinigameRepository? assignmentRepository,
  bool Function()? isCurrent,
  VoidCallback? onUnavailable,
}) async {
  bool canOpen() => isCurrent?.call() ?? true;
  if (!canOpen()) return;
  WordAssignment? assignment;
  final match = RegExp(
    r'^/learning/assignments/([1-9][0-9]*)/([1-9][0-9]*)$',
  ).firstMatch(location);
  if (match != null) {
    final repository = assignmentRepository;
    if (repository == null) {
      onUnavailable?.call();
      return;
    }
    final courseId = int.parse(match.group(1)!);
    final assignmentId = int.parse(match.group(2)!);
    var page = 0;
    while (canOpen()) {
      final result = await repository.courseAssignments(courseId, page: page);
      if (!canOpen()) return;
      if (result.isFailure) {
        onUnavailable?.call();
        return;
      }
      final data = result.dataOrNull!;
      assignment = data.items
          .where((item) => item.courseId == courseId && item.id == assignmentId)
          .firstOrNull;
      if (assignment != null || !data.hasMore || data.page != page) break;
      page++;
    }
    if (!canOpen()) return;
    if (assignment == null) {
      onUnavailable?.call();
      return;
    }
    if (assignment.submissionStatus == 'GRADED') {
      location = RoundLocations.submission(courseId, assignmentId);
    } else {
      final submittedExercise =
          assignment.learningType.engine == LearningEngine.exercise &&
          assignment.submissionStatus != null;
      if (!submittedExercise) {
        location = assignmentPracticeLocation(assignment) ?? location;
      }
    }
  }
  if (AppRoutes.tabRootPaths.contains(location)) {
    // Tab roots belong to their own branch, never the inbox's pushed stack.
    if (router.state.uri.path == AppRoutes.notifications && router.canPop()) {
      router.pop();
      // Let the shell retain Home's popped stack before selecting another tab.
      await WidgetsBinding.instance.endOfFrame;
    }
    router.go(location);
    return;
  }
  await router.push<void>(location, extra: assignment);
}

/// refUrl has no documented backend enum. Accept only exact existing local
/// destinations, with no authority/query/fragment or guessed feature mapping.
String? notificationLocation(String? value, {NotificationTarget? target}) {
  if (target != null) {
    return switch (target.route) {
      NotificationRoute.assignment
          when (target.courseId ?? 0) > 0 && (target.assignmentId ?? 0) > 0 =>
        '/learning/assignments/${target.courseId}/${target.assignmentId}',
      NotificationRoute.course when (target.courseId ?? 0) > 0 =>
        ClassroomLocations.course(target.courseId!),
      NotificationRoute.availableCourses => ClassroomLocations.explore,
      NotificationRoute.globalLeaderboard => '${AppRoutes.league}?tab=global',
      NotificationRoute.league => AppRoutes.league,
      NotificationRoute.courseLeaderboard when (target.courseId ?? 0) > 0 =>
        ClassroomLocations.course(target.courseId!, view: 'leaderboard'),
      NotificationRoute.chat
          when PlatformFeatures.userMessaging &&
              (target.conversationId ?? 0) > 0 =>
        '/messages/${target.conversationId}',
      NotificationRoute.material
          when (target.courseId ?? 0) > 0 && (target.materialId ?? 0) > 0 =>
        ClassroomLocations.course(
          target.courseId!,
          materialId: target.materialId,
        ),
      NotificationRoute.roadmap => AppRoutes.roadmap,
      NotificationRoute.todayPlan => AppRoutes.todayPlan,
      NotificationRoute.subscription => AppRoutes.premium,
      NotificationRoute.finalTest => finalAssessmentPath,
      NotificationRoute.finalReport when (target.assessmentId ?? 0) > 0 =>
        finalReportPath(target.assessmentId!),
      _ => null,
    };
  }
  if (value == null) return null;
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      uri.hasQuery ||
      uri.hasFragment ||
      uri.path != value) {
    return null;
  }
  const roots = {
    AppRoutes.home,
    AppRoutes.todayPlan,
    AppRoutes.roadmap,
    AppRoutes.practice,
    AppRoutes.learning,
    AppRoutes.vocabularyTopics,
    AppRoutes.vocabularyReview,
    AppRoutes.vocabularyWords,
    AppRoutes.vocabularyProgress,
    AppRoutes.pronunciationList,
    AppRoutes.pronunciationIpaLibrary,
    AppRoutes.speaking,
    AppRoutes.speakingHistory,
    AppRoutes.progress,
    AppRoutes.league,
    AppRoutes.profile,
    AppRoutes.settings,
  };
  if (roots.contains(value)) return value;
  if (RegExp(
        r'^/learning/vocabulary/(topics|words)/[1-9][0-9]*$',
      ).hasMatch(value) ||
      RegExp(r'^/practice/pronunciation/ipa/[1-9][0-9]*$').hasMatch(value)) {
    return value;
  }
  return null;
}
