import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/features/notifications/data/notification_target_mapper.dart';
import 'package:nexlingo/features/notifications/data/push_notice_mapper.dart';
import 'package:nexlingo/features/notifications/domain/notification_item.dart';
import 'package:nexlingo/features/notifications/presentation/notification_navigation.dart';

void main() {
  test(
    'final report push and inbox targets resolve the same owned API route',
    () {
      for (final id in [8, '8']) {
        final target = parseNotificationTarget({
          'route': 'FINAL_REPORT',
          'assessmentId': id,
        });
        expect(
          notificationLocation(null, target: target),
          '/final-assessment/report/8',
        );
        final push = parsePushNotice({
          'target': jsonEncode({'route': 'FINAL_REPORT', 'assessmentId': id}),
        }, fallbackId: 'final');
        expect(
          notificationLocation(null, target: push.target),
          '/final-assessment/report/8',
        );
      }
      for (final id in [null, 0, -1, 1.5, 'bad']) {
        expect(
          parseNotificationTarget({
            'route': 'FINAL_REPORT',
            'assessmentId': id,
          }),
          isNull,
        );
      }
      expect(
        notificationLocation(
          null,
          target: parseNotificationTarget({'route': 'FINAL_TEST'}),
        ),
        '/final-assessment',
      );
    },
  );
  test('standalone destinations require no invented course ID', () {
    for (final entry in {
      'ROADMAP': AppRoutes.roadmap,
      'TODAY_PLAN': AppRoutes.todayPlan,
      'SUBSCRIPTION': AppRoutes.premium,
      'AVAILABLE_COURSES': '/classrooms?tab=explore',
    }.entries) {
      expect(
        notificationLocation(
          null,
          target: parseNotificationTarget({'route': entry.key}),
        ),
        entry.value,
      );
    }
  });
  test('push uses event identity, JSON target and flat standalone route', () {
    final data = {
      'eventId': '812',
      'target': '{"route":"ASSIGNMENT","courseId":10,"assignmentId":3}',
    };
    final first = parsePushNotice(data, fallbackId: 'fcm-1');
    final retry = parsePushNotice(data, fallbackId: 'fcm-2');
    expect(first.id, retry.id);
    expect(first.id, 'event:812');
    expect(
      notificationLocation(null, target: first.target),
      '/learning/assignments/10/3',
    );
    final flat = parsePushNotice({
      'route': 'TODAY_PLAN',
    }, fallbackId: 'fallback');
    expect(flat.id, 'fallback');
    expect(
      notificationLocation(null, target: flat.target),
      AppRoutes.todayPlan,
    );
  });
  test('invalid or null target never falls back to a legacy URL or route', () {
    for (final value in <Object?>[
      null,
      '{broken',
      {'route': 'SUBMISSION'},
    ]) {
      final notice = parsePushNotice({
        'target': value,
        'route': 'ROADMAP',
        'refUrl': '/home',
      }, fallbackId: 'fallback');
      expect(
        notificationLocation(notice.refUrl, target: notice.target),
        isNull,
      );
    }
  });
  test('inbox object and FCM JSON open the same assignment', () {
    final json = {'route': 'ASSIGNMENT', 'courseId': 10, 'assignmentId': 3};
    for (final value in [json, jsonEncode(json)]) {
      final target = parseNotificationTarget(value);
      expect(
        notificationLocation(null, target: target),
        '/learning/assignments/10/3',
      );
      final read = NotificationItem(
        id: 1,
        title: 'Grade',
        message: 'Ready',
        read: false,
        target: target,
      ).asRead();
      expect(read.target, same(target));
    }
  });
  test('course target keeps course context and overrides legacy URL', () {
    final target = parseNotificationTarget({
      'route': 'COURSE',
      'courseId': '10',
    });
    expect(notificationLocation('/home', target: target), '/classrooms/10');
  });
  test('material targets preserve class and file identity', () {
    final json = {'route': 'MATERIAL', 'courseId': 1, 'materialId': 2};
    for (final value in [json, jsonEncode(json)]) {
      expect(
        notificationLocation(null, target: parseNotificationTarget(value)),
        '/classrooms/1?materialId=2',
      );
    }
  });
  test('invalid, incomplete and unknown targets do not navigate', () {
    for (final value in <Object?>[
      null,
      'not JSON',
      '[]',
      {'route': 'ADMIN', 'courseId': 1},
      {'route': 'MATERIAL', 'courseId': 1},
      {'route': 'MATERIAL', 'courseId': 1, 'materialId': 0},
      {'route': 'SKILL_EXERCISE_MANAGEMENT'},
      {'route': 'ASSIGNMENT', 'courseId': 1},
      {'route': 'ASSIGNMENT', 'courseId': 1, 'assignmentId': 0},
      {'route': 'COURSE', 'courseId': -1},
      {'route': 'COURSE', 'courseId': 1.5},
    ]) {
      expect(parseNotificationTarget(value), isNull);
    }
  });
}
