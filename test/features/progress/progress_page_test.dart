import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/progress/presentation/progress_page.dart';
import 'package:nexlingo/features/progress/presentation/widgets/progress_comparison_date.dart';
import 'package:nexlingo/features/progress/presentation/widgets/progress_history_chart.dart';
import 'package:nexlingo/features/progress/presentation/widgets/progress_mastery_dial.dart';
import 'package:nexlingo/features/progress/presentation/widgets/progress_segmented_control.dart';
import 'package:nexlingo/features/progress/presentation/widgets/progress_skeleton.dart';
import 'package:nexlingo/features/progress/presentation/widgets/progress_skill_link.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_host.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import '../../app/router/navigation_capture.dart';
import 'progress_fixtures.dart';

Future<void> pumpProgress(
  WidgetTester tester,
  ProgressFake repo, {
  double width = 390,
  double scale = 1,
  bool dark = false,
  String locale = 'en',
  GlobalKey? boundary,
  VoidCallback? onPlacement,
  ProgressView view = ProgressView.overview,
}) async {
  tester.view.physicalSize = Size(width, 850);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    initialLocation: view == ProgressView.overview
        ? AppRoutes.progress
        : '${AppRoutes.progress}/${view.name}',
    routes: [
      GoRoute(
        path: AppRoutes.progress,
        builder: (_, _) =>
            ProgressPage(repository: repo, onPlacementRequired: onPlacement),
      ),
      for (final detail in [
        ProgressView.activity,
        ProgressView.skills,
        ProgressView.milestones,
      ])
        GoRoute(
          path: '${AppRoutes.progress}/${detail.name}',
          builder: (_, state) => ProgressPage(
            repository: repo,
            view: detail,
            onPlacementRequired: onPlacement,
            initialSummary: state.extra is ProgressSummarySeed
                ? (state.extra! as ProgressSummarySeed).summary
                : null,
            initialProfile: state.extra is ProgressSummarySeed
                ? (state.extra! as ProgressSummarySeed).profile
                : null,
            initialHistory: state.extra is ProgressSummarySeed
                ? (state.extra! as ProgressSummarySeed).history
                : null,
          ),
        ),
      for (final route in [
        AppRoutes.progressVocabulary,
        AppRoutes.progressPronunciation,
        AppRoutes.progressHistory,
        AppRoutes.speakingHistory,
        AppRoutes.vocabularyReview,
        AppRoutes.vocabulary,
        AppRoutes.pronunciationList,
        AppRoutes.speaking,
        AppRoutes.todayPlan,
      ])
        GoRoute(
          path: route,
          builder: (_, _) => Scaffold(body: Text('destination:$route')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => RepaintBoundary(
        key: boundary,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: AppNotificationHost(child: child!),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    240,
    scrollable: find.byType(Scrollable).first,
    maxScrolls: 50,
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (width, scale, dark) in [
    (390.0, 1.0, false),
    (320.0, 1.6, false),
    (320.0, 1.6, true),
  ]) {
    testWidgets('day detail shimmer matches content $width/$scale/$dark', (
      tester,
    ) async {
      final repo = ProgressFake();
      final history = await repo.history(ProgressRange.week);
      final pending = Completer<Result<LearningProgressHistory>>();
      repo.pendingHistory[ProgressRange.week] = pending;
      final boundary = GlobalKey();
      await pumpProgress(
        tester,
        repo,
        view: ProgressView.activity,
        width: width,
        scale: scale,
        dark: dark,
        locale: 'vi',
        boundary: boundary,
      );
      await tester.pump(const Duration(milliseconds: 200));
      final placeholder = find.byKey(const Key('progressDayDetailsSkeleton'));
      await tester.ensureVisible(placeholder);
      await tester.pump();
      final placeholderSize = tester.getSize(placeholder);
      for (final key in [
        'progressPreviousDaySkeleton',
        'progressNextDaySkeleton',
        'progressStudyTodaySkeleton',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget);
      }
      final card = tester.widget<NexLingoCard>(placeholder);
      expect(card.borderRadius, BorderRadius.circular(AppRadius.xLarge));
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'rhythm-detail-loading-$width-$scale-$dark',
      );
      pending.complete(history);
      await tester.pumpAndSettle();
      expect(placeholder, findsNothing);
      final details = find.byKey(const Key('progressDayDetails'));
      await reveal(tester, details);
      expect(tester.getSize(details).width, placeholderSize.width);
      if (scale == 1) {
        expect(
          tester.getSize(details).height,
          closeTo(placeholderSize.height, 24),
        );
      }
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'rhythm-detail-loaded-$width-$scale-$dark',
      );
    });
  }

  for (final (key, icon, route) in [
    (
      'progressVocabulary',
      CupertinoIcons.square_stack,
      AppRoutes.progressVocabulary,
    ),
    (
      'progressPronunciation',
      CupertinoIcons.mic,
      AppRoutes.progressPronunciation,
    ),
    ('progressSpeaking', CupertinoIcons.chat_bubble, AppRoutes.speakingHistory),
  ]) {
    testWidgets('compact report $key has a distinct icon and keeps its route', (
      tester,
    ) async {
      await pumpProgress(
        tester,
        ProgressFake(),
        view: ProgressView.skills,
        width: 320,
        scale: 1.8,
        locale: 'vi',
        dark: true,
      );
      await tester.pumpAndSettle();
      final link = find.byKey(Key(key));
      await reveal(tester, link);
      expect(
        find.descendant(of: link, matching: find.byIcon(icon)),
        findsOneWidget,
      );
      for (final item in tester.widgetList<Icon>(
        find.descendant(of: link, matching: find.byType(Icon)),
      )) {
        expect(item.color, Theme.of(tester.element(link)).colorScheme.primary);
      }
      expect(
        find.descendant(of: link, matching: find.byType(Container)),
        findsNothing,
      );
      expect(tester.getSize(link).height, greaterThanOrEqualTo(56));
      expect(tester.getRect(link).right, lessThanOrEqualTo(320));
      expect(
        find.descendant(of: link, matching: find.byType(NexLingoCard)),
        findsNothing,
      );
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.text('destination:$route'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  setUpAll(loadNavigationCaptureFonts);
  tearDown(AppNotification.removeCurrent);
  testWidgets('six study links use distinct simple blue icons', (tester) async {
    final boundary = GlobalKey();
    await pumpProgress(
      tester,
      ProgressFake(),
      view: ProgressView.skills,
      locale: 'vi',
      boundary: boundary,
    );
    await tester.pumpAndSettle();
    const icons = {
      'progressVocabulary': CupertinoIcons.square_stack,
      'progressPronunciation': CupertinoIcons.mic,
      'progressSpeaking': CupertinoIcons.chat_bubble,
      'progress-reading': CupertinoIcons.doc_text,
      'progress-listening': CupertinoIcons.headphones,
      'progress-grammar': CupertinoIcons.textformat_abc,
    };
    expect(icons.values.toSet(), hasLength(6));
    for (final entry in icons.entries) {
      final link = find.byKey(Key(entry.key));
      await reveal(tester, link);
      final icon = tester.widget<Icon>(
        find.descendant(of: link, matching: find.byIcon(entry.value)),
      );
      expect(icon.size, 22);
      expect(icon.color, Theme.of(tester.element(link)).colorScheme.primary);
      expect(
        find.descendant(of: link, matching: find.byType(Container)),
        findsNothing,
      );
    }
    await captureNavigation(tester, boundary, 'simple-study-icons');
    expect(tester.takeException(), isNull);
  });
  testWidgets('rhythm uses equal range tabs and a pill metric switch', (
    tester,
  ) async {
    final repo = ProgressFake();
    await pumpProgress(tester, repo, view: ProgressView.activity);
    await tester.pumpAndSettle();
    final tabs = [
      for (final range in ProgressRange.values)
        tester.getRect(find.byKey(Key('progressRange-${range.apiValue}'))),
    ];
    for (final rect in tabs) {
      expect(rect.width, closeTo(tabs.first.width, .01));
      expect(rect.top, tabs.first.top);
      expect(rect.height, greaterThanOrEqualTo(48));
    }
    await tester.tap(find.byKey(const Key('progressRange-7d')));
    await tester.pumpAndSettle();
    expect(repo.historyCalls, [ProgressRange.week]);
    final metric = tester.widget<ProgressSegmentedControl<bool>>(
      find.byKey(const Key('progressMetricControl')),
    );
    expect(metric.pill, isTrue);
    await tester.tap(find.text('Mastery'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ProgressSegmentedControl<bool>>(
            find.byKey(const Key('progressMetricControl')),
          )
          .selected,
      isFalse,
    );
    expect(repo.historyCalls, [ProgressRange.week]);
    expect(tester.takeException(), isNull);
  });
  testWidgets('rhythm details select actual days and open today plan', (
    tester,
  ) async {
    await pumpProgress(tester, ProgressFake(), view: ProgressView.activity);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progressHistoryChartCard')), findsOneWidget);
    expect(find.text('Highest: 22 min'), findsOneWidget);
    final next = find.byKey(const Key('progressNextDay'));
    await reveal(tester, next);
    expect(tester.widget<IconButton>(next).onPressed, isNull);
    final previous = find.byKey(const Key('progressPreviousDay'));
    await tester.tap(previous);
    await tester.pumpAndSettle();
    final details = find.byKey(const Key('progressDayDetails'));
    expect(
      find.descendant(of: details, matching: find.text('2 min')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: details, matching: find.text('8 activities')),
      findsOneWidget,
    );
    expect(tester.widget<IconButton>(next).onPressed, isNotNull);
    final study = find.byKey(const Key('progressStudyToday'));
    await reveal(tester, study);
    await tester.tap(study);
    await tester.pumpAndSettle();
    expect(find.text('destination:${AppRoutes.todayPlan}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('rhythm cards support small screens with large text', (
    tester,
  ) async {
    await pumpProgress(
      tester,
      ProgressFake(),
      view: ProgressView.activity,
      width: 320,
      scale: 2,
      locale: 'vi',
      dark: true,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final study = find.byKey(const Key('progressStudyToday'));
    await reveal(tester, study);
    expect(study.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final largeText in [false, true]) {
    testWidgets(
      'skill sheet has structured evidence and accessible exits (large: $largeText)',
      (tester) async {
        await pumpProgress(
          tester,
          ProgressFake(),
          view: ProgressView.skills,
          width: largeText ? 320 : 390,
          scale: largeText ? 2 : 1,
          dark: largeText,
        );
        await tester.pumpAndSettle();
        final tile = find.byKey(const Key('progressSkill-vocabulary'));
        await reveal(tester, tile);
        await tester.tap(tile);
        await tester.pumpAndSettle();
        final sheet = find.byKey(const Key('progressSkillSheet'));
        expect(sheet, findsOneWidget);
        expect(
          find.descendant(
            of: sheet,
            matching: find.text('54.56 / 100', findRichText: true),
          ),
          findsOneWidget,
        );
        final evidence = find.byKey(const Key('progressEvidenceCount'));
        expect(
          find.descendant(of: evidence, matching: find.text('14')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('progressSkillSheetClose')).hitTestable(),
          findsOneWidget,
        );
        final report = find.byKey(const Key('progressSkillSheetReport'));
        expect(report.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(report);
        await tester.pumpAndSettle();
        expect(
          find.text('destination:${AppRoutes.progressVocabulary}'),
          findsOneWidget,
        );
        expect(sheet, findsNothing);
      },
    );
  }
  testWidgets('milestones footer stays pinned and opens today plan', (
    tester,
  ) async {
    final repo = ProgressFake()
      ..awards = LearningMilestones(
        upcoming: [
          for (var i = 1; i <= 8; i++)
            LearningMilestone(
              type: 'ACTIVITY_COUNT',
              key: '${i * 10}',
              current: 2,
              target: i * 10.0,
              percent: 20 / i,
            ),
        ],
      );
    await pumpProgress(tester, repo, view: ProgressView.milestones);
    await tester.pumpAndSettle();
    final button = find.byKey(const Key('progressMilestonesContinue'));
    final position = tester.getRect(button);
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.getRect(button), position);
    expect(button.hitTestable(), findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('destination:${AppRoutes.todayPlan}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('milestones deduplicate snapshots and preserve achieved status', (
    tester,
  ) async {
    final repo = ProgressFake()
      ..awards = const LearningMilestones(
        upcoming: [
          LearningMilestone(
            type: 'SKILL_MASTERY',
            key: 'VOCABULARY:60',
            current: 58,
            target: 60,
            percent: 96.67,
          ),
          LearningMilestone(
            type: 'SKILL_MASTERY',
            key: 'VOCABULARY:60',
            current: 58,
            target: 60,
            percent: 96.67,
          ),
          LearningMilestone(
            type: 'STREAK',
            key: '7',
            current: 0,
            target: 7,
            percent: 0,
          ),
        ],
        achieved: [LearningMilestone(type: 'STREAK', key: '7', target: 7)],
      );
    await pumpProgress(tester, repo, view: ProgressView.milestones);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progressMilestone-STREAK|7')), findsNothing);
    final tile = find.byKey(
      const Key('progressMilestone-SKILL_MASTERY|VOCABULARY:60'),
    );
    expect(tile, findsOneWidget);
    await reveal(tester, tile);
    final bar = tester.widget<LinearProgressIndicator>(
      find.descendant(of: tile, matching: find.byType(LinearProgressIndicator)),
    );
    expect(bar.value, closeTo(.9667, .0001));
    await tester.tap(find.text('Learn now'));
    await tester.pumpAndSettle();
    expect(find.text('destination:${AppRoutes.vocabulary}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('milestones handle large text and keep footer above content', (
    tester,
  ) async {
    await pumpProgress(
      tester,
      ProgressFake(),
      view: ProgressView.milestones,
      width: 320,
      scale: 2,
      dark: true,
      locale: 'vi',
    );
    await tester.pumpAndSettle();
    final group = find.byKey(const Key('progressAchievedGroup'));
    await reveal(tester, group);
    final button = find.byKey(const Key('progressMilestonesContinue'));
    expect(button.hitTestable(), findsOneWidget);
    expect(
      tester.getBottomRight(group).dy,
      lessThanOrEqualTo(tester.getTopLeft(button).dy),
    );
    expect(tester.takeException(), isNull);
  });
  for (final dark in [false, true]) {
    testWidgets(
      'skill surfaces and trend colors are consistent (dark: $dark)',
      (tester) async {
        await pumpProgress(
          tester,
          ProgressFake(),
          view: ProgressView.skills,
          dark: dark,
        );
        await tester.pumpAndSettle();
        Color? background;
        for (final skill in [
          'vocabulary',
          'pronunciation',
          'speaking',
          'listening',
          'reading',
          'grammar',
        ]) {
          final tile = find.byKey(Key('progressSkill-$skill'));
          await reveal(tester, tile);
          final card = tester.widget<NexLingoCard>(tile);
          background ??= card.color;
          expect(card.color, background);
          if (skill == 'vocabulary' || skill == 'pronunciation') {
            final up = skill == 'vocabulary';
            final context = tester.element(tile);
            final l = AppLocalizations.of(context);
            final color = up
                ? context.appColors.success
                : Theme.of(context).colorScheme.error;
            final icon = tester.widget<Icon>(
              find.descendant(
                of: tile,
                matching: find.byIcon(
                  up ? Icons.trending_up : Icons.trending_down,
                ),
              ),
            );
            final label = tester.widget<Text>(
              find.descendant(
                of: tile,
                matching: find.text(up ? l.progressUp : l.progressDown),
              ),
            );
            expect(icon.color, color);
            expect(label.style!.color, color);
          }
        }
        final report = find.byKey(const Key('progressVocabulary'));
        await reveal(tester, report);
        expect(tester.widget(report), isA<ProgressSkillLink>());
        final icon = tester.widget<Icon>(
          find.descendant(
            of: report,
            matching: find.byIcon(CupertinoIcons.square_stack),
          ),
        );
        expect(
          icon.color,
          Theme.of(tester.element(report)).colorScheme.primary,
        );
        expect(
          find.descendant(of: report, matching: find.byType(NexLingoCard)),
          findsNothing,
        );
        expect(
          find.descendant(of: report, matching: find.byType(Container)),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('focus opens pronunciation practice, not its mastery report', (
    tester,
  ) async {
    await pumpProgress(tester, ProgressFake(), view: ProgressView.skills);
    await tester.pumpAndSettle();
    final focus = find.byKey(const Key('progressFocus-pronunciation'));
    await reveal(tester, focus);
    expect(find.text('Changes & Focus'), findsOneWidget);
    final header = find.byKey(const Key('progressChangesHeader'));
    expect(tester.widget(header), isA<Row>());
    final date = find.descendant(
      of: header,
      matching: find.byType(ProgressComparisonDate),
    );
    expect(date, findsOneWidget);
    expect(
      tester.getCenter(find.text('Changes & Focus')).dy,
      closeTo(tester.getCenter(date).dy, 1),
    );
    final surface = tester.widget<DecoratedBox>(
      find.byKey(const Key('progressChangesSurface')),
    );
    expect(
      (surface.decoration as BoxDecoration).borderRadius,
      BorderRadius.circular(AppRadius.large),
    );
    final down = find.byKey(const Key('progressChange-pronunciation'));
    expect(
      find.descendant(
        of: down,
        matching: find.byIcon(Icons.keyboard_arrow_down),
      ),
      findsOneWidget,
    );
    final delta = tester.widget<Text>(
      find.descendant(of: down, matching: find.text('-1.68 points')),
    );
    expect(
      delta.style!.color,
      Theme.of(tester.element(down)).colorScheme.error,
    );
    await tester.tap(focus);
    await tester.pumpAndSettle();
    expect(
      find.text('destination:${AppRoutes.pronunciationList}'),
      findsOneWidget,
    );
    expect(
      find.text('destination:${AppRoutes.progressPronunciation}'),
      findsNothing,
    );
  });
  for (final view in [ProgressView.overview, ProgressView.skills]) {
    testWidgets(
      '${view.name} renders radial mastery dial, asymmetric hero, and calendar comparison',
      (tester) async {
        await pumpProgress(tester, ProgressFake(), view: view);
        await tester.pumpAndSettle();
        final hero = find.byKey(const Key('progressOverviewCard'));
        if (view == ProgressView.overview) {
          expect(hero, findsNothing);
          expect(find.byKey(const Key('progressLeague')), findsOneWidget);
          return;
        }
        expect(
          find.descendant(of: hero, matching: find.byType(Image)),
          findsNothing,
        );
        final dialFinder = find.descendant(
          of: hero,
          matching: find.byKey(const Key('progressMasteryDial')),
        );
        expect(dialFinder, findsOneWidget);
        final dial = tester.widget<ProgressMasteryDial>(dialFinder);
        expect(dial.cefr, 'A2');
        expect(dial.mastery, 54.51);
        final dialRect = tester.getRect(dialFinder);
        final contentRect = tester.getRect(
          find.byKey(const Key('progressAbilityContent')),
        );
        expect(dialRect.right, lessThanOrEqualTo(contentRect.left));
        final level = tester.widget<Text>(
          find.descendant(of: hero, matching: find.text('A2')),
        );
        expect(level.style!.fontSize, view == ProgressView.overview ? 36 : 30);
        expect(
          find.descendant(of: hero, matching: find.text('54.51 / 100')),
          findsOneWidget,
        );
        final comparison = find.byType(ProgressComparisonDate);
        await reveal(tester, comparison);
        expect(
          find.descendant(
            of: comparison,
            matching: find.byIcon(Icons.calendar_today_outlined),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'overview renders all six supported skills, proportional 7-day bars, and live header status',
    (tester) async {
      final repo = ProgressFake()
        ..overview = const LearningProgressSummary(
          cefr: 'B1',
          overallMastery: 62.4,
          streak: 5,
          studiedToday: true,
          todayMinutes: 18,
        );
      await pumpProgress(tester, repo);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('progressPinnedHeader')),
          matching: find.text('Studied'),
        ),
        findsOneWidget,
      );
      expect(find.text('5 day streak'), findsOneWidget);
      expect(find.text('18 min'), findsOneWidget);
      expect(find.text('Minutes today'), findsOneWidget);

      final peakBar = tester.getSize(
        find.byKey(const Key('progressDay-2026-10-17')),
      );
      final shortBar = tester.getSize(
        find.byKey(const Key('progressDay-2026-10-18')),
      );
      final unstudiedBar = tester.getSize(
        find.byKey(const Key('progressDay-2026-10-19')),
      );
      expect(peakBar.height, greaterThan(shortBar.height));
      expect(shortBar.height, greaterThan(unstudiedBar.height));

      for (final skill in const [
        'vocabulary',
        'pronunciation',
        'speaking',
        'listening',
        'reading',
        'grammar',
      ]) {
        final row = find.byKey(Key('progressPreviewSkill-$skill'));
        await reveal(tester, row);
        expect(row, findsOneWidget);
      }
      expect(
        find.descendant(
          of: find.byKey(const Key('progressPreviewSkill-grammar')),
          matching: find.text('75 / 100'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'synchronized shimmer scope coordinates cold load and respects reduced motion',
    (tester) async {
      final repo = ProgressFake()
        ..pendingSummary = Completer()
        ..pendingProfile = Completer()
        ..pendingHistory[ProgressRange.week] = Completer();
      await pumpProgress(tester, repo);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(ProgressShimmerScope), findsOneWidget);
      final scope = tester.widget<ProgressShimmerScope>(
        find.byType(ProgressShimmerScope),
      );
      expect(scope.enabled, isTrue);
      for (final skeleton in tester.elementList(
        find.byType(NexLingoSkeleton),
      )) {
        expect(TickerMode.valuesOf(skeleton).enabled, isFalse);
      }

      repo.pendingSummary!.complete(Result.success(repo.overview));
      repo.pendingProfile!.complete(Result.success(repo.learner));
      repo.pendingHistory[ProgressRange.week]!.complete(
        const Result.success(
          LearningProgressHistory(
            range: ProgressRange.week,
            timezone: 'Asia/Ho_Chi_Minh',
            days: [],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ProgressShimmerScope>(find.byType(ProgressShimmerScope))
            .enabled,
        isFalse,
      );

      // Verify reduced-motion accessibility renders cleanly without exceptions.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ProgressShimmerScope(
                child: ListView(
                  children: const [
                    ProgressSkeleton(kind: ProgressSkeletonKind.ability),
                    ProgressSkeleton(kind: ProgressSkeletonKind.activity),
                    ProgressSkeleton(kind: ProgressSkeletonKind.skills),
                    ProgressSkeleton(kind: ProgressSkeletonKind.milestones),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'empty and missing optional fields render truthful placeholders without fake zeros',
    (tester) async {
      final repo = ProgressFake()
        ..overview = const LearningProgressSummary()
        ..learner = LearnerProfile(
          cefrSource: LearnerEvidenceSource.unknown,
          skills: const [],
        );
      await pumpProgress(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text('0 / 100'), findsNothing);
      expect(find.byKey(const Key('progressMasteryDial')), findsNothing);
      await reveal(tester, find.byKey(const Key('progressMilestonesEntry')));
      expect(
        find.text('Your milestones will appear as you learn.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  for (final view in ProgressView.values) {
    testWidgets('${view.name} uses shaped placeholders only on cold load', (
      tester,
    ) async {
      final repo = ProgressFake()
        ..pendingSummary = Completer()
        ..pendingProfile = Completer()
        ..pendingMilestones = Completer()
        ..pendingHistory[ProgressRange.week] = Completer();
      final boundary = GlobalKey();
      await pumpProgress(tester, repo, view: view, boundary: boundary);
      await tester.pump(const Duration(milliseconds: 200));
      await captureNavigation(
        tester,
        boundary,
        'progress-loading-${view.name}',
      );
      expect(find.byType(NexLingoSkeleton), findsWidgets);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      if (view == ProgressView.milestones) {
        expect(
          find.byKey(const Key('progressMilestonesContinue')).hitTestable(),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('progressSkeleton-milestoneDetail')),
          findsOneWidget,
        );
      }
      repo.pendingSummary!.complete(Result.success(repo.overview));
      repo.pendingProfile!.complete(Result.success(repo.learner));
      repo.pendingMilestones!.complete(Result.success(repo.awards));
      repo.pendingHistory[ProgressRange.week]!.complete(
        const Result.success(
          LearningProgressHistory(
            range: ProgressRange.week,
            timezone: 'Asia/Ho_Chi_Minh',
            days: [],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NexLingoSkeleton), findsNothing);
      if (view == ProgressView.activity) {
        expect(find.byKey(const Key('progressHistory')), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'overview shows real previews and reuses loaded data in skill reports',
    (tester) async {
      final repo = ProgressFake();
      await pumpProgress(tester, repo);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('progressOverviewCard')), findsNothing);
      expect(find.text('2 day streak'), findsOneWidget);
      final top = tester.getTopLeft(
        find.byKey(const Key('progressPinnedHeader')),
      );
      expect(find.byType(ProgressHistoryChart), findsNothing);
      expect(find.byKey(const Key('progressSkill-vocabulary')), findsNothing);
      expect(find.text('Changes & Focus'), findsNothing);
      await reveal(tester, find.byKey(const Key('progressMilestonesEntry')));
      expect(
        tester.getTopLeft(find.byKey(const Key('progressPinnedHeader'))),
        top,
      );
      expect(repo.profileCalls, 1);
      expect(repo.milestoneCalls, 0);
      expect(repo.historyCalls, [ProgressRange.week]);
      await reveal(tester, find.byKey(const Key('progressSkillsEntry')));
      await tester.tap(find.byKey(const Key('progressSkillsEntry')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('progressSpeaking')));
      await tester.tap(find.byKey(const Key('progressSpeaking')));
      await tester.pumpAndSettle();
      expect(
        find.text('destination:${AppRoutes.speakingHistory}'),
        findsOneWidget,
      );
      expect(repo.profileCalls, 1);
      expect(repo.summaryCalls, 1);
      expect(repo.milestoneCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'missing speaking is not zero; placement skills have no practice trend',
    (tester) async {
      await pumpProgress(tester, ProgressFake(), view: ProgressView.skills);
      await tester.pumpAndSettle();
      final speaking = find.byKey(const Key('progressSkill-speaking'));
      await reveal(tester, speaking);
      expect(
        find.descendant(of: speaking, matching: find.text('No assessment yet')),
        findsOneWidget,
      );
      final grammar = find.byKey(const Key('progressSkill-grammar'));
      await reveal(tester, grammar);
      expect(
        find.descendant(
          of: grammar,
          matching: find.text('Placement assessment'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: grammar, matching: find.text('Stable')),
        findsNothing,
      );
      await tester.tap(grammar);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('progressEvidenceCount')),
          matching: find.text('0'),
        ),
        findsOneWidget,
      );
      expect(find.text('View details'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('overview previews use days, real scores and point milestones', (
    tester,
  ) async {
    await pumpProgress(tester, ProgressFake());
    await tester.pumpAndSettle();
    expect(find.text('Studied on 3 days in the last 7 days'), findsNothing);
    final skills = find.byKey(const Key('progressSkillsEntry'));
    await reveal(tester, skills);
    expect(
      find.descendant(of: skills, matching: find.text('+4.56')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: skills, matching: find.text('-1.68')),
      findsOneWidget,
    );
    final speaking = find.byKey(const Key('progressPreviewSkill-speaking'));
    expect(
      find.descendant(of: speaking, matching: find.text('No assessment yet')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: speaking,
        matching: find.byType(LinearProgressIndicator),
      ),
      findsNothing,
    );
    final milestone = find.byKey(const Key('progressMilestonesEntry'));
    await reveal(tester, milestone);
    for (final text in ['54.56', '60', '90.93%']) {
      expect(
        find.descendant(of: milestone, matching: find.text(text)),
        findsOneWidget,
      );
    }
    expect(find.textContaining('words learned'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'opening activity reuses the preview history without a second read',
    (tester) async {
      final repo = ProgressFake();
      await pumpProgress(tester, repo);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('progressActivityEntry')));
      await tester.pumpAndSettle();
      expect(find.byType(ProgressHistoryChart), findsOneWidget);
      expect(repo.historyCalls, [ProgressRange.week]);
      expect(repo.profileCalls, 1);
      expect(repo.summaryCalls, 1);
    },
  );
  testWidgets('milestones load on demand and reuse the overview summary', (
    tester,
  ) async {
    final repo = ProgressFake();
    await pumpProgress(tester, repo);
    await tester.pumpAndSettle();
    final entry = find.byKey(const Key('progressMilestonesEntry'));
    await reveal(tester, entry);
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
    final offset = scroll.position.pixels;
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(repo.summaryCalls, 1);
    expect(repo.milestoneCalls, 1);
    expect(repo.profileCalls, 1);
    expect(repo.historyCalls, [ProgressRange.week]);
    expect(find.text('Achieved'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progressPinnedHeader')), findsOneWidget);
    expect(scroll.position.pixels, offset);
    expect(find.text('Achieved'), findsNothing);
  });
  testWidgets(
    'activity error retries history only and direct Back returns to overview',
    (tester) async {
      final repo = ProgressFake()..historyFailure = progressNetworkFailure;
      await pumpProgress(tester, repo, view: ProgressView.activity);
      await tester.pumpAndSettle();
      expect(AppNotification.listenable.value, isNotNull);
      repo.historyFailure = null;
      expect(AppNotification.listenable.value!.onAction, isNull);
      await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();
      expect(repo.historyCalls, [ProgressRange.week, ProgressRange.week]);
      expect(repo.summaryCalls, 0);
      expect(repo.profileCalls, 0);
      expect(find.byType(ProgressHistoryChart), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('progressPinnedHeader')), findsOneWidget);
      expect(repo.summaryCalls, 1);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'selecting range requests history only and day selection exposes numbers',
    (tester) async {
      final repo = ProgressFake();
      await pumpProgress(tester, repo, view: ProgressView.activity);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('progressRange-30d')));
      await tester.pumpAndSettle();
      expect(repo.historyCalls, [ProgressRange.week, ProgressRange.month]);
      expect(repo.summaryCalls, 0);
      expect(repo.profileCalls, 0);
      await reveal(tester, find.byTooltip('Previous page'));
      await tester.tap(find.byTooltip('Previous page'));
      await tester.pumpAndSettle();
      expect(find.text('2 min'), findsOneWidget);
      expect(find.text('8 activities'), findsOneWidget);
    },
  );
  testWidgets(
    'mastery mode survives range changes and pre-learning dates are not zero',
    (tester) async {
      await pumpProgress(tester, ProgressFake(), view: ProgressView.activity);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mastery'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('progressRange-30d')));
      await tester.pumpAndSettle();
      final mode = tester.widget<ProgressSegmentedControl<bool>>(
        find.byType(ProgressSegmentedControl<bool>),
      );
      expect(mode.selected, false);
      final chart = find.byKey(const Key('progressChart'));
      await tester.tapAt(tester.getTopLeft(chart) + const Offset(4, 60));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ProgressHistoryChart),
          matching: find.text('No assessment yet'),
        ),
        findsOneWidget,
      );
      expect(find.text('0 / 100'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'partial failure uses shared banner and only retries failed section',
    (tester) async {
      final repo = ProgressFake()..summaryFailure = progressNetworkFailure;
      await pumpProgress(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text('private backend error'), findsNothing);
      expect(find.byKey(const Key('progressSkillsEntry')), findsOneWidget);
      expect(AppNotification.listenable.value, isNotNull);
      repo.summaryFailure = null;
      expect(AppNotification.listenable.value!.onAction, isNull);
      await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();
      expect(find.text('2 day streak'), findsOneWidget);
      expect(repo.summaryCalls, 2);
      expect(repo.profileCalls, 1);
    },
  );
  testWidgets('refresh keeps data visible and pending disposal is safe', (
    tester,
  ) async {
    final repo = ProgressFake();
    await pumpProgress(tester, repo);
    await tester.pumpAndSettle();
    repo.pendingSummary = Completer();
    final refresh = tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pump();
    expect(find.text('2 day streak'), findsOneWidget);
    expect(find.byType(NexLingoSkeleton), findsNothing);
    expect(
      tester
          .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .every((indicator) => indicator.value != null),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox());
    repo.pendingSummary!.complete(Result.success(repo.overview));
    await tester.runAsync(() => refresh);
    expect(tester.takeException(), isNull);
  });
  testWidgets('5017 shows placement recovery rather than fake zero progress', (
    tester,
  ) async {
    var opened = false;
    final repo = ProgressFake()
      ..summaryFailure = const AppFailure(
        code: AppErrorCode.validation,
        message: 'placement',
        cause: ProgressFailureDetails(5017),
      );
    await pumpProgress(tester, repo, onPlacement: () => opened = true);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progressChart')), findsNothing);
    await tester.tap(find.text('Start placement test'));
    expect(opened, isTrue);
  });
  testWidgets(
    'null comparison and milestone do not invent changes or achievements',
    (tester) async {
      final repo = ProgressFake()
        ..overview = const LearningProgressSummary()
        ..awards = const LearningMilestones();
      await pumpProgress(tester, repo, view: ProgressView.milestones);
      await tester.pumpAndSettle();
      expect(find.text('Changes & Focus'), findsNothing);
      expect(
        find.text('Your milestones will appear as you learn.'),
        findsOneWidget,
      );
    },
  );
  for (final config in [
    (390.0, 1.0, false, 'vi'),
    (320.0, 2.0, false, 'en'),
    (430.0, 1.6, true, 'vi'),
    (720.0, 1.0, false, 'en'),
  ]) {
    testWidgets('render progress ${config.toString()}', (tester) async {
      final boundary = GlobalKey();
      await pumpProgress(
        tester,
        ProgressFake(),
        width: config.$1,
        scale: config.$2,
        dark: config.$3,
        locale: config.$4,
        boundary: boundary,
      );
      await tester.pumpAndSettle();
      await captureNavigation(
        tester,
        boundary,
        'progress-new-${config.$1}-${config.$2}-${config.$4}-top',
      );
      for (final detail in ['Activity', 'Skills', 'Milestones']) {
        final entry = find.byKey(Key('progress${detail}Entry'));
        await reveal(tester, entry);
        for (final element in find.byType(RichText).evaluate()) {
          final paragraph = element.renderObject! as RenderParagraph;
          expect(
            paragraph.didExceedMaxLines,
            isFalse,
            reason: 'Overview: ${paragraph.text.toPlainText()}',
          );
        }
        await captureNavigation(
          tester,
          boundary,
          'progress-preview-${config.$1}-${config.$2}-${config.$4}-$detail',
        );
        await tester.tapAt(tester.getTopLeft(entry) + const Offset(24, 24));
        await tester.pumpAndSettle();
        for (final element in find.byType(RichText).evaluate()) {
          expect(
            (element.renderObject! as RenderParagraph).didExceedMaxLines,
            isFalse,
            reason:
                '$detail: ${(element.renderObject! as RenderParagraph).text.toPlainText()}',
          );
        }
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'progress-layered-${config.$1}-${config.$2}-${config.$4}-$detail',
        );
        if (detail == 'Skills') {
          await reveal(tester, find.byKey(const Key('progressSpeaking')));
          await captureNavigation(
            tester,
            boundary,
            'progress-skills-details-${config.$1}-${config.$2}-${config.$4}',
          );
          expect(tester.takeException(), isNull);
        }
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }
    });
  }
}
