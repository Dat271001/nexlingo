import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_pages.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_module_destination.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_page.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_final_summit.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_journey.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_path_nodes.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_skeleton.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_summary.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';
import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../final_assessment/final_assessment_fixtures.dart';

const _active = OnboardingRoadmapModule(
  moduleKey: 'vocab',
  title: 'Daily routines and habits',
  topicId: 9,
  kind: RoadmapModuleKind.vocabulary,
  status: RoadmapModuleStatus.inProgress,
  doneCount: 2,
  totalCount: 15,
  progressPercent: 64,
);

RoadmapProgress _progress({int count = 3, int current = 2, int version = 3}) =>
    RoadmapProgress(
      roadmapVersion: version,
      currentCefrLevel: 'A2',
      targetCefrLevel: 'B1',
      percentCompleted: 10.6,
      currentWeek: current,
      milestones: [
        for (var i = count; i >= 1; i--)
          OnboardingMilestone(
            weekNumber: i,
            title: 'Stage $i: Travel and discovery',
            description: 'Real stage description $i',
            progressPercent: i == current ? 20 : null,
            modules: [
              for (var j = 0; j < i % 3 + 1; j++)
                OnboardingRoadmapModule(
                  moduleKey: 'module-$i-$j',
                  title: 'Lesson $i/$j',
                  type: j.isEven ? 'VOCABULARY' : 'PRONUNCIATION',
                  isAccessible: i <= current,
                  status: i < current
                      ? RoadmapModuleStatus.completed
                      : i == current
                      ? j == 0
                            ? RoadmapModuleStatus.inProgress
                            : RoadmapModuleStatus.available
                      : RoadmapModuleStatus.locked,
                ),
            ],
          ),
      ],
    );

RoadmapProgress _referenceProgress() => RoadmapProgress(
  roadmapVersion: 3,
  currentWeek: 1,
  currentCefrLevel: 'A2',
  targetCefrLevel: 'B1',
  completedModules: 1,
  totalModules: 6,
  percentCompleted: 10.6,
  milestones: [
    const OnboardingMilestone(
      weekNumber: 1,
      title: 'Du lịch & Khám phá',
      status: 'IN_PROGRESS',
      isAccessible: true,
      isCompleted: false,
      progressPercent: 35.7,
      modules: [
        OnboardingRoadmapModule(
          moduleKey: 'vocabulary-4',
          type: 'VOCABULARY',
          topicId: 4,
          title: 'Từ vựng: Du lịch & Khám phá',
          status: RoadmapModuleStatus.completed,
          isAccessible: true,
          isCompleted: true,
          doneCount: 2,
          totalCount: 2,
          progressPercent: 100,
        ),
        OnboardingRoadmapModule(
          moduleKey: 'ipa-basic',
          type: 'IPA_PRONUNCIATION',
          title: 'Nguyên âm đơn IPA',
          isAccessible: true,
          status: RoadmapModuleStatus.inProgress,
          doneCount: 3,
          totalCount: 12,
          progressPercent: 25,
        ),
      ],
    ),
    OnboardingMilestone(
      weekNumber: 2,
      title: 'Khách sạn & Nơi lưu trú',
      status: 'LOCKED',
      isAccessible: false,
      progressPercent: 0,
      modules: [
        for (final (key, title, type, count) in [
          ('vocabulary-5', 'Từ vựng: Khách sạn & Nơi lưu trú', 'VOCABULARY', 1),
          ('ipa-diphthongs', 'Nguyên âm đôi IPA', 'IPA_PRONUNCIATION', 8),
          ('ipa-consonants-1', 'Phụ âm IPA - nhóm 1', 'IPA_PRONUNCIATION', 12),
          ('ipa-consonants-2', 'Phụ âm IPA - nhóm 2', 'IPA_PRONUNCIATION', 12),
        ])
          OnboardingRoadmapModule(
            moduleKey: key,
            title: title,
            type: type,
            isAccessible: false,
            status: RoadmapModuleStatus.locked,
            doneCount: 0,
            totalCount: count,
            progressPercent: 0,
          ),
      ],
    ),
  ],
);

