import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/notifications/presentation/notification_navigation.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/presentation/navigation/assignment_navigation.dart';

import 'assignment_navigation_fake.dart';
import 'notification_fakes.dart';

void main() {
  const entry = '/learning/assignments/10/3';
  for (final module in [
    'VOCABULARY',
    'READING',
    'LISTENING',
    'GRAMMAR',
    'SPEAKING',
    'PRONUNCIATION',
    'UNKNOWN',
  ]) {
    testWidgets('$module resolves before push and Back returns to inbox', (
      tester,
    ) async {
      final pending = Completer<Result<VocabPage<WordAssignment>>>();
      final repo = NotificationAssignmentFake()..onLoad = (_) => pending.future;
      final data = notificationAssignmentPage(module);
      final destination =
          assignmentPracticeLocation(data.items.single) ?? entry;
      final router = await _pump(tester, destination);
      final opening = openNotificationLocation(
        router,
        entry,
        assignmentRepository: repo,
      );
      await tester.pump();
      expect(router.state.uri.path, '/inbox');
      expect(find.text('Destination'), findsNothing);
      pending.complete(Result.success(data));
      await tester.pumpAndSettle();
      expect(router.state.uri.toString(), destination);
      expect(router.state.extra, same(data.items.single));
      router.pop();
      await tester.pumpAndSettle();
      await opening;
      expect(router.state.uri.path, '/inbox');
      expect(repo.pages, [0]);
    });
  }
  for (final status in ['GRADED', 'SUBMITTED']) {
    testWidgets('$status preserves result and submission restrictions', (
      tester,
    ) async {
      final data = notificationAssignmentPage('READING', status: status);
      final repo = NotificationAssignmentFake()
        ..onLoad = (_) async => Result.success(data);
      final destination = status == 'GRADED' ? '$entry/submission' : entry;
      final router = await _pump(tester, destination);
      final opening = openNotificationLocation(
        router,
        entry,
        assignmentRepository: repo,
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.toString(), destination);
      router.pop();
      await tester.pumpAndSettle();
      await opening;
    });
  }
  testWidgets('lookup paginates and matches both course and assignment IDs', (
    tester,
  ) async {
    final repo = NotificationAssignmentFake()
      ..onLoad = (page) async => Result.success(
        page == 0
            ? const VocabPage(
                items: [
                  WordAssignment(
                    id: 3,
                    courseId: 99,
                    title: 'Other',
                    moduleType: 'SPEAKING',
                  ),
                ],
                page: 0,
                totalPages: 2,
                totalElements: 2,
              )
            : notificationAssignmentPage('VOCABULARY', page: 1),
      );
    final router = await _pump(tester, entry);
    final opening = openNotificationLocation(
      router,
      entry,
      assignmentRepository: repo,
    );
    await tester.pumpAndSettle();
    expect(repo.pages, [0, 1]);
    expect(router.state.uri.path, entry);
    router.pop();
    await tester.pumpAndSettle();
    await opening;
  });
  for (final outcome in ['failed', 'missing', 'stale']) {
    testWidgets('$outcome lookup never opens an intermediate page', (
      tester,
    ) async {
      final pending = Completer<Result<VocabPage<WordAssignment>>>();
      final repo = NotificationAssignmentFake()..onLoad = (_) => pending.future;
      final router = await _pump(tester, entry);
      var current = true;
      var errors = 0;
      final opening = openNotificationLocation(
        router,
        entry,
        assignmentRepository: repo,
        isCurrent: () => current,
        onUnavailable: () => errors++,
      );
      await tester.pump();
      if (outcome == 'stale') current = false;
      pending.complete(
        outcome == 'failed'
            ? const Result.failure(notificationFailure)
            : const Result.success(
                VocabPage(items: [], page: 0, totalPages: 0, totalElements: 0),
              ),
      );
      await opening;
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/inbox');
      expect(errors, outcome == 'stale' ? 0 : 1);
    });
  }
}

Future<GoRouter> _pump(WidgetTester tester, String destination) async {
  final router = GoRouter(
    initialLocation: '/inbox',
    routes: [
      GoRoute(
        path: '/inbox',
        builder: (_, _) => const Scaffold(body: Text('Inbox')),
      ),
      GoRoute(
        path: Uri.parse(destination).path,
        builder: (_, _) => const Scaffold(body: Text('Destination')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
  return router;
}
