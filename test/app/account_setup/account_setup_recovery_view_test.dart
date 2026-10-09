import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_recovery_view.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../router/navigation_capture.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);

  testWidgets(
    'fallback backoff is bounded and terminal failure stops polling',
    (tester) async {
      var calls = 0;
      final host = _RecoveryHost(_pending(), () => calls++);
      await host.mount(tester);
      for (final seconds in [2, 4, 8, 10, 10]) {
        final before = calls;
        await tester.pump(Duration(seconds: seconds - 1));
        expect(calls, before);
        await tester.pump(const Duration(seconds: 1));
        expect(calls, before + 1);
        host.update(_pending());
        await tester.pump();
      }
      host.update(
        const AccountSetupDestination(
          kind: AccountSetupDestinationKind.roadmapFailed,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(minutes: 1));
      expect(calls, 5);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('failed to generating starts a fresh wait clock', (tester) async {
    var calls = 0;
    final host = _RecoveryHost(
      const AccountSetupDestination(
        kind: AccountSetupDestinationKind.roadmapFailed,
      ),
      () => calls++,
    );
    await host.mount(tester);
    await tester.pump(const Duration(minutes: 1));
    expect(calls, 0);
    host.update(_pending(retryMs: 60000));
    await tester.pump();
    expect(find.byKey(const Key('onboardingRoadmapProgress')), findsOneWidget);
    await tester.pump(const Duration(seconds: 29));
    expect(find.byKey(const Key('onboardingRoadmapProgress')), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('onboardingStatusRetryButton')), findsNothing);
    expect(calls, 0);
    await tester.pump(const Duration(seconds: 30));
    expect(calls, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'long server delay keeps shimmer without controls or an early GET',
    (tester) async {
      var calls = 0;
      final host = _RecoveryHost(_pending(retryMs: 60000), () => calls++);
      await host.mount(tester);
      await tester.pump(const Duration(seconds: 30));
      expect(calls, 0);
      expect(
        find.byKey(const Key('onboardingStatusRetryButton')),
        findsNothing,
      );
      expect(find.byKey(const Key('onboardingRecoveryBack')), findsNothing);
      expect(
        find.byKey(const Key('onboardingRecoveryBackButton')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('onboardingRoadmapProgress')),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('slow in-flight GET keeps long-wait copy without a Back button', (
    tester,
  ) async {
    final host = _RecoveryHost(_pending(), () {});
    await host.mount(tester);
    await tester.pump(const Duration(seconds: 2));
    host.update(_pending(refreshing: true));
    await tester.pump();
    await tester.pump(const Duration(seconds: 28));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is NexLingoSkeleton &&
            widget.label ==
                'Your learning plan is taking longer than expected to prepare.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('onboardingRecoveryBack')).hitTestable(),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'pending uses retryAfter, stays mounted, and keeps polling after long wait',
    (tester) async {
      var calls = 0;
      final host = _RecoveryHost(_pending(retryMs: 5000), () => calls++);
      await host.mount(tester);
      final original = tester.state(find.byType(AccountSetupRecoveryView));
      await tester.pump(const Duration(milliseconds: 4999));
      expect(calls, 0);
      await tester.pump(const Duration(milliseconds: 1));
      expect(calls, 1);
      host.update(_pending(refreshing: true));
      await tester.pump();
      expect(
        find.byKey(const Key('onboardingRoadmapProgress')),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 3));
      expect(calls, 1);
      host.update(_pending(retryMs: 5000));
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 5));
        host.update(_pending(retryMs: 5000));
        await tester.pump();
      }
      await tester.pump(const Duration(seconds: 5));
      expect(calls, 6);
      expect(
        tester.state(find.byType(AccountSetupRecoveryView)),
        same(original),
      );
      expect(
        find.byKey(const Key('onboardingStatusRetryButton')),
        findsNothing,
      );
      expect(find.byKey(const Key('onboardingRecoveryBack')), findsNothing);
      await tester.pump(const Duration(minutes: 1));
      expect(calls, 6, reason: 'No parallel request while response is pending');
      host.update(_pending(retryMs: 5000));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      expect(calls, 7);
      host.update(_pending(retryMs: 5000));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      expect(calls, 8);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'network failure keeps shimmer and automatically retries without overlap',
    (tester) async {
      var calls = 0;
      final host = _RecoveryHost(_pending(), () => calls++);
      await host.mount(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(calls, 1);
      host.update(
        _pending().withActivity(
          failure: const AppFailure(
            code: AppErrorCode.networkUnavailable,
            message: 'Connection unavailable',
          ),
        ),
      );
      await tester.pump();
      expect(
        find.byKey(const Key('onboardingRoadmapProgress')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('onboardingStatusRetryButton')),
        findsNothing,
      );
      await tester.pump(const Duration(seconds: 9));
      expect(calls, 1);
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 2);
      await tester.pump(const Duration(seconds: 20));
      expect(calls, 2);
      host.update(_pending());
      await tester.pump();
      await tester.pump(const Duration(seconds: 8));
      expect(calls, 3);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'rebuilds do not reset timer; background pauses; resume deduplicates; dispose cancels',
    (tester) async {
      var calls = 0;
      final host = _RecoveryHost(_pending(), () => calls++);
      await host.mount(tester);
      await tester.pump(const Duration(seconds: 1));
      host.update(_pending());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 1);
      host.update(_pending(refreshing: true));
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      host.update(_pending());
      await tester.pump(const Duration(seconds: 20));
      expect(calls, 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(calls, 2);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 5));
      expect(calls, 2);
      host.update(_pending());
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 20));
      expect(calls, 2);
    },
  );

  testWidgets('duplicate resumed notification preserves the scheduled poll', (
    tester,
  ) async {
    var calls = 0;
    final host = _RecoveryHost(_pending(), () => calls++);
    await host.mount(tester);
    await tester.pump(const Duration(seconds: 1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    expect(calls, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'resume during a GET waits for it, shows long wait, then reads once freshly',
    (tester) async {
      var calls = 0;
      final host = _RecoveryHost(_pending(), () => calls++);
      await host.mount(tester);
      await tester.pump(const Duration(seconds: 2));
      host.update(_pending(refreshing: true));
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 30));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(calls, 1);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is NexLingoSkeleton &&
              widget.label ==
                  'Your learning plan is taking longer than expected to prepare.',
        ),
        findsOneWidget,
      );
      host.update(_pending());
      await tester.pump();
      await tester.pump();
      expect(calls, 2);
      host.update(_pending());
      await tester.pump();
      await tester.pump(const Duration(seconds: 10));
      expect(calls, 3, reason: 'Conservative polling continues after resume');
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'unknown recovery uses the read-only hub with explicit retry and no auto loop',
    (tester) async {
      var calls = 0;
      final host = _RecoveryHost(_unknown(), () => calls++);
      await host.mount(tester);
      expect(find.textContaining('RAW_UNKNOWN'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(calls, 0);
      host.update(_unknown());
      await tester.pump(const Duration(seconds: 20));
      expect(calls, 0);
      await tester.tap(find.byKey(const Key('onboardingHubCheckAgain')));
      await tester.pump();
      expect(calls, 1);
      host.update(_unknown(network: true));
      await tester.pump(const Duration(seconds: 20));
      expect(calls, 1);
      expect(find.byKey(const Key('onboardingRecoveryHub')), findsOneWidget);
      expect(find.textContaining('raw backend'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final network in [false, true]) {
    testWidgets(
      'system Back cancels polling and returns safely (network=$network)',
      (tester) async {
        var calls = 0;
        var backs = 0;
        final host = _RecoveryHost(
          network
              ? _pending().withActivity(
                  failure: const AppFailure(
                    code: AppErrorCode.networkUnavailable,
                    message: 'offline',
                  ),
                )
              : _pending(),
          () => calls++,
          onBack: () => backs++,
        );
        await host.mount(tester);
        await tester.binding.handlePopRoute();
        await tester.pump();
        expect(backs, 1);
        await tester.pump(const Duration(seconds: 10));
        expect(calls, 0);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('waiting shows roadmap body instead of a saved interstitial', (
    tester,
  ) async {
    final host = _RecoveryHost(_unknown(), () {});
    await host.mount(tester);
    expect(find.byKey(const Key('onboardingRecoverySaved')), findsNothing);
    host.update(_pending());
    await tester.pump();
    expect(find.byKey(const Key('onboardingRecoverySaved')), findsNothing);
    expect(find.byKey(const Key('onboardingRoadmapHeader')), findsOneWidget);
    expect(find.byKey(const Key('onboardingRoadmapProgress')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('roadmapContinueButton')))
          .onPressed,
      isNull,
    );
    await tester.pumpWidget(const SizedBox());
  });

  for (final language in ['en', 'vi']) {
    for (final width in [320.0, 360.0, 390.0, 430.0]) {
      for (final scale in [1.0, 1.6]) {
        testWidgets('recovery fits $language $width/$scale', (tester) async {
          tester.view.physicalSize = Size(width, 740);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final host = _RecoveryHost(_pending(), () {});
          await host.mount(
            tester,
            language: language,
            scale: scale,
            dark: width == 430,
          );
          await captureNavigation(
            tester,
            host.captureKey,
            'waiting-$language-$width-$scale',
          );
          expect(
            find.byKey(const Key('onboardingRecoveryBackButton')),
            findsNothing,
          );
          expect(
            find.byKey(const Key('onboardingRecoveryLogout')).hitTestable(),
            findsOneWidget,
          );
          host.update(_unknown(network: true));
          await tester.pump();
          await tester.ensureVisible(
            find.byKey(const Key('onboardingHubCheckAgain')),
          );
          expect(
            find.byKey(const Key('onboardingHubCheckAgain')).hitTestable(),
            findsOneWidget,
          );
          await captureNavigation(
            tester,
            host.captureKey,
            'recovery-$language-$width-$scale',
          );
          host.showHub();
          await tester.pump();
          await tester.ensureVisible(
            find.byKey(const Key('onboardingHubCheckAgain')),
          );
          expect(
            find.byKey(const Key('onboardingHubCheckAgain')).hitTestable(),
            findsOneWidget,
          );
          await captureNavigation(
            tester,
            host.captureKey,
            'hub-$language-$width-$scale',
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        });
      }
    }
  }
}

final class _RecoveryHost {
  _RecoveryHost(this.destination, this.onRetry, {this.onBack});
  AccountSetupDestination destination;
  final VoidCallback onRetry;
  final VoidCallback? onBack;
  final captureKey = GlobalKey();
  late StateSetter _setState;
  bool _hub = false;

  void showHub() => _setState(() {
    _hub = true;
    destination = _pending();
  });

  void update(AccountSetupDestination value) =>
      _setState(() => destination = value);

  Future<void> mount(
    WidgetTester tester, {
    String language = 'en',
    double scale = 1,
    bool dark = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
        ),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RepaintBoundary(
          key: captureKey,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: child!,
          ),
        ),
        home: StatefulBuilder(
          builder: (context, setState) {
            _setState = setState;
            if (_hub ||
                destination.kind == AccountSetupDestinationKind.unsupported) {
              return AccountSetupRecoveryHub(
                destination: destination,
                onRetry: onRetry,
                onLogout: () {},
              );
            }
            return AccountSetupRecoveryView(
              now: tester.binding.clock.now,
              destination: destination,
              onRetry: onRetry,
              onBack: onBack ?? () {},
              onLogout: () {},
            );
          },
        ),
      ),
    );
    await tester.pump();
  }
}

AccountSetupDestination _pending({int? retryMs, bool refreshing = false}) =>
    AccountSetupDestination(
      kind: AccountSetupDestinationKind.roadmapWaiting,
      isRefreshing: refreshing,
      status: OnboardingStatus(
        goalSurveyCompleted: true,
        placementTestCompleted: true,
        settingsCompleted: false,
        onboardingCompleted: false,
        nextStep: OnboardingStep.fromRaw('ROADMAP_GENERATING'),
        stepNumber: 3,
        totalSteps: 4,
        userName: null,
        placementCefrLevel: null,
        dailyGoalXp: null,
        roadmapGenerated: false,
        roadmapStatus: 'PENDING',
        roadmapRetryAfterMs: retryMs,
      ),
    );

AccountSetupDestination _unknown({bool network = false}) =>
    AccountSetupDestination(
      kind: AccountSetupDestinationKind.unsupported,
      failure: AppFailure(
        code: network ? AppErrorCode.networkUnavailable : AppErrorCode.parsing,
        message: 'raw backend RAW_UNKNOWN',
      ),
    );
