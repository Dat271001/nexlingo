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

  final course = id(value['courseId']);
  if (course == null) return null;
  if (value['route'] == 'COURSE') {
    return NotificationTarget(NotificationRoute.course, course);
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