Widget _app(
  Widget child, {
  String locale = 'vi',
  double scale = 1,
  bool dark = false,
  GlobalKey? boundary,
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

Future<void> _revealFinal(WidgetTester tester) async {
  if (find.byType(RoadmapJourney).evaluate().isEmpty) return;
  final target = _byKey(const Key('roadmapSummitDetailsButton'));
  if (target.hitTestable().evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      450,
      scrollable: find
          .descendant(
            of: find.byType(RoadmapJourney),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 50,
    );
    await tester.pumpAndSettle();
  }
}

Future<void> _openFinalDetails(WidgetTester tester) async {
  await _revealFinal(tester);
  await tester.tap(_byKey(const Key('roadmapSummitDetailsButton')));
  await tester.pumpAndSettle();
  expect(_byKey(const Key('roadmapFinalSheet')), findsOneWidget);
}

// The indexed sliver's debug onstage visitor is empty. Traverse its mounted
// elements, then use hitTestable/geometry assertions to verify actual visibility.
Finder _byKey(Key key) => find.byKey(key, skipOffstage: false);
Finder _byIcon(IconData icon) => find.byIcon(icon, skipOffstage: false);
Finder _text(String value) => find.text(value, skipOffstage: false);

void main() {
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
  for (final size in [const Size(720, 360), const Size(320, 568)]) {
    testWidgets('fixed summary and stage sheet at 2x text $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      final repo = FakeOnboardingRepository(
        progressLoader: () async => Result.success(_referenceProgress()),
      );
      await tester.pumpWidget(
        _app(RoadmapPage(repository: repo), scale: 2, boundary: boundary),
      );
      await tester.pumpAndSettle();
      final card = _byKey(const Key('roadmapSummaryCard'));
      final before = tester.getRect(card);
      expect(
        tester.getRect(find.byType(CustomScrollView)).height,
        greaterThan(80),
      );
      expect(
        _byKey(const ValueKey('roadmapStageMarker-1')).hitTestable(),
        findsOneWidget,
      );
      await tester.tap(_byKey(const ValueKey('roadmapStageMarker-1')));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(_byKey(const Key('roadmapStageSheetBody'))).height,
        greaterThan(40),
      );
      final header = _byKey(const Key('roadmapDetailsHeader'));
      final headerRect = tester.getRect(header);
      await tester.drag(
        _byKey(const Key('roadmapStageSheetBody')),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(header), headerRect);
      expect(tester.getRect(card), before);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'roadmap-fixed-small-${size.width}-${size.height}',
      );
    });
  }

  testWidgets(
    'locked final action and header stay pinned over a long scrolling reason',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final onboarding = FakeOnboardingRepository();
      final repo = FakeFinalRepository()
        ..access = Result.success(
          FinalEligibility(
            eligible: false,
            roadmapVersion: 3,
            reason: List.filled(
              12,
              'Hoàn thành các học phần bắt buộc trước khi đánh giá.',
            ).join(' '),
          ),
        );
      final cubit = FinalAssessmentCubit(repo, onboarding);
      addTearDown(cubit.close);
      await cubit.refresh();
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: _app(
            const Scaffold(body: RoadmapFinalSummit(currentRoadmapVersion: 3)),
            scale: 2,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _openFinalDetails(tester);
      final header = _byKey(const Key('roadmapDetailsHeader'));
      final footer = _byKey(const Key('roadmapDetailsFooter'));
      final headerRect = tester.getRect(header),
          footerRect = tester.getRect(footer);
      final body = _byKey(const Key('roadmapFinalSheetBody'));
      final scrollable = find.descendant(
        of: body,
        matching: find.byType(Scrollable),
      );
      await tester.drag(body, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(
        tester.state<ScrollableState>(scrollable).position.pixels,
        greaterThan(0),
      );
      expect(tester.getRect(header), headerRect);
      expect(tester.getRect(footer), footerRect);
      expect(footerRect.bottom, lessThanOrEqualTo(568));
      expect(
        tester
            .widget<FilledButton>(
              _byKey(const Key('roadmapSummitLockedAction')),
            )
            .onPressed,
        isNull,
      );
      expect(repo.startCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'stage medallions distinguish backend completion, current and locked access',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: RoadmapJourney(
              progress: RoadmapProgress(
                currentWeek: 2,
                milestones: const [
                  OnboardingMilestone(
                    weekNumber: 1,
                    title: 'Completed',
                    isCompleted: true,
                    isAccessible: true,
                  ),
                  OnboardingMilestone(
                    weekNumber: 2,
                    title: 'Current',
                    isAccessible: true,
                  ),
                  OnboardingMilestone(
                    weekNumber: 3,
                    title: 'Locked',
                    isAccessible: false,
                  ),
                ],
              ),
              initialFocusAllowed: false,
              onOpen: (_) async {},
              onRefresh: () async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final (number, icon) in [
        (1, Icons.check_rounded),
        (2, Icons.flag_rounded),
        (3, Icons.lock_rounded),
      ]) {
        final marker = _byKey(ValueKey('roadmapStageMarker-$number'));
        expect(
          find.descendant(
            of: marker,
            matching: _byIcon(icon),
            skipOffstage: false,
          ),
          findsOneWidget,
        );
        final material = tester.widget<Material>(
          find.descendant(
            of: marker,
            matching: find.byType(Material, skipOffstage: false),
            skipOffstage: false,
          ),
        );
        final colors = Theme.of(tester.element(marker)).colorScheme;
        expect(
          material.color,
          number == 3 ? colors.surfaceContainerHighest : colors.primary,
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  for (final count in [1, 2, 5, 10, 11, 60]) {
    test('ascending dynamic stages and peer-module order $count', () {
      final progress = _progress(count: count);
      final rows = roadmapPathEntries(progress);
      expect(
        rows.map((r) => r.stage.weekNumber),
        List.generate(count, (i) => i + 1),
      );
      for (var i = 1; i <= count; i++) {
        expect(
          rows
              .singleWhere((r) => r.stage.weekNumber == i)
              .stage
              .modules
              .map((m) => m.moduleKey),
          List.generate(i % 3 + 1, (j) => 'module-$i-$j'),
        );
      }
    });
  }

  for (final compact in [false, true]) {
    test(
      'winding segments meet exactly between variable rows compact=$compact',
      () {
        final entries = roadmapPathEntries(_referenceProgress());
        final geometry = [
          for (var i = 0; i < entries.length; i++)
            roadmapPathGeometry(entries, i, compact: compact),
        ];
        for (var i = 0; i < geometry.length - 1; i++) {
          expect(geometry[i].end, closeTo(geometry[i + 1].start, .000001));
        }
        expect(
          geometry[1].center - geometry[0].center,
          greaterThan(compact ? .05 : .10),
        );
        expect(geometry[0].center, .18);
        expect(geometry[1].center, .82);
        expect(geometry.last.end, .5);
        const curve = RoadmapStageCurvePainter(
          from: .18,
          to: .82,
          color: Colors.blue,
        );
        final metric = curve
            .pathFor(const Size(300, 88))
            .computeMetrics()
            .single;
        expect(metric.getTangentForOffset(0)!.position, const Offset(54, 0));
        expect(
          metric.getTangentForOffset(metric.length)!.position.dx,
          closeTo(246, .01),
        );
      },
    );
  }

  for (final (width, scale, locale, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.6, 'vi', false),
    (320.0, 2.0, 'en', true),
  ]) {
    testWidgets(
      'illustrated summary preserves server values and stays pinned $width/$scale/$locale',
      (tester) async {
        tester.view.physicalSize = Size(width, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        final repo = FakeOnboardingRepository(
          progressLoader: () async => Result.success(_referenceProgress()),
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
        final card = _byKey(const Key('roadmapSummaryCard'));
        expect(card.hitTestable(), findsOneWidget);
        final art = _byKey(const Key('roadmapSummaryArtwork'));
        final showArtwork = scale * 14 <= 20;
        if (showArtwork) {
          expect(art, findsOneWidget);
          await tester.runAsync(
            () => precacheImage(
              tester.widget<Image>(art).image,
              tester.element(art),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<RawImage>(
                  find.descendant(
                    of: art,
                    matching: find.byType(RawImage, skipOffstage: false),
                    skipOffstage: false,
                  ),
                )
                .image,
            isNotNull,
          );
        } else {
          expect(art, findsNothing);
          expect(
            tester.getSize(find.byType(CustomScrollView)).height,
            greaterThan(80),
          );
        }
        expect(
          _text(locale == 'vi' ? '1 / 6 học phần' : '1 / 6 modules'),
          findsOneWidget,
        );
        final bar = find.descendant(
          of: card,
          matching: find.byType(LinearProgressIndicator, skipOffstage: false),
          skipOffstage: false,
        );
        expect(tester.widget<LinearProgressIndicator>(bar).value, .106);
        expect(
          _text(locale == 'vi' ? 'Mục tiêu của bạn' : 'Your goal'),
          findsOneWidget,
        );
        expect(
          _text(locale == 'vi' ? '10,6% hoàn thành' : '10.6% complete'),
          findsOneWidget,
        );
        expect(_byKey(const ValueKey('roadmapCurrentLevel')), findsOneWidget);
        expect(_byKey(const ValueKey('roadmapTargetLevel')), findsOneWidget);
        final barRect = tester.getRect(bar);
        final footer = tester.getRect(
          _byKey(const Key('roadmapSummaryFooter')),
        );
        expect(barRect.left, footer.left);
        expect(barRect.right, footer.right);
        expect(footer.top, greaterThanOrEqualTo(barRect.bottom));
        expect(_text(locale == 'vi' ? '35,7%' : '35.7%'), findsOneWidget);
        final valuesRect = tester.getRect(
          _byKey(const Key('roadmapSummaryValues')),
        );
        if (showArtwork) {
          expect(tester.getRect(art).overlaps(valuesRect), isFalse);
        }
        final counts = _text(
          locale == 'vi' ? '1 / 6 học phần' : '1 / 6 modules',
        );
        if (showArtwork) {
          expect(tester.getRect(art).overlaps(tester.getRect(counts)), isFalse);
        }
        final stageInk = tester.widget<InkWell>(
          _byKey(const ValueKey('roadmapWeek-1')),
        );
        final primary = Theme.of(tester.element(card)).colorScheme.primary;
        expect(
          stageInk.overlayColor?.resolve({WidgetState.pressed}),
          primary.withValues(alpha: .06),
        );
        final viewport = tester.getRect(find.byType(CustomScrollView));
        for (final (number, fraction) in [(1, .18), (2, .82)]) {
          final marker = tester.getRect(
            _byKey(ValueKey('roadmapStageMarker-$number')),
          );
          expect(
            marker.center.dx,
            closeTo(viewport.left + 16 + (viewport.width - 32) * fraction, .1),
          );
          expect(marker.left, greaterThanOrEqualTo(viewport.left + 16));
          expect(marker.right, lessThanOrEqualTo(viewport.right - 16));
          final title = tester.getRect(
            _byKey(ValueKey('roadmapStageTitle-$number')),
          );
          expect(
            number == 1 ? title.left - marker.right : marker.left - title.right,
            closeTo(8, .1),
          );
        }
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'roadmap-reference-$width-$scale-$locale',
        );
        final cardRect = tester.getRect(card);
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -550));
        await tester.pumpAndSettle();
        expect(card.hitTestable(), findsOneWidget);
        expect(tester.getRect(card), cardRect);
        expect(
          _byKey(const Key('roadmapSummaryIdentity')).hitTestable(),
          findsOneWidget,
        );
        expect(repo.progressCallCount, 1);
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'roadmap-winding-$width-$scale-$locale',
        );
      },
    );
  }

  testWidgets(
    'summary does not invent missing levels, percentage or completion',
    (tester) async {
      await tester.pumpWidget(
        _app(Scaffold(body: RoadmapSummary(progress: RoadmapProgress()))),
      );
      await tester.pumpAndSettle();
      expect(_byKey(const Key('roadmapSummaryCard')), findsNothing);
      expect(_text('A2'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('summary only displays supplied goal metadata', (tester) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: RoadmapSummary(progress: RoadmapProgress(percentCompleted: 42)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_text('42% hoàn thành'), findsOneWidget);
    expect(_byKey(const ValueKey('roadmapCurrentLevel')), findsNothing);
    expect(_byKey(const ValueKey('roadmapTargetLevel')), findsNothing);
    expect(_text('0 / 0 học phần'), findsNothing);

    await tester.pumpWidget(
      _app(
        Scaffold(
          body: RoadmapSummary(
            progress: RoadmapProgress(completedModules: 0, totalModules: 8),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_text('0 / 8 học phần'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(_byKey(const Key('roadmapSummaryProgress')), findsNothing);

    await tester.pumpWidget(
      _app(
        Scaffold(
          body: RoadmapSummary(
            progress: RoadmapProgress(targetCefrLevel: 'B2'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_text('B2'), findsOneWidget);
    expect(_byKey(const ValueKey('roadmapCurrentLevel')), findsNothing);
    expect(_byKey(const ValueKey('roadmapTargetLevel')), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsNothing);
    expect(_byKey(const Key('roadmapSummaryFooter')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final current in [1, 5, 9]) {
    testWidgets(
      'initial focus current stage $current/11 without earlier layout',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        final repo = FakeOnboardingRepository(
          progressLoader: () async =>
              Result.success(_progress(count: 11, current: current)),
        );
        await tester.pumpWidget(
          _app(RoadmapPage(repository: repo), boundary: boundary),
        );
        await tester.pumpAndSettle();
        final header = _byKey(ValueKey('roadmapWeek-$current'));
        expect(header.hitTestable(), findsOneWidget);
        final viewport = tester.getRect(find.byType(CustomScrollView));
        expect(
          tester.getTopLeft(header).dy,
          inInclusiveRange(viewport.top, viewport.top + viewport.height * .3),
        );
        expect(_text('Lesson $current/0'), findsNothing);
        expect(
          find.byType(RoadmapPathStage, skipOffstage: false).evaluate().length,
          lessThan(15),
        );
        expect(_byKey(const Key('roadmapReturnCurrent')), findsNothing);
        expect(repo.progressCallCount, 1);
        expect(tester.takeException(), isNull);
        if (current == 9) {
          await captureNavigation(tester, boundary, 'roadmap-stage9-390');
        }
      },
    );
  }

  testWidgets(
    'free scrolling, refresh, new current, version and rebuild do not recenter',
    (tester) async {
      var progress = _progress(count: 11, current: 5);
      final repo = FakeOnboardingRepository(
        progressLoader: () async => Result.success(progress),
      );
      await tester.pumpWidget(_app(RoadmapPage(repository: repo)));
      await tester.pumpAndSettle();
      final view = find.byType(CustomScrollView);
      await tester.drag(view, const Offset(0, -700));
      await tester.pumpAndSettle();
      final scroll = tester.widget<CustomScrollView>(view).controller!;
      final before = scroll.offset;
      expect(_byKey(const Key('roadmapReturnCurrent')), findsOneWidget);
      final returnButton = tester.widget<IconButton>(
        _byKey(const Key('roadmapReturnCurrent')),
      );
      expect(returnButton.tooltip, 'Về chặng hiện tại');
      expect(
        tester.getSize(_byKey(const Key('roadmapReturnCurrent'))),
        const Size(48, 48),
      );
      expect(_text('Về chặng hiện tại'), findsNothing);
      await tester.pumpWidget(_app(RoadmapPage(repository: repo), dark: true));
      await tester.pumpAndSettle();
      expect(scroll.offset, closeTo(before, 1));
      progress = _progress(count: 11, current: 3, version: 4);
      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      await refresh.onRefresh();
      await tester.pumpAndSettle();
      expect(scroll.offset, closeTo(before, 1));
      await tester.tap(_byKey(const Key('roadmapReturnCurrent')));
      await tester.pumpAndSettle();
      expect(
        _byKey(const ValueKey('roadmapWeek-3')).hitTestable(),
        findsOneWidget,
      );
      expect(_byKey(const Key('roadmapReturnCurrent')), findsNothing);
      await tester.drag(view, const Offset(0, 900));
      await tester.pumpAndSettle();
      expect(scroll.offset, lessThan(before));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('interaction during initial loading cancels automatic focus', (
    tester,
  ) async {
    final pending = Completer<Result<RoadmapProgress>>();
    final repo = FakeOnboardingRepository(progressLoader: () => pending.future);
    await tester.pumpWidget(_app(RoadmapPage(repository: repo)));
    await tester.pump();
    final gesture = await tester.startGesture(const Offset(180, 300));
    await gesture.moveBy(const Offset(0, -60));
    pending.complete(Result.success(_progress(count: 11, current: 9)));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(
      _byKey(const ValueKey('roadmapWeek-1')).hitTestable(),
      findsOneWidget,
    );
    expect(_byKey(const ValueKey('roadmapWeek-9')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('many modules stay lazy and opening details preserves the path', (
    tester,
  ) async {
    final repo = FakeOnboardingRepository(
      progressLoader: () async => Result.success(
        RoadmapProgress(
          currentWeek: 1,
          milestones: [
            OnboardingMilestone(
              weekNumber: 1,
              title: 'A real stage with many modules',
              modules: [
                for (var i = 0; i < 100; i++)
                  OnboardingRoadmapModule(
                    moduleKey: 'many-$i',
                    title: 'Module $i',
                    type: 'READING',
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
    expect(find.byType(ListTile), findsNothing);
    final header = _byKey(const ValueKey('roadmapWeek-1'));
    final before = tester.getTopLeft(header).dy;
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.byType(ListTile).evaluate().length, inExclusiveRange(0, 15));
    final chrome = _byKey(const Key('roadmapDetailsHeader'));
    final chromeRect = tester.getRect(chrome);
    final sheetRect = tester.getRect(_byKey(const Key('roadmapStageSheet')));
    await tester.drag(
      _byKey(const Key('roadmapStageSheetBody')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(chrome), chromeRect);
    await tester.drag(
      find.descendant(of: chrome, matching: find.byType(Text)).first,
      const Offset(0, 150),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(_byKey(const Key('roadmapStageSheet'))), sheetRect);
    expect(find.byType(DraggableScrollableSheet), findsNothing);
    expect(repo.progressCallCount, 1);
    await tester.tap(_byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(header).dy, closeTo(before, 1));
    expect(repo.progressCallCount, 1);
  });

  for (final (width, scale, locale, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.6, 'vi', false),
    (320.0, 2.0, 'en', true),
    (720.0, 1.0, 'en', false),
  ]) {
    testWidgets('path and stage details responsive $width/$scale/$locale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      final repo = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            currentWeek: 1,
            currentCefrLevel: 'A2',
            targetCefrLevel: 'B1',
            percentCompleted: 10.6,
            milestones: const [
              OnboardingMilestone(
                weekNumber: 1,
                title:
                    'A long stage title about travel and daily communication in English',
                description: 'The actual stage description from the backend.',
                progressPercent: 45,
                modules: [
                  _active,
                  OnboardingRoadmapModule(
                    moduleKey: 'second',
                    title: 'An accessible peer module with a long title',
                    type: 'READING',
                    isAccessible: true,
                  ),
                ],
              ),
            ],
          ),
        ),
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
      expect(_text('A2'), findsOneWidget);
      expect(_text('B1'), findsOneWidget);
      final node = tester.getRect(
        _byKey(const ValueKey('roadmapStageMarker-1')),
      );
      final viewport = tester.getRect(find.byType(CustomScrollView));
      expect(node.left, greaterThanOrEqualTo(viewport.left + 15.5));
      expect(node.right, lessThanOrEqualTo(viewport.right - 15.5));
      expect(
        _text(locale == 'vi' ? '10,6% hoàn thành' : '10.6% complete'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'roadmap-path-$width-$scale-$locale',
      );
      final marker = _byKey(const ValueKey('roadmapStageMarker-1'));
      await tester.ensureVisible(marker);
      await tester.pumpAndSettle();
      expect(marker.hitTestable(), findsOneWidget);
      await tester.tap(marker);
      await tester.pumpAndSettle();
      expect(_byKey(const Key('roadmapStageSheet')), findsOneWidget);
      expect(
        _text('The actual stage description from the backend.'),
        findsOneWidget,
      );
      expect(repo.progressCallCount, 1);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'roadmap-sheet-$width-$scale-$locale',
      );
    });
  }

  testWidgets(
    'locked lessons omit prerequisites and stage modules stay informational',
    (tester) async {
      final opened = <String>[];
      const stage = OnboardingMilestone(
        weekNumber: 8,
        title: 'Hotel',
        unlockCondition: RoadmapUnlockCondition(
          reasonCode: 'PREVIOUS_WEEK_REQUIRED',
          prerequisiteWeek: 7,
        ),
        modules: [
          OnboardingRoadmapModule(
            moduleKey: 'locked',
            title: 'Locked words',
            type: 'VOCABULARY',
            isAccessible: false,
            status: RoadmapModuleStatus.available,
          ),
          OnboardingRoadmapModule(
            moduleKey: 'peer',
            title: 'Available peer',
            type: 'READING',
            isAccessible: true,
            status: RoadmapModuleStatus.available,
          ),
          OnboardingRoadmapModule(
            moduleKey: 'future',
            title: 'Future module',
            type: 'FUTURE_TYPE',
            isAccessible: true,
            status: RoadmapModuleStatus.available,
          ),
          OnboardingRoadmapModule(
            moduleKey: 'final-pseudo',
            type: 'FINAL_TEST',
          ),
        ],
      );
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: RoadmapJourney(
              progress: RoadmapProgress(
                currentWeek: 1,
                milestones: const [stage],
              ),
              onOpen: (path) async => opened.add(path),
              onRefresh: () async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_byKey(const ValueKey('roadmapWeek-8')));
      await tester.pumpAndSettle();
      expect(_text('Hoàn thành chặng 7 để mở khóa.'), findsNothing);
      expect(
        _byKey(const ValueKey('roadmapSheetModule-final-pseudo')),
        findsNothing,
      );
      expect(opened, isEmpty);
      final peer = _byKey(const ValueKey('roadmapSheetModule-peer'));
      final panel = tester.widget<Material>(
        _byKey(const ValueKey('roadmapLessonPanel-peer')),
      );
      expect(
        (panel.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(8),
      );
      final lessonTheme = Theme.of(tester.element(peer));
      expect(
        lessonTheme.highlightColor,
        lessonTheme.colorScheme.primary.withValues(alpha: .05),
      );
      await tester.ensureVisible(peer);
      await tester.tap(peer);
      await tester.pumpAndSettle();
      expect(opened, isEmpty);
      expect(_byKey(const Key('roadmapStageSheet')), findsOneWidget);
      await tester.tap(_byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      await tester.tap(_byKey(const ValueKey('roadmapWeek-8')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ListTile>(
              _byKey(const ValueKey('roadmapSheetModule-future')),
            )
            .onTap,
        isNull,
      );
    },
  );

  test(
    'stage permission and every module destination remain backend-owned',
    () {
      expect(
        roadmapStageAllows(const OnboardingMilestone(isAccessible: false)),
        false,
      );
      expect(
        roadmapStageAllows(const OnboardingMilestone(status: 'LOCKED')),
        false,
      );
      expect(roadmapModuleDestination(_active), AppRoutes.vocabularyTopic(9));
      for (final type in [
        'VOCABULARY',
        'PRONUNCIATION',
        'SPEAKING',
        'READING',
        'LISTENING',
        'GRAMMAR',
      ]) {
        expect(
          roadmapModuleDestination(
            OnboardingRoadmapModule(type: type, isAccessible: true),
          ),
          isNotNull,
        );
        expect(
          roadmapModuleDestination(
            OnboardingRoadmapModule(type: type, isAccessible: false),
          ),
          isNull,
        );
      }
      expect(
        roadmapModuleDestination(
          const OnboardingRoadmapModule(
            type: 'FUTURE_TYPE',
            isAccessible: true,
          ),
        ),
        isNull,
      );
    },
  );

  testWidgets(
    'locked stage and lesson omit metrics and prerequisites without enabling navigation',
    (tester) async {
      tester.view.physicalSize = const Size(320, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      const stage = OnboardingMilestone(
        weekNumber: 2,
        isAccessible: false,
        progressPercent: 0,
        modules: [
          OnboardingRoadmapModule(
            moduleKey: 'blocked',
            title: 'Locked lesson',
            type: 'READING',
            isAccessible: false,
            status: RoadmapModuleStatus.locked,
            doneCount: 0,
            totalCount: 12,
            progressPercent: 0,
            unlockCondition: RoadmapUnlockCondition(
              reasonCode: 'PREVIOUS_WEEK_REQUIRED',
              prerequisiteWeek: 1,
            ),
          ),
        ],
      );
      final opened = <String>[];
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: RoadmapJourney(
              progress: RoadmapProgress(
                currentWeek: 1,
                milestones: const [stage],
              ),
              onOpen: (path) async => opened.add(path),
              onRefresh: () async {},
            ),
          ),
          scale: 1.6,
          boundary: boundary,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_byKey(const ValueKey('roadmapWeek-2')));
      await tester.pumpAndSettle();
      final tile = tester.widget<ListTile>(
        _byKey(const ValueKey('roadmapSheetModule-blocked')),
      );
      expect(_text('Hoàn thành chặng 1 để mở khóa.'), findsNothing);
      expect(_text('0/12'), findsNothing);
      expect(_text('0%'), findsNothing);
      final sheet = _byKey(const Key('roadmapStageSheet'));
      expect(
        find.descendant(
          of: sheet,
          matching: find.byType(LinearProgressIndicator),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: sheet, matching: _text('Chưa mở')),
        findsNWidgets(2),
      );
      expect(_text('PREVIOUS_WEEK_REQUIRED'), findsNothing);
      expect(tile.onTap, isNull);
      expect(opened, isEmpty);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'roadmap-module-unlock-320-1.6-vi',
      );
    },
  );

  testWidgets(
    'completed, active, available and locked have distinct non-color indicators',
    (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: RoadmapJourney(
              progress: RoadmapProgress(
                currentWeek: 1,
                milestones: [
                  OnboardingMilestone(
                    weekNumber: 1,
                    modules: [
                      for (final status in [
                        RoadmapModuleStatus.completed,
                        RoadmapModuleStatus.inProgress,
                        RoadmapModuleStatus.available,
                        RoadmapModuleStatus.locked,
                      ])
                        OnboardingRoadmapModule(
                          moduleKey: status.name,
                          title: status.name,
                          type: 'VOCABULARY',
                          status: status,
                        ),
                    ],
                  ),
                ],
              ),
              onOpen: (_) async {},
              onRefresh: () async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_byKey(const ValueKey('roadmapWeek-1')));
      await tester.pumpAndSettle();
      expect(_byIcon(Icons.check_rounded), findsOneWidget);
      expect(_byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(_byIcon(Icons.school_outlined), findsOneWidget);
      expect(_text('Chưa mở'), findsOneWidget);
    },
  );

  testWidgets(
    'error retry, empty response and refresh retain content with shared banner',
    (tester) async {
      var result = const Result<RoadmapProgress>.failure(
        AppFailure(
          code: AppErrorCode.networkUnavailable,
          message: 'raw secret error',
        ),
      );
      Completer<Result<RoadmapProgress>>? pending;
      final repo = FakeOnboardingRepository(
        progressLoader: () => pending?.future ?? Future.value(result),
      );
      await tester.pumpWidget(_app(RoadmapPage(repository: repo)));
      await tester.pumpAndSettle();
      expect(find.byType(RoadmapSkeleton), findsNothing);
      expect(_text('Không thể tải lộ trình'), findsOneWidget);
      expect(find.textContaining('raw secret'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      result = Result.success(RoadmapProgress(percentCompleted: 35));
      await tester.tap(_byKey(const Key('roadmapRetry')));
      await tester.pumpAndSettle();
      expect(_text('Chưa có lộ trình'), findsOneWidget);
      pending = Completer<Result<RoadmapProgress>>();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 350));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(repo.progressCallCount, 3);
      expect(_text('35% hoàn thành'), findsOneWidget);
      pending.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'offline'),
        ),
      );
      await tester.pumpAndSettle();
      expect(_text('35% hoàn thành'), findsOneWidget);
      expect(_byKey(const Key('appNotificationBanner')), findsOneWidget);
    },
  );

  testWidgets(
    'today plan footer refreshes existing route on return without moving position',
    (tester) async {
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
          GoRoute(
            path: AppRoutes.todayPlan,
            builder: (_, _) => const Scaffold(body: Text('Today plan')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_byKey(const ValueKey('roadmapWeek-1')));
      await tester.pumpAndSettle();
      await tester.tap(_byKey(const Key('roadmapTodayPlan')));
      await tester.pumpAndSettle();
      expect(_text('Today plan'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(repo.progressCallCount, 2);
      expect(
        _byKey(const ValueKey('roadmapWeek-1')).hitTestable(),
        findsOneWidget,
      );
    },
  );

  test(
    'stage-only rows preserve unnumbered stages without inventing numbers',
    () {
      final rows = roadmapPathEntries(
        RoadmapProgress(
          milestones: const [
            OnboardingMilestone(
              weekNumber: 1,
              modules: [
                OnboardingRoadmapModule(type: 'FINAL_TEST'),
                OnboardingRoadmapModule(type: 'READING', moduleKey: 'read'),
              ],
            ),
            OnboardingMilestone(title: 'Unnumbered', modules: []),
          ],
        ),
      );
      expect(rows.length, 2);
      expect(rows.last.stage.weekNumber, isNull);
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
      final boundary = GlobalKey();

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: _app(RoadmapPage(repository: onboarding), boundary: boundary),
        ),
      );
      await tester.pumpAndSettle();
      await _revealFinal(tester);

      final lastWeekTop = tester
          .getTopLeft(_byKey(const ValueKey('roadmapWeek-3')))
          .dy;
      final summitTop = tester
          .getTopLeft(_byKey(const Key('roadmapFinalAssessment')))
          .dy;
      expect(summitTop, greaterThan(lastWeekTop));

      expect(_text('Đánh giá cuối lộ trình'), findsNothing);
      expect(_byKey(const Key('roadmapSummitLockedBadge')), findsOneWidget);
      expect(finalRepo.startCalls, 0);
      await captureNavigation(tester, boundary, 'roadmap-final-medallion');
      await _openFinalDetails(tester);
      expect(_text('Đánh giá cuối lộ trình'), findsOneWidget);
      expect(_byKey(const Key('roadmapFinalOverview')), findsOneWidget);
      expect(_byKey(const Key('roadmapSummitArtwork')), findsOneWidget);
      final medal = tester.widget<DecoratedBox>(
        _byKey(const Key('roadmapSummitMedal')),
      );
      expect(
        (medal.decoration as BoxDecoration).color,
        Theme.of(
          tester.element(_byKey(const Key('roadmapFinalSheet'))),
        ).colorScheme.primary,
      );
      expect(
        _text('Đánh giá năng lực để xây dựng lộ trình tiếp theo.'),
        findsOneWidget,
      );
      expect(
        _text('Cần hoàn thành thêm 2 bài học bắt buộc trong tuần 3.'),
        findsOneWidget,
      );
      expect(_byKey(const Key('roadmapSummitLockedBadge')), findsOneWidget);
      expect(_byKey(const Key('roadmapSummitStartButton')), findsNothing);
      expect(finalRepo.startCalls, 0);
      final locked = _byKey(const Key('roadmapSummitLockedAction'));
      expect(tester.widget<FilledButton>(locked).onPressed, isNull);
      final headerRect = tester.getRect(
        _byKey(const Key('roadmapDetailsHeader')),
      );
      final footerRect = tester.getRect(
        _byKey(const Key('roadmapDetailsFooter')),
      );
      await tester.drag(
        _byKey(const Key('roadmapFinalSheetBody')),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(_byKey(const Key('roadmapDetailsHeader'))),
        headerRect,
      );
      expect(
        tester.getRect(_byKey(const Key('roadmapDetailsFooter'))),
        footerRect,
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, boundary, 'roadmap-final-locked');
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
      await _revealFinal(tester);

      expect(finalRepo.startCalls, 0);
      final startButton = _byKey(const Key('roadmapSummitStartButton'));
      expect(startButton, findsNothing);
      await _openFinalDetails(tester);
      expect(startButton, findsOneWidget);
      expect(_text('Bắt đầu đánh giá'), findsOneWidget);

      await tester.ensureVisible(startButton);
      await tester.pumpAndSettle();
      await _revealFinal(tester);
      await tester.tap(startButton);
      await tester.pumpAndSettle();
      await _revealFinal(tester);

      expect(find.byType(FinalAssessmentPage), findsOneWidget);
      expect(finalRepo.startCalls, 0);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await _revealFinal(tester);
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
      await _revealFinal(tester);

      await _openFinalDetails(tester);
      final continueButton = _byKey(const Key('roadmapSummitContinueButton'));
      expect(continueButton, findsOneWidget);
      expect(_text('Tiếp tục bài đánh giá'), findsOneWidget);

      await tester.ensureVisible(continueButton);
      await tester.pumpAndSettle();
      await _revealFinal(tester);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();
      await _revealFinal(tester);

      expect(find.byType(FinalAssessmentSessionPage), findsOneWidget);
      expect(_text('Choose the correct answer.'), findsOneWidget);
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
      await _revealFinal(tester);

      expect(_byKey(const Key('roadmapSummitCompletedBadge')), findsNothing);
      expect(_byKey(const Key('roadmapSummitLockedBadge')), findsOneWidget);

      // Now report matches current roadmapVersion 3 -> Completed state!
      finalRepo.currentReport = finalReport(version: 3);
      await cubit.refresh(force: true);
      await tester.pumpAndSettle();
      await _revealFinal(tester);

      expect(_byKey(const Key('roadmapSummitCompletedBadge')), findsOneWidget);
      await _openFinalDetails(tester);
      expect(_text('Đã hoàn thành'), findsOneWidget);
      expect(_text('A1 → A2'), findsOneWidget);

      final resultButton = _byKey(const Key('roadmapSummitResultButton'));
      await tester.ensureVisible(resultButton);
      await tester.pumpAndSettle();
      await _revealFinal(tester);
      await tester.tap(resultButton);
      await tester.pumpAndSettle();
      await _revealFinal(tester);

      expect(find.byType(FinalAssessmentReportPage), findsOneWidget);

      // Simulate backend activating next personalized roadmap version 4.
      currentVersion = 4;
      weekTitle = 'Lộ trình mới cá nhân hóa v4';
      finalRepo.access = const Result.success(
        FinalEligibility(eligible: false, roadmapVersion: 4),
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await _revealFinal(tester);

      expect(
        find.textContaining('Lộ trình mới cá nhân hóa v4', skipOffstage: false),
        findsOneWidget,
      );
      expect(_byKey(const Key('roadmapSummitCompletedBadge')), findsNothing);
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
      await _revealFinal(tester);

      // Stage access is independent from final-assessment eligibility.
      expect(_byKey(const ValueKey('roadmapWeek-1')), findsOneWidget);
      expect(_text('Daily routines and habits'), findsNothing);
      expect(_byKey(const Key('roadmapSummitLoading')), findsOneWidget);
      expect(_byKey(const Key('roadmapSummitLockedBadge')), findsNothing);
      await _openFinalDetails(tester);
      expect(_byKey(const Key('roadmapSummitSheetLoading')), findsOneWidget);
      expect(_byKey(const Key('roadmapSummitStartButton')), findsNothing);

      // Eligibility fails -> retry button shown, never locked permanently.
      finalRepo
        ..delayedAccess = null
        ..access = const Result.failure(finalTimeout);
      pendingEligibility.complete(const Result.failure(finalTimeout));
      await tester.pumpAndSettle();

      final retryButton = _byKey(const Key('roadmapSummitRetry'));
      expect(retryButton, findsOneWidget);
      expect(_byKey(const Key('roadmapSummitLockedBadge')), findsNothing);

      // Retry succeeds -> transitions cleanly to eligible state.
      finalRepo.access = const Result.success(finalReady);
      await tester.ensureVisible(retryButton);
      await tester.pumpAndSettle();
      await tester.tap(retryButton);
      await tester.pumpAndSettle();

      expect(_byKey(const Key('roadmapSummitStartButton')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'root stage and assessment sheets cover nested navigation and keep endpoint reachable',
    (tester) async {
      final boundary = GlobalKey();
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final onboarding = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            roadmapVersion: 3,
            currentWeek: 2,
            milestones: _progress(count: 11, current: 2).milestones,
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
              body: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => RoadmapPage(repository: onboarding),
                ),
              ),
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
            boundary: boundary,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final navSurfaceRect = tester.getRect(
        _byKey(const Key('appShellNavSurface')),
      );
      await tester.tap(_byKey(const ValueKey('roadmapWeek-2')));
      await tester.pumpAndSettle();
      final stageSheet = _byKey(const Key('roadmapStageSheet'));
      final rootNavigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      expect(
        ModalRoute.of(tester.element(stageSheet))!.navigator,
        same(rootNavigator),
      );
      expect(
        tester.getRect(stageSheet).bottom,
        greaterThan(navSurfaceRect.bottom),
      );
      expect(find.text('Hồ sơ').hitTestable(), findsNothing);
      await captureNavigation(
        tester,
        boundary,
        'roadmap-stage-covers-navigation',
      );
      await tester.tap(_byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      await _revealFinal(tester);

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await _revealFinal(tester);

      final summitRect = tester.getRect(
        _byKey(const Key('roadmapFinalAssessment')),
      );
      final badgeRect = tester.getRect(
        _byKey(const Key('roadmapSummitDetailsButton')),
      );
      expect(badgeRect.bottom, lessThan(navSurfaceRect.top));
      expect(summitRect.bottom, lessThan(navSurfaceRect.top));
      final returnButton = _byKey(const Key('roadmapReturnCurrent'));
      expect(returnButton.hitTestable(), findsOneWidget);
      expect(tester.getRect(returnButton).bottom, lessThan(navSurfaceRect.top));
      expect(tester.getRect(returnButton).right, closeTo(344, 1));
      expect(
        tester.widget<IconButton>(returnButton).icon,
        isA<Icon>().having(
          (icon) => icon.icon,
          'direction',
          Icons.arrow_upward_rounded,
        ),
      );
      await captureNavigation(
        tester,
        boundary,
        'roadmap-floating-return-and-medal',
      );
      await _openFinalDetails(tester);
      final finalSheet = _byKey(const Key('roadmapFinalSheet'));
      expect(
        ModalRoute.of(tester.element(finalSheet))!.navigator,
        same(rootNavigator),
      );
      expect(
        tester.getRect(finalSheet).bottom,
        greaterThan(navSurfaceRect.bottom),
      );
      expect(find.text('Hồ sơ').hitTestable(), findsNothing);
      expect(_byKey(const Key('roadmapSummitStartButton')), findsOneWidget);
      expect(finalRepo.startCalls, 0);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'roadmap-final-covers-navigation',
      );
    },
  );

  for (final (width, scale, locale, dark, ready) in [
    (390.0, 1.0, 'vi', false, false),
    (320.0, 1.6, 'vi', false, true),
    (320.0, 2.0, 'en', true, false),
  ]) {
    testWidgets('assessment medallion and live details $width/$scale/$locale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      final onboarding = FakeOnboardingRepository(
        progressLoader: () async => Result.success(
          RoadmapProgress(
            roadmapVersion: 3,
            currentWeek: 1,
            currentCefrLevel: 'A2',
            targetCefrLevel: 'B1',
            percentCompleted: 10.6,
            milestones: const [
              OnboardingMilestone(
                weekNumber: 1,
                title: 'Du lịch & Khám phá',
                status: 'IN_PROGRESS',
                isCompleted: false,
                isAccessible: true,
                progressPercent: 35.7,
                modules: [
                  OnboardingRoadmapModule(
                    moduleKey: 'complete',
                    title: 'Từ vựng: Du lịch & Khám phá',
                    type: 'VOCABULARY',
                    isCompleted: true,
                    status: RoadmapModuleStatus.completed,
                    doneCount: 2,
                    totalCount: 2,
                    progressPercent: 100,
                  ),
                  OnboardingRoadmapModule(
                    moduleKey: 'ipa',
                    title: 'Nguyên âm đơn IPA',
                    type: 'IPA_PRONUNCIATION',
                    status: RoadmapModuleStatus.inProgress,
                    doneCount: 3,
                    totalCount: 12,
                    progressPercent: 25,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      final finalRepo = FakeFinalRepository()
        ..access = ready
            ? const Result.success(finalReady)
            : const Result.success(
                FinalEligibility(
                  eligible: false,
                  roadmapVersion: 3,
                  reason:
                      'Complete the remaining modules before starting the final assessment.',
                ),
              );
      final cubit = FinalAssessmentCubit(finalRepo, onboarding);
      addTearDown(cubit.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: _app(
            RoadmapPage(repository: onboarding),
            locale: locale,
            scale: scale,
            dark: dark,
            boundary: boundary,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'roadmap-medallions-$width-$scale-$locale',
      );
      await _openFinalDetails(tester);
      expect(finalRepo.startCalls, 0);
      expect(
        _byKey(const Key('roadmapSummitStartButton')),
        ready ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'roadmap-final-sheet-$width-$scale-$locale',
      );
    });
  }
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
