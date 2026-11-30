import 'dart:convert';

import '../domain/notification_target.dart';

NotificationTarget? parseNotificationTarget(Object? value) {
  if (value is String) {
    try {
      value = jsonDecode(value);
    } on FormatException {
      return null;
    }
  }
  if (value is! Map) return null;
  final standalone = switch (value['route']) {
    'ROADMAP' => NotificationRoute.roadmap,
    'TODAY_PLAN' => NotificationRoute.todayPlan,
    'SUBSCRIPTION' => NotificationRoute.subscription,
    'FINAL_TEST' => NotificationRoute.finalTest,
    'AVAILABLE_COURSES' => NotificationRoute.availableCourses,
    'LEADERBOARD_GLOBAL' => NotificationRoute.globalLeaderboard,
    'LEAGUE' => NotificationRoute.league,
    _ => null,
  };
  if (standalone != null) return NotificationTarget(standalone, null);

  int? id(Object? raw) {
    final n = raw is int
        ? raw
        : raw is String
        ? int.tryParse(raw)
        : null;
    return n != null && n > 0 ? n : null;
  }

  if (value['route'] == 'CHAT') {
    final conversation = id(value['conversationId']);
    return conversation == null
        ? null
        : NotificationTarget(
            NotificationRoute.chat,
            null,
            conversationId: conversation,
            senderId: id(value['senderId']),
          );
  }
  if (value['route'] == 'FINAL_REPORT') {
    final assessment = id(value['assessmentId']);
    return assessment == null
        ? null
        : NotificationTarget(
            NotificationRoute.finalReport,
            null,
            assessmentId: assessment,
          );
  }
  final course = id(value['courseId']);
  if (course == null) return null;
  if (value['route'] == 'COURSE') {
    return NotificationTarget(NotificationRoute.course, course);
  }
  if (value['route'] == 'LEADERBOARD_COURSE') {
    return NotificationTarget(NotificationRoute.courseLeaderboard, course);
  }
  final material = id(value['materialId']);
  if (value['route'] == 'MATERIAL' && material != null) {
    return NotificationTarget(
      NotificationRoute.material,
      course,
      materialId: material,
    );
  }
  final assignment = id(value['assignmentId']);
  if (value['route'] == 'ASSIGNMENT' && assignment != null) {
    return NotificationTarget(
      NotificationRoute.assignment,
      course,
      assignmentId: assignment,
    );
  }
  return null;
}
