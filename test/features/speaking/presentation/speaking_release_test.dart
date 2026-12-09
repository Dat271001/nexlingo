import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_report_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_report_page.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_chat_primitives.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_error_feedback.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_evaluation_pending.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_banner.dart';
import 'package:nexlingo/shared/notifications/app_notification_host.dart';

import '../speaking_fakes.dart';

Widget app(Widget child, {double scale = 1}) => MaterialApp(
  theme: AppTheme.light(),
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: AppNotificationHost(child: child!),
  ),
  home: child,
);

class _ScopedReportRepository extends SpeakingFakeRepository
    implements SpeakingRequestScope {
  int cancellations = 0;

  @override
  SpeakingRepository createScope() => this;

  @override
  void cancelRequests() => cancellations++;
}

void main() {
  test('conversation UI cannot call the compatible text endpoint', () {
    final ui = Directory('lib/features/speaking/presentation');
    final files = ui
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (f) =>
              f.path.endsWith('.dart') &&
              !f.path.contains(
                '${Platform.pathSeparator}bloc${Platform.pathSeparator}',
              ),
        );
    for (final file in files) {
      expect(
        file.readAsStringSync(),
        isNot(contains('.submitText(')),
        reason: file.path,
      );
      expect(
        file.readAsStringSync(),
        isNot(contains('SpeakingTextSheet')),
        reason: file.path,
      );
    }
    expect(
      File(
        'lib/features/speaking/data/api/speaking_api.dart',
      ).readAsStringSync(),
      contains('/text-input'),
    );
  });

  testWidgets('report timeout restores controls and ignores late result', (
    tester,
  ) async {
    final repo = SpeakingFakeRepository()..reportPending = Completer();
    final cubit = SpeakingReportCubit(
      repo,
      42,
      requestTimeout: const Duration(seconds: 1),
    );
    final request = cubit.refresh();
    await tester.pump(const Duration(seconds: 1));
    await request;
    expect(cubit.state.refreshing, false);
    expect(cubit.state.failure?.code, AppErrorCode.timeout);
    repo.reportPending!.complete(Result.success(repo.snapshot));
    await tester.pump();
    expect(cubit.state.failure?.code, AppErrorCode.timeout);
    repo.reportPending = null;
    await cubit.refresh();
    expect(cubit.state.failure, isNull);
    await cubit.close();
    await repo.dispose();
  });

  for (final scale in [1.0, 1.6]) {
    testWidgets('report stops polling and refreshes only by pull 320/$scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = SpeakingFakeRepository()
        ..snapshot = testSession([
          testTurn(),
          testTurn(id: 11, index: 2, speaker: 'STUDENT'),
        ]).replace(status: SpeakingSessionStatus.evaluating);
      await tester.pumpWidget(
        app(SpeakingReportPage(repository: repo, sessionId: 42), scale: scale),
      );
      for (final seconds in [0, 2, 1, 20]) {
        await tester.pump(Duration(seconds: seconds));
      }
      expect(repo.reportIds, hasLength(2));
      expect(find.text('Báo cáo chưa sẵn sàng'), findsNothing);
      expect(
        find.byKey(const Key('speakingEvaluationPending')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('speakingEvaluationRetry')), findsNothing);
      expect(find.text('Vui lòng quay lại sau để xem kết quả.'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const Key('speakingReportCheckAgain')), findsNothing);
      final refresh = tester.widget<RefreshIndicator>(
        find.byKey(const Key('speakingReportRefresh')),
      );
      await refresh.onRefresh();
      expect(repo.reportIds, hasLength(3));
      expect(repo.ends, isEmpty);
      expect(repo.sessionRetries, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await repo.dispose();
    });
  }

  testWidgets(
    'slow report keeps preparation until timeout; reopening checks again',
    (tester) async {
      final slow = Completer<Result<SpeakingSession>>();
      final repo = SpeakingFakeRepository()..reportPending = slow;
      await tester.pumpWidget(
        app(SpeakingReportPage(repository: repo, sessionId: 42)),
      );
      expect(
        find.byKey(const Key('speakingEvaluationPending')),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingReportSkeleton')), findsNothing);
      expect(find.text('Báo cáo chưa sẵn sàng'), findsNothing);
      expect(
        find.byKey(const Key('speakingEvaluationPending')),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pump(const Duration(minutes: 1));
      expect(repo.reportIds, [42]);
      await tester.pumpWidget(const SizedBox());
      repo.reportPending = null;
      repo.snapshot = SpeakingSession(
        id: 42,
        status: SpeakingSessionStatus.completed,
        turns: [testTurn(id: 11, speaker: 'STUDENT')],
        taskCompletionScore: 80,
      );
      await tester.pumpWidget(
        app(SpeakingReportPage(repository: repo, sessionId: 42)),
      );
      await tester.pumpAndSettle();
      expect(repo.reportIds, [42, 42]);
      expect(find.byKey(const Key('speakingTaskScore')), findsOneWidget);
      slow.complete(Result.success(testSession([])));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingTaskScore')), findsOneWidget);
      expect(repo.ends, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await repo.dispose();
    },
  );

  testWidgets(
    'slow End keeps state-driven preparation without restarting mutation',
    (tester) async {
      var refreshes = 0;
      await tester.pumpWidget(
        app(
          Scaffold(
            body: SpeakingEvaluationPending(
              ending: true,
              refreshing: true,
              onRefresh: () async {
                refreshes++;
              },
            ),
          ),
        ),
      );
      expect(
        find.byKey(const Key('speakingEvaluationPending')),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 3));
      expect(find.byKey(const Key('speakingReportSkeleton')), findsNothing);
      expect(find.text('Báo cáo chưa sẵn sàng'), findsNothing);
      await tester
          .widget<RefreshIndicator>(
            find.byKey(const Key('speakingReportRefresh')),
          )
          .onRefresh();
      expect(refreshes, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('stale report timeout cannot cancel a resumed request', (
    tester,
  ) async {
    final old = Completer<Result<SpeakingSession>>();
    final resumed = Completer<Result<SpeakingSession>>();
    final repo = _ScopedReportRepository()..reportPending = old;
    final cubit = SpeakingReportCubit(
      repo,
      42,
      requestTimeout: const Duration(seconds: 1),
    );
    final staleRequest = cubit.refresh();
    await tester.pump(const Duration(milliseconds: 500));
    cubit.pause();
    expect(repo.cancellations, 1);
    repo.reportPending = resumed;
    cubit.resume();
    await tester.pump(const Duration(milliseconds: 500));
    await staleRequest;
    expect(repo.cancellations, 1);
    expect(cubit.state.refreshing, true);
    expect(cubit.state.failure, isNull);
    resumed.complete(Result.success(repo.snapshot));
    await tester.pump();
    expect(cubit.state.refreshing, false);
    expect(cubit.state.session?.id, 42);
    old.complete(Result.success(repo.snapshot));
    await tester.pump();
    expect(cubit.state.failure, isNull);
    await cubit.close();
    await repo.dispose();
  });

  testWidgets('shared error notification, dismissal and resolved cleanup', (
    tester,
  ) async {
    final banner = SpeakingBannerController();
    await tester.pumpWidget(app(const Scaffold(body: Text('Conversation'))));
    void show(String message) => banner.show(issue: 'mic', message: message);
    show('Không thể sử dụng micro.');
    await tester.pumpAndSettle();
    show('Không thể sử dụng micro.');
    await tester.pumpAndSettle();
    expect(find.byType(AppNotificationBanner), findsOneWidget);
    expect(find.byType(MaterialBanner), findsNothing);
    expect(find.byKey(const Key('appNotificationActionButton')), findsNothing);
    await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
    await tester.pumpAndSettle();
    expect(find.byType(AppNotificationBanner), findsNothing);
    show('Mất kết nối.');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
    await tester.pumpAndSettle();
    expect(find.byType(AppNotificationBanner), findsNothing);
    show('Mất kết nối.');
    await tester.pumpAndSettle();
    banner.dismiss();
    await tester.pumpAndSettle();
    expect(find.byType(AppNotificationBanner), findsNothing);
    show('Owned error');
    AppNotification.showSuccess(message: 'Another feature');
    banner.dismiss();
    expect(AppNotification.listenable.value?.message, 'Another feature');
    AppNotification.dismissCurrent();
    await tester.pumpAndSettle();
  });

  testWidgets('typing animation respects reduced motion and disposes', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const Scaffold(body: SpeakingTypingDots(label: 'Waiting'))),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    await tester.pumpWidget(
      app(
        const Scaffold(
          body: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: SpeakingTypingDots(label: 'Waiting'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    expect(find.text('Waiting'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });
}
