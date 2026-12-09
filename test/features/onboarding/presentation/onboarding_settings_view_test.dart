import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/presentation/onboarding_settings_view.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_selection_option.dart';
import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets(
    'roadmap must load before settings; retry and forward-only Back preserve choices',
    (tester) async {
      final pending = Completer<Result<OnboardingRoadmap>>();
      var calls = 0;
      final repo = FakeOnboardingRepository(
        roadmapLoader: () async => ++calls == 1
            ? pending.future
            : const Result.success(
                OnboardingRoadmap(cefrLevel: 'B2', totalWeeks: 12),
              ),
      );
      await _pump(tester, repo);
      expect(find.byKey(const Key('roadmapLoading')), findsOneWidget);
      await _advance(tester);
      expect(find.byKey(const Key('dailyGoalChip-30')), findsNothing);
      expect(repo.settingsCallCount, 0);
      pending.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'raw DioException'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('raw DioException'), findsNothing);
      expect(find.byKey(const Key('roadmapContinueButton')), findsOneWidget);
      await tester.tap(find.byKey(const Key('roadmapRetry')));
      await tester.pumpAndSettle();
      expect(find.text('B2'), findsOneWidget);
      expect(find.text('12 stages'), findsOneWidget);
      await _advance(tester);
      await tester.ensureVisible(find.byKey(const Key('dailyGoalChip-30')));
      await tester.tap(find.byKey(const Key('dailyGoalChip-30')));
      expect(find.byKey(const Key('settingsReviewRoadmap')), findsNothing);
      final state = tester.state<OnboardingSettingsViewState>(
        find.byType(OnboardingSettingsView),
      );
      expect(state.goBack(), true);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('roadmapContinueButton')), findsNothing);
      expect(
        tester
            .widget<NexLingoSelectionOption>(
              find.byKey(const Key('dailyGoalChip-30')),
            )
            .selected,
        true,
      );
      expect(repo.roadmapCallCount, 2);
      expect(repo.settingsCallCount, 0);
    },
  );
  testWidgets(
    'save is single flight, then only status refresh; no complete POST',
    (tester) async {
      final pending = Completer<Result<void>>();
      final repo = FakeOnboardingRepository(
        settingsAction: () => pending.future,
      );
      var refreshes = 0;
      await _pump(tester, repo, onSaved: () => refreshes++);
      await tester.pumpAndSettle();
      await _advance(tester);
      await tester.ensureVisible(find.byKey(const Key('dailyGoalChip-50')));
      await tester.tap(find.byKey(const Key('dailyGoalChip-50')));
      final button = find.byKey(const Key('settingsSubmitButton'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.tap(button);
      await tester.pump();
      expect(repo.settingsCallCount, 1);
      expect(repo.lastSettings?.dailyGoalXp, 50);
      expect(repo.lastSettings?.reminderTime, isNull);
      pending.complete(const Result.success(null));
      await tester.pump();
      await _pump(tester, repo, onSaved: () => refreshes++, isRefreshing: true);
      expect(find.byKey(const Key('roadmapContinueButton')), findsNothing);
      expect(find.byKey(const Key('dailyGoalChip-50')), findsOneWidget);
      expect(
        find.descendant(
          of: button,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      await _pump(tester, repo, onSaved: () => refreshes++);
      await tester.pumpAndSettle();
      expect(refreshes, 1);
      final state = tester.state<OnboardingSettingsViewState>(
        find.byType(OnboardingSettingsView),
      );
      expect(state.goBack(), true);
      await tester.pump();
      expect(find.byKey(const Key('settingsSubmitButton')), findsOneWidget);
      expect(find.byKey(const Key('settingsReviewRoadmap')), findsNothing);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(refreshes, 2);
      expect(repo.settingsCallCount, 1);
      expect(repo.completeCallCount, 0);
    },
  );
  testWidgets('save error retains goal and permits explicit retry', (
    tester,
  ) async {
    var attempts = 0;
    final repo = FakeOnboardingRepository(
      settingsAction: () async => ++attempts == 1
          ? const Result.failure(
              AppFailure(
                code: AppErrorCode.server,
                message: 'private server detail',
              ),
            )
          : const Result.success(null),
    );
    await _pump(tester, repo);
    await tester.pumpAndSettle();
    await _advance(tester);
    await tester.tap(find.byKey(const Key('dailyGoalChip-10')));
    await tester.ensureVisible(find.byKey(const Key('settingsSubmitButton')));
    await tester.tap(find.byKey(const Key('settingsSubmitButton')));
    await tester.pumpAndSettle();
    expect(find.text('private server detail'), findsNothing);
    expect(
      tester
          .widget<NexLingoSelectionOption>(
            find.byKey(const Key('dailyGoalChip-10')),
          )
          .selected,
      true,
    );
    await tester.ensureVisible(find.byKey(const Key('settingsSubmitButton')));
    await tester.tap(find.byKey(const Key('settingsSubmitButton')));
    await tester.pumpAndSettle();
    expect(repo.settingsCallCount, 2);
  });
  testWidgets('disposed roadmap request cannot update the removed view', (
    tester,
  ) async {
    final pending = Completer<Result<OnboardingRoadmap>>();
    await _pump(
      tester,
      FakeOnboardingRepository(roadmapLoader: () => pending.future),
    );
    await tester.pumpWidget(const SizedBox());
    pending.complete(const Result.success(OnboardingRoadmap()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  for (final scenario in [
    (320.0, 1.6, 'vi', false),
    (360.0, 1.0, 'vi', false),
    (390.0, 1.0, 'vi', false),
    (430.0, 1.0, 'en', true),
    (720.0, 1.6, 'en', false),
  ]) {
    testWidgets('roadmap settings responsive $scenario', (tester) async {
      final (width, scale, language, dark) = scenario;
      tester.view.physicalSize = Size(width, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final capture = GlobalKey();
      await _pump(
        tester,
        FakeOnboardingRepository(
          roadmapLoader: () async => const Result.success(_richRoadmap),
        ),
        scale: scale,
        language: language,
        dark: dark,
        capture: capture,
      );
      await tester.pumpAndSettle();
      await captureNavigation(
        tester,
        capture,
        'roadmap-settings-$language-$width-$scale',
      );
      await tester.ensureVisible(find.textContaining('Daily routines'));
      await tester.pumpAndSettle();
      expect(find.text('At home'), findsOneWidget);
      expect(find.text('VOCABULARY'), findsNothing);
      await captureNavigation(
        tester,
        capture,
        'roadmap-milestone-$language-$width-$scale',
      );
      await tester.ensureVisible(
        find.textContaining('Speaking with confidence'),
      );
      await tester.tap(find.textContaining('Speaking with confidence'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('A conversation at work'));
      expect(find.text('A conversation at work'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _advance(tester);
      final dailyScroll = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(dailyScroll.position.pixels, 0);
      await captureNavigation(
        tester,
        capture,
        'daily-goal-$language-$width-$scale',
      );
      await tester.ensureVisible(find.byKey(const Key('settingsSubmitButton')));
      expect(
        find.byKey(const Key('settingsSubmitButton')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

const _richRoadmap = OnboardingRoadmap(
  cefrLevel: 'A2',
  totalWeeks: 2,
  milestones: [
    OnboardingMilestone(
      weekNumber: 1,
      title: 'Daily routines',
      description:
          'Build vocabulary for everyday activities and practise common sounds.',
      modules: [
        OnboardingRoadmapModule(
          type: 'VOCABULARY',
          title: 'At home',
          topicId: 7,
          itemCount: 12,
          cefrLevel: 'A2',
        ),
        OnboardingRoadmapModule(
          type: 'PRONUNCIATION',
          title: 'Everyday sounds',
          itemCount: 8,
        ),
      ],
    ),
    OnboardingMilestone(
      weekNumber: 2,
      title: 'Speaking with confidence',
      modules: [
        OnboardingRoadmapModule(
          type: 'NEW_TYPE',
          title: 'A conversation at work',
        ),
      ],
    ),
  ],
);

Future<void> _pump(
  WidgetTester tester,
  FakeOnboardingRepository repo, {
  VoidCallback? onSaved,
  double scale = 1,
  String language = 'en',
  bool dark = false,
  GlobalKey? capture,
  bool isRefreshing = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
    locale: Locale(language),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => RepaintBoundary(
      key: capture,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: child!,
      ),
    ),
    home: Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: OnboardingSettingsView(
          isRefreshing: isRefreshing,
          repository: repo,
          onSaved: onSaved ?? () {},
        ),
      ),
    ),
  ),
);
Future<void> _advance(WidgetTester tester) async {
  final button = find.byKey(const Key('roadmapContinueButton'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}
