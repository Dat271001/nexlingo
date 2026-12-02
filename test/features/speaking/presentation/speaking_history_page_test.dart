import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_report_summary.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_history_page.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_report_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../../app/router/navigation_capture.dart';
import '../speaking_fakes.dart';

SpeakingReportPageResult _page(
  List<int> ids, {
  int page = 0,
  int pages = 1,
  SpeakingSessionStatus status = SpeakingSessionStatus.completed,
}) => SpeakingReportPageResult(
  items: ids
      .map(
        (id) => SpeakingReportSummary(
          sessionId: id,
          status: status,
          scenarioTitleEn: 'Hotel check-in',
          scenarioTitleVi: 'Nhận phòng tại khách sạn',
          cefrLevel: 'A2',
          endedAt: '2026-10-03T09:30:00',
          taskCompletionScore: 82,
          fluencyScore: 76,
          intonationScore: 79,
          xpEarned: 25,
        ),
      )
      .toList(),
  page: page,
  pageSize: 20,
  totalPages: pages,
  totalElements: ids.isEmpty ? 0 : pages * ids.length,
);

void main() {
  setUpAll(loadNavigationCaptureFonts);
  const failure = AppFailure(
    code: AppErrorCode.networkUnavailable,
    message: 'private diagnostic',
  );

  Future<GoRouter> mount(
    WidgetTester tester,
    SpeakingFakeRepository repo, {
    GlobalKey? capture,
    double width = 390,
    double scale = 1,
    Locale locale = const Locale('vi'),
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: AppRoutes.speakingHistory,
      routes: [
        GoRoute(
          path: AppRoutes.speaking,
          builder: (_, _) => const Scaffold(body: Text('Scenarios')),
          routes: [
            GoRoute(
              path: 'history',
              builder: (_, _) => SpeakingHistoryPage(repository: repo),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) => SpeakingReportPage(
                    repository: repo,
                    sessionId: int.parse(state.pathParameters['id']!),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RepaintBoundary(
        key: capture,
        child: MaterialApp.router(
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          theme: navigationCaptureTheme(AppTheme.light()),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump();
    return router;
  }

  testWidgets('history skeleton, local error/retry, empty and scenarios exit', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository()..historyPending = Completer();
    final capture = GlobalKey();
    await mount(tester, repo, capture: capture);
    expect(find.byType(NexLingoSkeleton), findsNWidgets(3));
    repo.historyPending!.complete(const Result.failure(failure));
    repo.historyPending = null;
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('speakingHistoryRetry')), findsOneWidget);
    expect(find.text('private diagnostic'), findsNothing);
    await tester.tap(find.byKey(const Key('speakingHistoryRetry')));
    await tester.pumpAndSettle();
    final l = AppLocalizations.of(
      tester.element(find.byType(SpeakingHistoryPage)),
    );
    expect(find.text(l.speakingHistoryEmpty), findsOneWidget);
    await captureNavigation(tester, capture, 'speaking-history-empty');
    await tester.tap(find.text(l.speakingStartPractice));
    await tester.pumpAndSettle();
    expect(find.text('Scenarios'), findsOneWidget);
    expect(repo.starts, isEmpty);
  });

  for (final status in [
    SpeakingSessionStatus.completed,
    SpeakingSessionStatus.evaluating,
    SpeakingSessionStatus.evaluationFailed,
    SpeakingSessionStatus.unknown,
  ]) {
    for (final (width, scale) in [(390.0, 1.0), (320.0, 1.6)]) {
      testWidgets('history status $status at $width/$scale', (tester) async {
        final repo = SpeakingFakeRepository()
          ..historyPages[0] = Result.success(_page([42], status: status));
        final capture = GlobalKey();
        await mount(tester, repo, capture: capture, width: width, scale: scale);
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(
          tester.element(find.byType(SpeakingHistoryPage)),
        );
        final label = switch (status) {
          SpeakingSessionStatus.completed => l.speakingHistoryCompleted,
          SpeakingSessionStatus.evaluating => l.speakingHistoryEvaluating,
          SpeakingSessionStatus.evaluationFailed =>
            l.speakingHistoryEvaluationFailed,
          _ => l.speakingHistoryStatusUnknown,
        };
        expect(find.text(label), findsOneWidget);
        expect(
          find.text('${l.speakingHistoryTask}  82'),
          status == SpeakingSessionStatus.completed
              ? findsOneWidget
              : findsNothing,
        );
        expect(
          find.text('25 XP'),
          status == SpeakingSessionStatus.completed
              ? findsOneWidget
              : findsNothing,
        );
        expect(repo.reportIds, isEmpty);
        expect(repo.ends, isEmpty);
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          capture,
          'history-${status.name}-$width-$scale',
        );
      });
    }
  }

  for (final (width, scale, locale) in [
    (390.0, 1.0, const Locale('vi')),
    (320.0, 1.6, const Locale('vi')),
    (390.0, 1.0, const Locale('en')),
  ]) {
    testWidgets('history detail and normal Back at $width/$scale/$locale', (
      tester,
    ) async {
      final repo = SpeakingFakeRepository()
        ..historyPages[0] = Result.success(_page([42]));
      repo.snapshot = SpeakingSession(
        id: 42,
        status: SpeakingSessionStatus.completed,
        turns: [testTurn(id: 11, speaker: 'STUDENT')],
        taskCompletionScore: 82,
      );
      final capture = GlobalKey();
      await mount(
        tester,
        repo,
        capture: capture,
        width: width,
        scale: scale,
        locale: locale,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingHistory-42')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        capture,
        'speaking-history-$width-$scale-$locale',
      );
      await tester.tap(find.byKey(const Key('speakingHistory-42')));
      await tester.pumpAndSettle();
      expect(repo.reportIds, [42]);
      expect(find.text('82/100'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(SpeakingHistoryPage), findsOneWidget);
      expect(find.byKey(const Key('speakingConfirmEnd')), findsNothing);
      expect(repo.historyRequests, [(0, 20), (0, 20)]);
      expect(repo.ends, isEmpty);
    });
  }

  testWidgets(
    'lazy pages retain content on failure, retry, and refresh page zero',
    (tester) async {
      final repo = SpeakingFakeRepository()
        ..historyPages[0] = Result.success(
          _page(List.generate(12, (i) => i + 1), pages: 2),
        )
        ..historyPages[1] = const Result.failure(failure);
      await mount(tester, repo);
      await tester.pumpAndSettle();
      final scroll = find.byKey(const Key('speakingHistoryList'));
      await tester.scrollUntilVisible(
        find.byKey(const Key('speakingHistoryPageRetry')),
        500,
        scrollable: find.descendant(
          of: scroll,
          matching: find.byType(Scrollable),
        ),
      );
      expect(repo.historyRequests, [(0, 20), (1, 20)]);
      repo.historyPages[1] = Result.success(_page([12, 13], page: 1, pages: 2));
      await tester.tap(find.byKey(const Key('speakingHistoryPageRetry')));
      await tester.pumpAndSettle();
      await tester.drag(scroll, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(repo.historyRequests, [(0, 20), (1, 20), (1, 20)]);
      expect(find.byKey(const Key('speakingHistory-13')), findsOneWidget);
      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      await refresh.onRefresh();
      await tester.pumpAndSettle();
      expect(repo.historyRequests.last, (0, 20));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'report keeps preparation during pending checks with only AppBar Back',
    (tester) async {
      final repo = SpeakingFakeRepository()
        ..historyPages[0] = Result.success(
          _page([42], status: SpeakingSessionStatus.evaluating),
        );
      repo.snapshot = testSession([
        testTurn(),
      ]).replace(status: SpeakingSessionStatus.evaluating);
      final capture = GlobalKey();
      await mount(tester, repo, capture: capture, width: 320, scale: 1.6);
      await tester.pumpAndSettle();
      repo.reportPending = Completer();
      await tester.tap(find.byKey(const Key('speakingHistory-42')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('speakingEvaluationPending')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('speakingEvaluationLeave')), findsNothing);
      await captureNavigation(tester, capture, 'speaking-report-shimmer');
      repo.reportPending!.complete(Result.success(repo.snapshot));
      repo.reportPending = null;
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('speakingEvaluationPending')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('speakingReportSkeleton')), findsNothing);
      final l = AppLocalizations.of(
        tester.element(find.byType(SpeakingReportPage)),
      );
      expect(find.text(l.speakingReportNotReady), findsNothing);
      expect(find.text(l.speakingReportComeBackLater), findsNothing);
      expect(find.text(l.speakingEvaluationTitle), findsOneWidget);
      expect(find.text(l.speakingEvaluationBody), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(l.speakingEvaluationBody)).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.text(l.speakingEvaluationTitle)).dy,
        ),
      );
      expect(find.byKey(const Key('speakingTaskScore')), findsNothing);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        capture,
        'speaking-pending-320-large-text',
      );
      expect(find.byKey(const Key('speakingEvaluationLeave')), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(SpeakingHistoryPage), findsOneWidget);
      final reads = repo.reportIds.length;
      await tester.pump(const Duration(minutes: 1));
      expect(repo.reportIds.length, reads);
      expect(repo.ends, isEmpty);
    },
  );
}
