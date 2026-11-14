import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_pages.dart';
import 'package:nexlingo/features/learning/domain/learning_module_type.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_module_destination.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_page.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_module_card.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_skeleton.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_summary.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../final_assessment/final_assessment_fixtures.dart';

const _active = OnboardingRoadmapModule(
  moduleKey: 'vocab',
  title: 'Daily routines and habits',
  topicId: 9,
  kind: RoadmapModuleKind.vocabulary,
  itemCount: 15,
  cefrLevel: 'A2',
  status: RoadmapModuleStatus.inProgress,
  doneCount: 2,
  totalCount: 15,
  progressPercent: 64,
);

RoadmapProgress _progress() => RoadmapProgress(
  cefrLevel: 'A2',
  percentCompleted: 35,
  currentWeek: 2,
  nextSuggestedModule: 'Daily routines and habits',
  milestones: const [
    OnboardingMilestone(
      weekNumber: 3,
      modules: [
        OnboardingRoadmapModule(
          title: 'Locked conversation',
          kind: RoadmapModuleKind.speaking,
          status: RoadmapModuleStatus.locked,
        ),
        OnboardingRoadmapModule(
          title: 'Second locked conversation',
          kind: RoadmapModuleKind.speaking,
          status: RoadmapModuleStatus.locked,
        ),
      ],
    ),
    OnboardingMilestone(
      weekNumber: 1,
      modules: [
        OnboardingRoadmapModule(
          title: 'Completed words',
          kind: RoadmapModuleKind.vocabulary,
          status: RoadmapModuleStatus.completed,
          itemCount: 40,
        ),
        OnboardingRoadmapModule(
          title: 'More completed words',
          kind: RoadmapModuleKind.vocabulary,
          status: RoadmapModuleStatus.completed,
        ),
      ],
    ),
    OnboardingMilestone(
      weekNumber: 2,
      title: 'Repeated week title',
      description: 'Repeated week description',
      modules: [
        _active,
        OnboardingRoadmapModule(
          title: 'Current pronunciation',
          kind: RoadmapModuleKind.pronunciation,
          status: RoadmapModuleStatus.available,
        ),
      ],
    ),
  ],
);

Widget _app(
  Widget child, {
  String locale = 'vi',
  double scale = 1,
  GlobalKey? boundary,
  bool dark = false,
}) => MaterialApp(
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
  home: child,
);

void main() {
  testWidgets(
    'backend accessible future-week lessons are not locked by mobile',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      final repo = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            currentWeek: 1,
            milestones: const [
              OnboardingMilestone(
                weekNumber: 2,
                modules: [
                  OnboardingRoadmapModule(
                    title: 'Reading lesson',
                    type: 'READING',
                    isAccessible: true,
                    status: RoadmapModuleStatus.available,
                  ),
                  OnboardingRoadmapModule(
                    title: 'Listening lesson',
                    type: 'LISTENING',
                    isAccessible: true,
                    status: RoadmapModuleStatus.unknown,
                  ),
                  OnboardingRoadmapModule(
                    title: 'Grammar lesson',
                    type: 'GRAMMAR',
                    isAccessible: false,
                    status: RoadmapModuleStatus.available,
                  ),
                  OnboardingRoadmapModule(
                    title: 'Future lesson',
                    type: 'FUTURE_TYPE',
                    isAccessible: true,
                    status: RoadmapModuleStatus.available,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(
        _app(RoadmapPage(repository: repo), boundary: boundary),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('roadmapModuleContinue')), findsNWidgets(2));
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      expect(find.text('Future lesson'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, boundary, 'roadmap-dynamic-types');
    },
  );
  tearDown(AppNotification.removeCurrent);
  setUpAll(loadNavigationCaptureFonts);
  setUp(() {
    final dispatcher =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
  });

  for (final (width, scale, locale, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.6, 'vi', false),
    (320.0, 2.0, 'en', false),
    (430.0, 1.0, 'vi', true),
  ]) {
    testWidgets(
      'summary hierarchy and compact previews $width/$scale/$locale/$dark',
      (tester) async {
        tester.view.physicalSize = Size(width, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        final repo = FakeOnboardingRepository(
          progressLoader: () async => Result.success(_progress()),
        );
        await tester.pumpWidget(
          _app(
            RoadmapPage(repository: repo),
            locale: locale,
            scale: scale,
            dark: dark,
            boundary: boundary,
          ),
        );
        await tester.pumpAndSettle();
        final identity = tester.getRect(
          find.byKey(const Key('roadmapSummaryIdentity')),
        );
        final progress = tester.getRect(
          find.byKey(const Key('roadmapSummaryProgress')),
        );
        final summary = tester.getRect(find.byType(RoadmapSummary));
        expect(progress.right, closeTo(summary.right - 16, .1));
        expect(identity.bottom, lessThan(progress.top));
        expect(progress.left, closeTo(summary.left + 16, .1));
        final title = locale == 'vi'
            ? 'Lộ trình cá nhân hóa'
            : 'Personalized roadmap';
        expect(tester.widget<Text>(find.text(title)).style!.fontSize, 24);
        if (locale == 'en') {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(title),
          );
          expect(
            paragraph.getBoxesForSelection(
              const TextSelection(baseOffset: 0, extentOffset: 12),
            ),
            hasLength(1),
          );
        }
        expect(
          find.textContaining('Repeated week title', skipOffstage: false),
          findsOneWidget,
        );
        expect(
          find.text('Repeated week description', skipOffstage: false),
          findsNothing,
        );
        expect(find.byType(TabBar), findsNothing);
        expect(find.text('Sắp tới'), findsNothing);
        expect(find.text('Xong'), findsNothing);
        await captureNavigation(
          tester,
          boundary,
          'roadmap-compact-$width-$scale-$locale-$dark',
        );
        if (width == 390) {
          expect(find.text('Current pronunciation'), findsOneWidget);
          await captureNavigation(tester, boundary, 'roadmap-expanded-390');
          await tester.tap(find.byKey(const ValueKey('roadmapWeek-2')));
          await tester.pumpAndSettle();
          expect(find.text('Current pronunciation'), findsNothing);
          await captureNavigation(tester, boundary, 'roadmap-collapsed-390');
        }
        await tester.scrollUntilVisible(
          find.text('Locked conversation'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byKey(const Key('roadmapSummaryIdentity'))),
          identity,
        );
        await captureNavigation(
          tester,
          boundary,
          'roadmap-upcoming-$width-$scale-$locale-$dark',
        );
        expect(find.text('Second locked conversation'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('empty weeks remain empty without fabricated preview cards', (
    tester,
  ) async {
    final repo = FakeOnboardingRepository(
      progressLoader: () async => Result.success(
        RoadmapProgress(
          currentWeek: 2,
          milestones: const [
            OnboardingMilestone(weekNumber: 1),
            OnboardingMilestone(weekNumber: 2),
            OnboardingMilestone(weekNumber: 3),
          ],
        ),
      ),
    );
    await tester.pumpWidget(_app(RoadmapPage(repository: repo)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('roadmapWeek-2')));
    await tester.pumpAndSettle();
    expect(find.byType(RoadmapModuleCard), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('week card title ellipsizes on one line with a rounder surface', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const title = 'Từ vựng: Cuộc sống thường ngày và giao tiếp trong công việc';
    final boundary = GlobalKey();
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: RoadmapModuleCard(
              module: const OnboardingRoadmapModule(
                title: title,
                kind: RoadmapModuleKind.vocabulary,
                status: RoadmapModuleStatus.available,
              ),
              onTap: () {},
            ),
          ),
        ),
        boundary: boundary,
      ),
    );
    await tester.pumpAndSettle();
    final label = tester.widget<Text>(find.text(title));
    expect(label.maxLines, 1);
    expect(label.overflow, TextOverflow.ellipsis);
    expect(label.softWrap, isFalse);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(title), matching: find.byType(RichText)),
    );
    expect(paragraph.didExceedMaxLines, isTrue);
    final card = find.byType(RoadmapModuleCard);
    final shape =
        tester
                .widget<Material>(
                  find
                      .descendant(of: card, matching: find.byType(Material))
                      .first,
                )
                .shape!
            as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(AppRadius.x2Large));
    expect(
      tester
          .widget<InkWell>(
            find.descendant(of: card, matching: find.byType(InkWell)).first,
          )
          .borderRadius,
      shape.borderRadius,
    );
    await captureNavigation(tester, boundary, 'roadmap-single-line-title');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'loading, backend summary, ordered weeks and authoritative module progress',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final pending = Completer<Result<RoadmapProgress>>();
      final repo = FakeOnboardingRepository(
        progressLoader: () => pending.future,
      );
      final boundary = GlobalKey();
      await tester.pumpWidget(
        _app(
          RepaintBoundary(
            key: boundary,
            child: RoadmapPage(repository: repo),
          ),
        ),
      );
      expect(find.byType(RoadmapSkeleton), findsOneWidget);
      final skeletonCards = find.descendant(
        of: find.byType(RoadmapSkeleton),
        matching: find.byType(NexLingoCard),
      );
      expect(skeletonCards, findsNWidgets(3));
      expect(tester.getSize(skeletonCards.first).height, greaterThan(80));
      expect(tester.getSize(skeletonCards.last).height, greaterThan(80));
      await captureNavigation(tester, boundary, 'roadmap-module-skeleton');
      pending.complete(Result.success(_progress()));
      await tester.pumpAndSettle();
      expect(find.text('Cấp độ A2'), findsWidgets);
      expect(find.textContaining('B1'), findsNothing);
      expect(find.text('35%'), findsOneWidget);
      expect(find.text('15 từ vựng · Cấp độ A2'), findsOneWidget);
      expect(find.text('2 / 15 đã hoàn thành'), findsNothing);
      expect(find.text('Bài 1'), findsOneWidget);
      expect(find.text('Bài 3'), findsOneWidget);
      expect(find.text('Bài 5'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('roadmapWeek-1'))).dy,
        lessThan(
          tester.getTopLeft(find.byKey(const ValueKey('roadmapWeek-2'))).dy,
        ),
      );
      expect(find.text('Chặng 2 · Đang học'), findsOneWidget);
      expect(find.textContaining('Chặng 1'), findsOneWidget);
      final header = tester.widget<Text>(
        find.byKey(const ValueKey('roadmapWeek-2')),
      );
      expect(header.style!.color, AppTheme.light().colorScheme.primary);
      expect(find.textContaining('MODULE'), findsNothing);
      expect(find.textContaining('Mở sau'), findsNothing);
      expect(find.textContaining('Repeated week title'), findsOneWidget);
      expect(find.text('Repeated week description'), findsNothing);
      expect(find.text('Second locked conversation'), findsNothing);
      expect(find.byType(RoadmapModuleCard), findsNWidgets(4));
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .35,
      );
      expect(repo.progressCallCount, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'weeks toggle independently without requests or shadows and survive refresh',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var progress = _progress();
      final repo = FakeOnboardingRepository(
        progressLoader: () async => Result.success(progress),
      );
      await tester.pumpWidget(_app(RoadmapPage(repository: repo)));
      await tester.pumpAndSettle();

      final currentWeek = find.byKey(const ValueKey('roadmapWeek-2'));
      final currentCard = find.byKey(const ValueKey('vocab'));
      expect(currentCard, findsOneWidget);
      expect(find.text('Current pronunciation'), findsOneWidget);
      expect(find.text('Completed words'), findsOneWidget);
      expect(find.text('More completed words'), findsNothing);
      final material = tester.widget<Material>(
        find.descendant(of: currentCard, matching: find.byType(Material)).first,
      );
      expect(material.elevation, 0);
      final headerInk = tester.widget<InkWell>(
        find.ancestor(of: currentWeek, matching: find.byType(InkWell)).first,
      );
      expect(headerInk.splashFactory, NoSplash.splashFactory);
      expect(headerInk.highlightColor, Colors.transparent);

      await tester.tap(currentWeek);
      await tester.pumpAndSettle();
      expect(currentCard, findsOneWidget);
      expect(find.text('Current pronunciation'), findsNothing);
      expect(find.text('Completed words'), findsOneWidget);
      expect(find.text('Locked conversation'), findsOneWidget);
      expect(repo.progressCallCount, 1);
      final collapsed = tester.widget<Semantics>(
        find
            .ancestor(
              of: currentWeek,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Semantics && widget.properties.expanded != null,
              ),
            )
            .first,
      );
      expect(collapsed.properties.expanded, isFalse);

      await tester.tap(find.byKey(const ValueKey('roadmapWeek-1')));
      await tester.pumpAndSettle();
      expect(find.text('Completed words'), findsOneWidget);
      expect(find.text('More completed words'), findsOneWidget);
      progress = RoadmapProgress(
        milestones: progress.milestones.reversed.toList(),
        currentWeek: 2,
      );
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(currentCard, findsOneWidget);
      expect(find.text('Current pronunciation'), findsNothing);
      expect(find.text('Completed words'), findsOneWidget);
      expect(find.text('More completed words'), findsOneWidget);
      expect(find.text('Locked conversation'), findsOneWidget);

      await tester.tap(currentWeek);
      await tester.pumpAndSettle();
      expect(currentCard, findsOneWidget);
      expect(find.text('Current pronunciation'), findsOneWidget);
      expect(find.text('Completed words'), findsOneWidget);
      expect(repo.progressCallCount, 2);

      progress = RoadmapProgress(
        roadmapVersion: 2,
        currentWeek: 2,
        milestones: progress.milestones,
      );
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(find.text('Completed words'), findsOneWidget);
      expect(find.text('More completed words'), findsNothing);
      expect(find.text('Current pronunciation'), findsOneWidget);
      expect(currentCard, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('whole header toggles current and past; upcoming stays closed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeOnboardingRepository(
      progressLoader: () async => Result.success(_progress()),
    );
    await tester.pumpWidget(_app(RoadmapPage(repository: repo)));
    await tester.pumpAndSettle();

    final current = find.byKey(const ValueKey('roadmapWeekToggle-2'));
    final past = find.byKey(const ValueKey('roadmapWeekToggle-1'));
    final upcoming = find.byKey(const ValueKey('roadmapWeekToggle-3'));
    expect(find.text('Current pronunciation'), findsOneWidget);
    expect(find.text('More completed words'), findsNothing);
    expect(find.text('Second locked conversation'), findsNothing);
    for (final header in [current, past]) {
      final rect = tester.getRect(header);
      expect(rect.height, greaterThanOrEqualTo(48));
      // Tap blank header space, the arrow side, and the label side twice each.
      for (final point in [
        rect.center,
        Offset(rect.right - 4, rect.center.dy),
        Offset(rect.left + 4, rect.center.dy),
      ]) {
        for (var tap = 0; tap < 2; tap++) {
          await tester.tapAt(point);
          await tester.pumpAndSettle();
          final expanded = header == current ? tap == 1 : tap == 0;
          expect(
            find.text(
              header == current
                  ? 'Current pronunciation'
                  : 'More completed words',
            ),
            expanded ? findsOneWidget : findsNothing,
          );
          expect(find.byKey(const ValueKey('vocab')), findsOneWidget);
          expect(find.text('Completed words'), findsOneWidget);
        }
      }
    }
    await tester.tap(upcoming);
    await tester.pumpAndSettle();
    expect(find.text('Locked conversation'), findsOneWidget);
    expect(find.text('Second locked conversation'), findsNothing);
    expect(tester.widget<InkWell>(upcoming).onTap, isNull);
    expect(repo.progressCallCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('single-module week retains the first card when toggled', (
    tester,
  ) async {
    final repo = FakeOnboardingRepository(
      progressLoader: () async => Result.success(
        RoadmapProgress(
          currentWeek: 1,
          milestones: const [
            OnboardingMilestone(weekNumber: 1, modules: [_active]),
          ],
        ),
      ),
    );
    await tester.pumpWidget(_app(RoadmapPage(repository: repo)));
    await tester.pumpAndSettle();
    final header = find.byKey(const ValueKey('roadmapWeekToggle-1'));
    for (final expectedIcon in [
      Icons.expand_less_rounded,
      Icons.expand_more_rounded,
      Icons.expand_less_rounded,
    ]) {
      expect(
        find.descendant(of: header, matching: find.byIcon(expectedIcon)),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('vocab')), findsOneWidget);
      await tester.tap(header);
      await tester.pumpAndSettle();
    }
    expect(repo.progressCallCount, 1);
  });

  testWidgets(
    'upcoming weeks are muted previews and current or past weeks can open',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var currentWeek = 2;
      const weeks = [
        OnboardingMilestone(
          weekNumber: 1,
          modules: [
            OnboardingRoadmapModule(
              moduleKey: 'past',
              title: 'Past module',
              kind: RoadmapModuleKind.vocabulary,
              status: RoadmapModuleStatus.completed,
            ),
            OnboardingRoadmapModule(
              moduleKey: 'past-locked',
              title: 'Past locked module',
              kind: RoadmapModuleKind.vocabulary,
              status: RoadmapModuleStatus.locked,
            ),
          ],
        ),
        OnboardingMilestone(weekNumber: 2, modules: [_active]),
        OnboardingMilestone(
          weekNumber: 3,
          modules: [
            OnboardingRoadmapModule(
              moduleKey: 'future',
              title: 'Future module',
              kind: RoadmapModuleKind.speaking,
              status: RoadmapModuleStatus.available,
            ),
            OnboardingRoadmapModule(
              moduleKey: 'future-second',
              title: 'Future second module',
              kind: RoadmapModuleKind.speaking,
              status: RoadmapModuleStatus.available,
            ),
          ],
        ),
      ];
      final repo = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(currentWeek: currentWeek, milestones: weeks),
        ),
      );
      await tester.pumpWidget(_app(RoadmapPage(repository: repo)));
      await tester.pumpAndSettle();
      expect(find.text('Past module'), findsOneWidget);
      expect(find.text('Daily routines and habits'), findsOneWidget);
      expect(find.text('Chặng 3'), findsOneWidget);
      expect(find.text('Future module'), findsOneWidget);
      expect(find.text('Future second module'), findsNothing);
      final futureCard = find.byKey(const ValueKey('future'));
      expect(tester.widget<RoadmapModuleCard>(futureCard).previewOnly, isTrue);
      final futureInk = tester.widget<InkWell>(
        find.descendant(of: futureCard, matching: find.byType(InkWell)).first,
      );
      expect(futureInk.onTap, isNull);
      final futureHeader = find.byKey(const ValueKey('roadmapWeek-3'));
      expect(
        tester
            .widget<InkWell>(
              find
                  .ancestor(of: futureHeader, matching: find.byType(InkWell))
                  .first,
            )
            .onTap,
        isNull,
      );
      await tester.tap(futureHeader);
      await tester.tap(find.text('Future module'));
      await tester.pumpAndSettle();
      expect(find.text('Future module'), findsOneWidget);
      expect(find.text('Future second module'), findsNothing);
      expect(repo.progressCallCount, 1);

      await tester.tap(find.byKey(const ValueKey('roadmapWeek-1')));
      await tester.pumpAndSettle();
      final past = tester.widget<RoadmapModuleCard>(
        find.byKey(const ValueKey('past')),
      );
      expect(past.muted, isTrue);
      expect(past.onTap, isNotNull);
      expect(
        tester
            .widget<RoadmapModuleCard>(
              find.byKey(const ValueKey('past-locked')),
            )
            .onTap,
        isNull,
      );

      currentWeek = 3;
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(find.text('Chặng 3 · Đang học'), findsOneWidget);
      final unlockedPreview = tester.widget<RoadmapModuleCard>(futureCard);
      expect(unlockedPreview.previewOnly, isFalse);
      expect(unlockedPreview.onTap, isNotNull);
      expect(find.text('Future second module'), findsOneWidget);
      await tester.tap(futureHeader);
      await tester.pumpAndSettle();
      expect(find.text('Future second module'), findsNothing);
      await tester.tap(futureHeader);
      await tester.pumpAndSettle();
      expect(find.text('Future second module'), findsOneWidget);
      expect(find.text('Daily routines and habits'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'error retry, empty response and pull refresh without clearing content',
    (tester) async {
      var result = const Result<RoadmapProgress>.failure(
        AppFailure(
          code: AppErrorCode.networkUnavailable,
          message: 'raw secret error',
        ),
      );
      Completer<Result<RoadmapProgress>>? pending;
      final repo = FakeOnboardingRepository(
        progressLoader: () async => pending == null ? result : pending.future,
      );
      await tester.pumpWidget(_app(RoadmapPage(repository: repo)));
      await tester.pumpAndSettle();
      expect(find.text('Không thể tải lộ trình'), findsOneWidget);
      expect(find.textContaining('raw secret'), findsNothing);
      result = Result.success(
        RoadmapProgress(cefrLevel: 'A2', percentCompleted: 35),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('roadmapRetry')));
      await tester.pumpAndSettle();
      expect(find.text('Chưa có lộ trình'), findsOneWidget);
      pending = Completer<Result<RoadmapProgress>>();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 350));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(repo.progressCallCount, 3);
      expect(find.text('35%'), findsOneWidget);
      expect(find.byType(RoadmapSkeleton), findsNothing);
      pending.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'offline'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('35%'), findsOneWidget);
      expect(
        find.text(
          AppLocalizations.of(
            tester.element(find.byType(RoadmapPage)),
          ).errorNetworkConnection,
        ),
        findsOneWidget,
      );
      expect(
        find.text('Đã xảy ra sự cố khi tải lộ trình học của bạn.'),
        findsNothing,
      );
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    },
  );

  for (final (status, label) in [
    (RoadmapModuleStatus.completed, 'Hoàn thành'),
    (RoadmapModuleStatus.inProgress, 'Tiếp tục'),
    (RoadmapModuleStatus.available, 'Tiếp tục'),
    (RoadmapModuleStatus.locked, null),
    (RoadmapModuleStatus.unknown, null),
  ]) {
    testWidgets(
      'module $status maps safely and navigation respects backend state',
      (tester) async {
        final module = OnboardingRoadmapModule(
          title: 'Module',
          kind: RoadmapModuleKind.vocabulary,
          status: status,
          progressPercent: 64,
        );
        var taps = 0;
        final allowed = roadmapModuleDestination(module) != null;
        await tester.pumpWidget(
          _app(
            Scaffold(
              body: RoadmapModuleCard(
                module: module,
                onTap: allowed ? () => taps++ : null,
              ),
            ),
          ),
        );
        if (label != null) {
          expect(find.text(label), findsOneWidget);
        } else {
          expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
          expect(find.byType(FilledButton), findsNothing);
        }
        expect(find.byIcon(Icons.menu_book_rounded), findsNothing);
        final card = tester.widget<NexLingoCard>(find.byType(NexLingoCard));
        final context = tester.element(find.byType(RoadmapModuleCard));
        expect(
          card.color,
          status == RoadmapModuleStatus.completed
              ? context.appColors.successSurface
              : allowed
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerLow,
        );
        if (status == RoadmapModuleStatus.inProgress) {
          final button = tester.widget<FilledButton>(find.byType(FilledButton));
          final padding = button.style!.padding!.resolve({})! as EdgeInsets;
          expect(padding.horizontal, 24);
          final colors = Theme.of(
            tester.element(find.byType(FilledButton)),
          ).colorScheme;
          expect(button.style!.foregroundColor!.resolve({}), colors.onPrimary);
          expect(button.style!.backgroundColor!.resolve({}), colors.primary);
          final bounds = tester.getRect(find.byType(FilledButton));
          final cardBounds = tester.getRect(find.byType(RoadmapModuleCard));
          expect(bounds.right, closeTo(cardBounds.right - 16, 1));
          await tester.tap(find.byType(FilledButton));
        } else {
          await tester.tap(find.text('Module'));
        }
        expect(taps, allowed ? 1 : 0);
        final semantics = tester.widget<Semantics>(
          find
              .descendant(
                of: find.byType(RoadmapModuleCard),
                matching: find.byType(Semantics),
              )
              .first,
        );
        expect(semantics.properties.enabled, allowed);
      },
    );
  }

  for (final width in [320.0, 360.0, 430.0, 720.0]) {
    for (final locale in ['vi', 'en']) {
      testWidgets('roadmap long text fits $width $locale at large text', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = FakeOnboardingRepository(
          progressLoader: () async => Result.success(
            RoadmapProgress(
              cefrLevel: 'A2',
              percentCompleted: 35,
              currentWeek: 2,
              milestones: const [
                OnboardingMilestone(
                  weekNumber: 2,
                  title: 'Everyday conversations and vocabulary practice',
                  description:
                      'Build vocabulary for daily routines and conversations.',
                  modules: [
                    OnboardingRoadmapModule(
                      title:
                          'Từ vựng giao tiếp trong công việc và cuộc sống hằng ngày',
                      kind: RoadmapModuleKind.vocabulary,
                      status: RoadmapModuleStatus.inProgress,
                      itemCount: 150,
                      doneCount: 27,
                      totalCount: 150,
                      progressPercent: 64,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
        await tester.pumpWidget(
          _app(RoadmapPage(repository: repo), locale: locale, scale: 2),
        );
        await tester.pumpAndSettle();
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -550));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets(
    'module tap pushes existing route and refreshes after returning',
    (tester) async {
      final repo = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            milestones: const [
              OnboardingMilestone(weekNumber: 1, modules: [_active]),
            ],
          ),
        ),
      );
      final router = GoRouter(
        initialLocation: '/roadmap',
        routes: [
          GoRoute(
            path: '/roadmap',
            builder: (_, _) => RoadmapPage(repository: repo),
          ),
          GoRoute(
            path: AppRoutes.vocabularyTopic(9),
            builder: (_, _) => const Scaffold(body: Text('Existing topic')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      expect(find.text('Existing topic'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(repo.progressCallCount, 2);
    },
  );

  test(
    'module destinations use only verified identifiers and unsupported states stay disabled',
    () {
      expect(roadmapModuleDestination(_active), AppRoutes.vocabularyTopic(9));
      for (final (kind, target) in [
        (RoadmapModuleKind.vocabulary, AppRoutes.vocabularyTopics),
        (RoadmapModuleKind.pronunciation, AppRoutes.pronunciationList),
        (RoadmapModuleKind.speaking, AppRoutes.speaking),
        (RoadmapModuleKind.unknown, null),
      ]) {
        expect(
          roadmapModuleDestination(
            OnboardingRoadmapModule(
              kind: kind,
              status: RoadmapModuleStatus.available,
              contentItemIds: const [99],
            ),
          ),
          target,
        );
      }
      expect(roadmapDisplayPercent(150), 100);
      expect(roadmapDisplayPercent(-5), 0);
      expect(roadmapDisplayPercent(double.nan), isNull);
      expect(roadmapDisplayPercent(double.infinity), isNull);
      expect(roadmapDisplayPercent(null), isNull);
      for (final type in [
        LearningModuleType.vocabulary,
        LearningModuleType.listening,
        LearningModuleType.reading,
        LearningModuleType.grammar,
        LearningModuleType.speaking,
        LearningModuleType.pronunciation,
        LearningModuleType.unknown,
      ]) {
        expect(roadmapModuleIcon(type), isNot(Icons.menu_book_rounded));
      }
    },
  );

  testWidgets(
    'mountain journey alternates checkpoint horizontal positions and maps header objective',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            roadmapVersion: 3,
            cefrLevel: 'B1',
            percentCompleted: 50,
            completedModules: 2,
            totalModules: 4,
            currentWeek: 1,
            nextSuggestedModule: 'Workplace Listening',
            milestones: const [
              OnboardingMilestone(
                weekNumber: 1,
                title: 'Chặng khởi động thực chiến',
                modules: [
                  OnboardingRoadmapModule(
                    moduleKey: 'cp-1',
                    title: 'Core Vocabulary',
                    type: 'VOCABULARY',
                    status: RoadmapModuleStatus.completed,
                  ),
                  OnboardingRoadmapModule(
                    moduleKey: 'cp-2',
                    title: 'Workplace Listening',
                    type: 'LISTENING',
                    status: RoadmapModuleStatus.inProgress,
                    isAccessible: true,
                    progressPercent: 45,
                  ),
                  OnboardingRoadmapModule(
                    moduleKey: 'cp-3',
                    title: 'Grammar Essentials',
                    type: 'GRAMMAR',
                    status: RoadmapModuleStatus.available,
                    isAccessible: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      await tester.pumpWidget(_app(RoadmapPage(repository: repo)));
      await tester.pumpAndSettle();

      expect(find.text('HÀNH TRÌNH CHINH PHỤC'), findsOneWidget);
      expect(find.text('2/4 bài học'), findsOneWidget);
      expect(
        find.text('Điểm đến tiếp theo: Workplace Listening'),
        findsOneWidget,
      );
      expect(find.textContaining('Chặng khởi động thực chiến'), findsOneWidget);
      expect(find.text('Đang học'), findsOneWidget);

      final firstRect = tester.getRect(find.byKey(const ValueKey('cp-1')));
      final secondRect = tester.getRect(find.byKey(const ValueKey('cp-2')));
      final thirdRect = tester.getRect(find.byKey(const ValueKey('cp-3')));
      expect(firstRect.left, lessThan(secondRect.left));
      expect(thirdRect.left, closeTo(firstRect.left, .1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'final summit renders after last week in locked state with backend reason',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final onboarding = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            roadmapVersion: 3,
            milestones: _progress().milestones,
            currentWeek: 2,
          ),
        ),
      );
      final finalRepo = FakeFinalRepository()
        ..access = const Result.success(
          FinalEligibility(
            eligible: false,
            roadmapVersion: 3,
            reason: 'Cần hoàn thành thêm 2 bài học bắt buộc trong tuần 3.',
          ),
        );
      final cubit = FinalAssessmentCubit(finalRepo, onboarding);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: _app(RoadmapPage(repository: onboarding)),
        ),
      );
      await tester.pumpAndSettle();

      final lastWeekTop = tester
          .getTopLeft(find.byKey(const ValueKey('roadmapWeek-3')))
          .dy;
      final summitTop = tester
          .getTopLeft(find.byKey(const Key('roadmapFinalAssessment')))
          .dy;
      expect(summitTop, greaterThan(lastWeekTop));
      expect(find.text('ĐỈNH CHINH PHỤC'), findsOneWidget);
      expect(find.text('Đánh giá cuối khóa'), findsOneWidget);
      expect(
        find.text('Đánh giá năng lực để xây dựng lộ trình tiếp theo.'),
        findsOneWidget,
      );
      expect(
        find.text('Cần hoàn thành thêm 2 bài học bắt buộc trong tuần 3.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('roadmapSummitLockedBadge')), findsOneWidget);
      expect(find.byKey(const Key('roadmapSummitStartButton')), findsNothing);
      expect(finalRepo.startCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'final summit eligible opens FinalAssessmentPage without auto-starting session',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final onboarding = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            roadmapVersion: 3,
            currentWeek: 1,
            milestones: const [
              OnboardingMilestone(weekNumber: 1, modules: [_active]),
            ],
          ),
        ),
      );
      final finalRepo = FakeFinalRepository()
        ..access = const Result.success(finalReady);
      final cubit = FinalAssessmentCubit(finalRepo, onboarding);
      addTearDown(cubit.close);
      final router = GoRouter(
        initialLocation: AppRoutes.roadmap,
        routes: [
          GoRoute(
            path: AppRoutes.roadmap,
            builder: (_, _) => RoadmapPage(repository: onboarding),
          ),
          GoRoute(
            path: finalAssessmentPath,
            builder: (_, _) => const FinalAssessmentPage(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (_, child) => AppNotificationHost(child: child!),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(finalRepo.startCalls, 0);
      final startButton = find.byKey(const Key('roadmapSummitStartButton'));
      expect(startButton, findsOneWidget);
      expect(find.text('Bắt đầu đánh giá'), findsOneWidget);

      await tester.ensureVisible(startButton);
      await tester.pumpAndSettle();
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      expect(find.byType(FinalAssessmentPage), findsOneWidget);
      expect(finalRepo.startCalls, 0);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(RoadmapPage), findsOneWidget);
      expect(onboarding.progressCallCount, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'final summit active session resumes existing session without restarting',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final onboarding = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            roadmapVersion: 3,
            currentWeek: 1,
            milestones: const [
              OnboardingMilestone(weekNumber: 1, modules: [_active]),
            ],
          ),
        ),
      );
      final finalRepo = FakeFinalRepository()
        ..access = const Result.success(finalActive);
      final cubit = FinalAssessmentCubit(finalRepo, onboarding);
      addTearDown(cubit.close);
      final router = GoRouter(
        initialLocation: AppRoutes.roadmap,
        routes: [
          GoRoute(
            path: AppRoutes.roadmap,
            builder: (_, _) => RoadmapPage(repository: onboarding),
          ),
          GoRoute(
            path: '$finalAssessmentPath/session',
            builder: (_, state) => FinalAssessmentSessionPage(
              playback: _FakePlayback(),
              recording: _FakeRecording(),
              allowStart: state.extra == true,
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (_, child) => AppNotificationHost(child: child!),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final continueButton = find.byKey(
        const Key('roadmapSummitContinueButton'),
      );
      expect(continueButton, findsOneWidget);
      expect(find.text('Tiếp tục bài đánh giá'), findsOneWidget);

      await tester.ensureVisible(continueButton);
      await tester.pumpAndSettle();
      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      expect(find.byType(FinalAssessmentSessionPage), findsOneWidget);
      expect(find.text('Choose the correct answer.'), findsOneWidget);
      expect(finalRepo.startCalls, 0);
      expect(finalRepo.nextCalls, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'completed final summit navigates to report, rejects historical version reports, and reloads when roadmap version advances',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var currentVersion = 3;
      var weekTitle = 'Tuần hiện tại v3';
      final onboarding = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            roadmapVersion: currentVersion,
            currentWeek: 1,
            milestones: [
              OnboardingMilestone(
                weekNumber: 1,
                title: weekTitle,
                modules: const [_active],
              ),
            ],
          ),
        ),
      );
      // Historical report from version 2 must NOT mark roadmap version 3 completed.
      final finalRepo = FakeFinalRepository()
        ..access = const Result.success(
          FinalEligibility(
            eligible: false,
            roadmapVersion: 3,
            latestReportId: 8,
          ),
        )
        ..currentReport = finalReport(version: 2);
      final cubit = FinalAssessmentCubit(finalRepo, onboarding);
      addTearDown(cubit.close);
      final router = GoRouter(
        initialLocation: AppRoutes.roadmap,
        routes: [
          GoRoute(
            path: AppRoutes.roadmap,
            builder: (_, _) => RoadmapPage(repository: onboarding),
          ),
          GoRoute(
            path: '$finalAssessmentPath/report/:id',
            builder: (_, state) => FinalAssessmentReportPage(
              id: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (_, child) => AppNotificationHost(child: child!),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('roadmapSummitCompletedBadge')),
        findsNothing,
      );
      expect(find.byKey(const Key('roadmapSummitLockedBadge')), findsOneWidget);

      // Now report matches current roadmapVersion 3 -> Completed state!
      finalRepo.currentReport = finalReport(version: 3);
      await cubit.refresh(force: true);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('roadmapSummitCompletedBadge')),
        findsOneWidget,
      );
      expect(find.text('Đã hoàn thành'), findsOneWidget);
      expect(find.text('A1 → A2'), findsOneWidget);

      final resultButton = find.byKey(const Key('roadmapSummitResultButton'));
      await tester.ensureVisible(resultButton);
      await tester.pumpAndSettle();
      await tester.tap(resultButton);
      await tester.pumpAndSettle();

      expect(find.byType(FinalAssessmentReportPage), findsOneWidget);

      // Simulate backend activating next personalized roadmap version 4.
      currentVersion = 4;
      weekTitle = 'Lộ trình mới cá nhân hóa v4';
      finalRepo.access = const Result.success(
        FinalEligibility(eligible: false, roadmapVersion: 4),
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Lộ trình mới cá nhân hóa v4'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('roadmapSummitCompletedBadge')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'final summit handles independent eligibility loading and error retry without hiding roadmap',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final onboarding = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            roadmapVersion: 3,
            currentWeek: 1,
            milestones: const [
              OnboardingMilestone(weekNumber: 1, modules: [_active]),
            ],
          ),
        ),
      );
      final pendingEligibility = Completer<Result<FinalEligibility>>();
      final finalRepo = FakeFinalRepository()
        ..delayedAccess = pendingEligibility;
      final cubit = FinalAssessmentCubit(finalRepo, onboarding);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: _app(RoadmapPage(repository: onboarding)),
        ),
      );
      await tester.pumpAndSettle();

      // Roadmap lessons are visible while eligibility is still loading.
      expect(find.text('Daily routines and habits'), findsOneWidget);
      expect(find.byKey(const Key('roadmapSummitLoading')), findsOneWidget);
      expect(find.byKey(const Key('roadmapSummitLockedBadge')), findsNothing);

      // Eligibility fails -> retry button shown, never locked permanently.
      finalRepo
        ..delayedAccess = null
        ..access = const Result.failure(finalTimeout);
      pendingEligibility.complete(const Result.failure(finalTimeout));
      await tester.pumpAndSettle();

      final retryButton = find.byKey(const Key('roadmapSummitRetry'));
      expect(retryButton, findsOneWidget);
      expect(find.byKey(const Key('roadmapSummitLockedBadge')), findsNothing);

      // Retry succeeds -> transitions cleanly to eligible state.
      finalRepo.access = const Result.success(finalReady);
      await tester.ensureVisible(retryButton);
      await tester.pumpAndSettle();
      await tester.tap(retryButton);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('roadmapSummitStartButton')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'floating bottom navigation bar does not obstruct final summit at bottom scroll',
    (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final onboarding = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            roadmapVersion: 3,
            currentWeek: 2,
            milestones: _progress().milestones,
          ),
        ),
      );
      final finalRepo = FakeFinalRepository()
        ..access = const Result.success(finalReady);
      final cubit = FinalAssessmentCubit(finalRepo, onboarding);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: _app(
            Scaffold(
              extendBody: true,
              body: RoadmapPage(repository: onboarding),
              bottomNavigationBar: AppBottomNavigationBar(
                selectedIndex: 1,
                onSelected: (_) {},
                items: const [
                  AppBottomNavigationItem(
                    label: 'Trang chủ',
                    icon: Icons.home_outlined,
                  ),
                  AppBottomNavigationItem(
                    label: 'Lộ trình',
                    icon: Icons.explore_rounded,
                  ),
                  AppBottomNavigationItem(
                    label: 'Luyện tập',
                    icon: Icons.school_outlined,
                  ),
                  AppBottomNavigationItem(
                    label: 'Tiến độ',
                    icon: Icons.insert_chart_outlined_rounded,
                  ),
                  AppBottomNavigationItem(
                    label: 'Hồ sơ',
                    icon: Icons.person_outline,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pumpAndSettle();

      final summitRect = tester.getRect(
        find.byKey(const Key('roadmapFinalAssessment')),
      );
      final startButtonRect = tester.getRect(
        find.byKey(const Key('roadmapSummitStartButton')),
      );
      final navSurfaceRect = tester.getRect(
        find.byKey(const Key('appShellNavSurface')),
      );

      expect(startButtonRect.bottom, lessThan(navSurfaceRect.top));
      expect(summitRect.bottom, lessThan(navSurfaceRect.top));
      expect(tester.takeException(), isNull);
    },
  );
}

class _FakePlayback implements AudioPlaybackRepository {
  @override
  Stream<PlaybackState> get playbackState => const Stream.empty();
  @override
  Stream<Duration> get position => const Stream.empty();
  @override
  Future<Result<void>> pause() async => const Result.success(null);
  @override
  Future<Result<void>> playFromFile(String path) async =>
      const Result.success(null);
  @override
  Future<Result<void>> playFromUrl(String url) async =>
      const Result.success(null);
  @override
  Future<Result<void>> stop() async => const Result.success(null);
}

class _FakeRecording implements AudioRecordingRepository {
  @override
  Stream<Duration> get recordingDuration => const Stream.empty();
  @override
  Stream<double> get amplitude => const Stream.empty();
  @override
  Future<Result<void>> cancelRecording() async => const Result.success(null);
  @override
  Future<Result<void>> deleteRecording(String path) async =>
      const Result.success(null);
  @override
  Future<Result<void>> startRecording() async => const Result.success(null);
  @override
  Future<Result<RecordedAudio>> stopRecording() async =>
      const Result.failure(finalTimeout);
}
