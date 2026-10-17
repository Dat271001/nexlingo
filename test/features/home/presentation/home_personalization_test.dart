import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_personalization_page.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_season_cubit.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_season_presentation.dart';
import 'package:nexlingo/features/home/presentation/seasonal/seasonal_home_header.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/notification_test_support.dart';
import '../../adaptive_learning/adaptive_fixtures.dart';
import '../helpers/pump_home_transitions.dart';
import '../home_season_test.dart' show SeasonFake;

void main() {
  setUpNotificationTests();
  setUpAll(loadNavigationCaptureFonts);
  testWidgets('swipe previews only; Back discards; Apply persists once', (
    tester,
  ) async {
    final repo = SeasonFake();
    final (cubit, plan, router) = await pumpPersonalization(tester, repo);
    expect(plan.calls, 1);
    await tester.drag(
      find.byKey(const Key('homeSeasonCarousel')),
      const Offset(-300, 0),
    );
    await pumpHomeTransitions(tester);
    expect(
      tester
          .widget<Semantics>(find.byKey(const Key('chooseSeason-autumn')))
          .properties
          .selected,
      isTrue,
    );
    expect(repo.writes, isEmpty);
    expect(cubit.state.season, HomeSeason.summer);
    await tester.tap(find.byKey(const Key('homePersonalizationBack')));
    await pumpHomeTransitions(tester);
    expect(router.state.uri.path, AppRoutes.home);
    unawaited(router.push<void>(AppRoutes.homePersonalization));
    await pumpHomeTransitions(tester);
    expect(
      tester
          .widget<Semantics>(find.byKey(const Key('chooseSeason-summer')))
          .properties
          .selected,
      isTrue,
    );
    await tester.tap(find.byKey(const Key('chooseSeason-winter')));
    await pumpHomeTransitions(tester);
    await tester.tap(find.byKey(const Key('applyHomeSeason')));
    await pumpHomeTransitions(tester);
    expect(router.state.uri.path, AppRoutes.home);
    expect(repo.writes, [HomeSeason.winter]);
    expect(cubit.state.season, HomeSeason.winter);
    expect(plan.calls, 1);
    expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
  });

  testWidgets(
    'pending save locks input and Back; failure uses banner and permits retry',
    (tester) async {
      final repo = SeasonFake()..pendingSave = Completer<void>();
      final (cubit, plan, router) = await pumpPersonalization(tester, repo);
      await tester.tap(find.byKey(const Key('chooseSeason-spring')));
      await pumpHomeTransitions(tester);
      await tester.tap(find.byKey(const Key('applyHomeSeason')));
      await tester.pump();
      expect(find.byKey(const ValueKey<String>('loading')), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('applyHomeSeason')))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<Semantics>(find.byKey(const Key('chooseSeason-winter')))
            .properties
            .enabled,
        isFalse,
      );
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(router.state.uri.path, AppRoutes.homePersonalization);
      repo.pendingSave!.completeError(StateError('failed'));
      await pumpHomeTransitions(tester);
      expect(cubit.state.season, HomeSeason.summer);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(find.byType(HomePersonalizationPage), findsOneWidget);
      repo.pendingSave = null;
      await tester.tap(find.byKey(const Key('applyHomeSeason')));
      await pumpHomeTransitions(tester);
      expect(repo.writes, [HomeSeason.spring, HomeSeason.spring]);
      expect(plan.calls, 1);
    },
  );

  testWidgets(
    'saved season shows applied state without writes; direct Back reaches Home',
    (tester) async {
      final repo = SeasonFake();
      final (_, plan, router) = await pumpPersonalization(
        tester,
        repo,
        direct: true,
      );
      expect(find.text('Đã áp dụng'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('applyHomeSeason')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('chooseSeason-autumn')));
      await pumpHomeTransitions(tester);
      expect(find.text('Áp dụng'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('applyHomeSeason')))
            .onPressed,
        isNotNull,
      );
      await tester.tap(find.byKey(const Key('chooseSeason-summer')));
      await pumpHomeTransitions(tester);
      expect(find.text('Đã áp dụng'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('applyHomeSeason')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('homePersonalizationBack')));
      await pumpHomeTransitions(tester);
      expect(router.state.uri.path, AppRoutes.home);
      expect(repo.writes, isEmpty);
      expect(plan.calls, 1);
    },
  );

  testWidgets(
    'rapid switching and Back during animation never persist a draft',
    (tester) async {
      final repo = SeasonFake();
      final (_, plan, router) = await pumpPersonalization(tester, repo);
      for (final name in ['winter', 'spring', 'autumn']) {
        await tester.tap(find.byKey(Key('chooseSeason-$name')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const Key('homePersonalizationBack')));
      await pumpHomeTransitions(tester);
      expect(router.state.uri.path, AppRoutes.home);
      expect(repo.writes, isEmpty);
      expect(plan.calls, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Apply during a thumbnail animation saves the explicitly selected season',
    (tester) async {
      final repo = SeasonFake();
      final (cubit, _, router) = await pumpPersonalization(tester, repo);
      await tester.tap(find.byKey(const Key('chooseSeason-winter')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('applyHomeSeason')));
      await pumpHomeTransitions(tester);
      expect(repo.writes, [HomeSeason.winter]);
      expect(cubit.state.season, HomeSeason.winter);
      expect(router.state.uri.path, AppRoutes.home);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'delayed preference restoration blocks edits and restores saved preview',
    (tester) async {
      final repo = SeasonFake()..pendingRead = Completer<HomeSeason>();
      await pumpPersonalization(tester, repo, waitForSeason: false);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('applyHomeSeason')))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<Semantics>(find.byKey(const Key('chooseSeason-winter')))
            .properties
            .enabled,
        isFalse,
      );
      expect(
        tester
            .widget<SeasonalHomeHeader>(find.byType(SeasonalHomeHeader).first)
            .artwork,
        isNull,
      );
      repo.pendingRead!.complete(HomeSeason.winter);
      await pumpHomeTransitions(tester);
      expect(
        tester
            .widget<Semantics>(find.byKey(const Key('chooseSeason-winter')))
            .properties
            .selected,
        isTrue,
      );
      expect(repo.writes, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, height, scale, language, dark) in [
    (390.0, 844.0, 1.0, 'vi', false),
    (320.0, 568.0, 2.0, 'vi', false),
    (430.0, 932.0, 1.6, 'en', true),
    (720.0, 420.0, 1.3, 'en', false),
  ]) {
    testWidgets('season previews fit $width/$height/$scale/$language/$dark', (
      tester,
    ) async {
      final repo = SeasonFake();
      final capture = GlobalKey();
      final (_, plan, _) = await pumpPersonalization(
        tester,
        repo,
        size: Size(width, height),
        scale: scale,
        language: language,
        dark: dark,
        capture: capture,
        reduceMotion: true,
      );
      for (final season in HomeSeason.values) {
        await tester.tap(find.byKey(ValueKey('chooseSeason-${season.name}')));
        await pumpHomeTransitions(tester);
        final selector = tester.widget<Semantics>(
          find.byKey(ValueKey('chooseSeason-${season.name}')),
        );
        expect(selector.properties.selected, isTrue);
        expect(selector.properties.button, isTrue);
        expect(
          selector.properties.label,
          season.label(
            AppLocalizations.of(
              tester.element(find.byType(HomePersonalizationPage)),
            ),
          ),
        );
        expect(
          tester
              .getSize(find.byKey(ValueKey('chooseSeason-${season.name}')))
              .width,
          greaterThanOrEqualTo(48),
        );
        final preview = find.byKey(ValueKey('seasonPreview-${season.name}'));
        final hero = find.descendant(
          of: preview,
          matching: find.byType(SeasonalHomeHeader),
        );
        expect(tester.widget<SeasonalHomeHeader>(hero).artwork, season.artwork);
        expect(tester.widget<SeasonalHomeHeader>(hero).bottomOverlap, 0);
        final transition = find.descendant(
          of: hero,
          matching: find.byKey(const Key('homeScenicTransition')),
        );
        final gradient =
            (tester.widget<DecoratedBox>(transition).decoration
                        as BoxDecoration)
                    .gradient!
                as LinearGradient;
        final colors = Theme.of(tester.element(hero)).colorScheme;
        expect(gradient.colors.last, colors.surface);
        expect(tester.getRect(transition).bottom, tester.getRect(hero).bottom);
        expect(find.byKey(const Key('homePlanAction')), findsNothing);
        final pageWidth = width > 480 ? 480.0 : width;
        expect(tester.getSize(hero).width, pageWidth - 42);
        final frame = find.byKey(ValueKey('seasonPreviewFrame-${season.name}'));
        expect(tester.getRect(frame).left, (width - pageWidth) / 2 + 20);
        expect(tester.getRect(frame).right, (width + pageWidth) / 2 - 20);
        final border =
            tester.widget<DecoratedBox>(frame).decoration as BoxDecoration;
        expect(border.border, Border.all(color: colors.outlineVariant));
        expect(
          find.descendant(of: frame, matching: find.byType(ClipRRect)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: preview,
            matching: find.text(
              season.description(AppLocalizations.of(tester.element(hero))),
            ),
          ),
          findsNothing,
        );
        final l = AppLocalizations.of(tester.element(hero));
        expect(find.text(l.homePersonalizationBody), findsNothing);
        expect(find.text(season.label(l)), findsOneWidget);
        final appBar = tester.widget<AppBar>(find.byType(AppBar));
        final appBarTheme = Theme.of(
          tester.element(find.byType(AppBar)),
        ).appBarTheme;
        expect(appBar.centerTitle, isTrue);
        expect(appBarTheme.backgroundColor, colors.surface);
        expect(appBarTheme.titleTextStyle!.color, colors.onSurface);
        final standardTitle = navigationCaptureTheme(
          AppTheme.light(),
        ).appBarTheme.titleTextStyle!;
        expect(appBarTheme.titleTextStyle!.fontSize, standardTitle.fontSize);
        expect(
          appBarTheme.titleTextStyle!.fontWeight,
          standardTitle.fontWeight,
        );
        expect(
          appBarTheme.titleTextStyle!.fontFamily,
          standardTitle.fontFamily,
        );
        final title = find.text(l.homePersonalizationTitle);
        expect(tester.widget<Text>(title).textAlign, TextAlign.center);
        expect(
          tester.getCenter(title).dx,
          closeTo(tester.getCenter(find.byType(AppBar)).dx, 0.5),
        );
        final titleParagraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: title, matching: find.byType(RichText)),
        );
        expect(titleParagraph.didExceedMaxLines, isFalse);
        expect(
          find.byKey(const Key('applyHomeSeason')).hitTestable(),
          findsOneWidget,
        );
        expect(
          tester
              .widget<Scaffold>(
                find.byKey(const Key('homePersonalizationPage')),
              )
              .backgroundColor,
          colors.surface,
        );
        final thumbnails = find.descendant(
          of: find.byKey(ValueKey('chooseSeason-${season.name}')),
          matching: find.byType(Image),
        );
        expect(
          (tester.widget<Image>(thumbnails).image as ResizeImage).width,
          lessThanOrEqualTo(320),
        );
        await captureNavigation(
          tester,
          capture,
          'initial-${season.name}-$width-$scale-$language',
        );
        final action = find.descendant(
          of: preview,
          matching: find.byKey(const Key('homePersonalizeAction')),
        );
        await tester.ensureVisible(action);
        await pumpHomeTransitions(tester);
        final paragraphFinders = find.descendant(
          of: preview,
          matching: find.byType(RichText),
        );
        for (final element in paragraphFinders.evaluate()) {
          final paragraph = element.renderObject! as RenderParagraph;
          if (paragraph.maxLines == 1 &&
              paragraph.overflow == TextOverflow.ellipsis) {
            // Header identity is intentionally one line, as on the real Home.
            expect(paragraph.size.width, greaterThan(0));
            continue;
          }
          expect(
            paragraph.didExceedMaxLines,
            isFalse,
            reason: paragraph.text.toPlainText(),
          );
        }
        expect(find.byType(BackdropFilter), findsNothing);
        await captureNavigation(
          tester,
          capture,
          'season-${season.name}-$width-$scale-$language',
        );
        expect(tester.takeException(), isNull);
      }
      expect(repo.writes, isEmpty);
      expect(plan.calls, 1);
    });
  }
  testWidgets(
    'without Today Plan data personalization remains usable and does not fetch',
    (tester) async {
      final repo = SeasonFake();
      final (_, plan, _) = await pumpPersonalization(
        tester,
        repo,
        loadPlan: false,
        reduceMotion: true,
      );
      await tester.tap(find.byKey(const Key('chooseSeason-winter')));
      await pumpHomeTransitions(tester);
      await tester.tap(find.byKey(const Key('applyHomeSeason')));
      await pumpHomeTransitions(tester);
      expect(repo.writes, [HomeSeason.winter]);
      expect(plan.calls, 0);
    },
  );

  testWidgets(
    'season selection respects safe insets, density and reduced motion',
    (tester) async {
      final repo = SeasonFake();
      await pumpPersonalization(
        tester,
        repo,
        dpr: 3,
        size: const Size(390, 844),
        safeArea: const EdgeInsets.only(top: 59, bottom: 34),
        reduceMotion: true,
      );
      expect(
        tester.getRect(find.byKey(const Key('homePersonalizationBack'))).top,
        greaterThanOrEqualTo(59),
      );
      expect(
        tester.getRect(find.byKey(const Key('applyHomeSeason'))).bottom,
        lessThanOrEqualTo(810),
      );
      for (final season in HomeSeason.values) {
        await tester.tap(find.byKey(ValueKey('chooseSeason-${season.name}')));
        await tester.pump();
        expect(
          tester
              .widget<PageView>(find.byKey(const Key('homeSeasonCarousel')))
              .controller!
              .page,
          season.index,
        );
        for (final element in find.byType(AnimatedContainer).evaluate()) {
          expect((element.widget as AnimatedContainer).duration, Duration.zero);
        }
        expect(tester.takeException(), isNull);
      }
      expect(repo.writes, isEmpty);
    },
  );
}

Future<(HomeSeasonCubit, AdaptiveFakeRepository, GoRouter)> pumpPersonalization(
  WidgetTester tester,
  SeasonFake repo, {
  Size size = const Size(390, 844),
  double scale = 1,
  double dpr = 1,
  EdgeInsets safeArea = EdgeInsets.zero,
  String language = 'vi',
  bool dark = false,
  bool direct = false,
  bool reduceMotion = false,
  bool loadPlan = true,
  bool waitForSeason = true,
  GlobalKey? capture,
}) async {
  tester.view.physicalSize = size * dpr;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final cubit = HomeSeasonCubit(repo, 'a');
  final plan = AdaptiveFakeRepository();
  final planCubit = TodayPlanCubit(plan);
  if (waitForSeason) {
    await cubit.load();
  } else {
    unawaited(cubit.load());
  }
  if (loadPlan) await planCubit.ensureLoaded();
  addTearDown(cubit.close);
  addTearDown(planCubit.close);
  final router = GoRouter(
    initialLocation: direct ? AppRoutes.homePersonalization : AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (_, _) => const Scaffold(body: Text('Home')),
      ),
      GoRoute(
        path: AppRoutes.homePersonalization,
        builder: (_, _) => const HomePersonalizationPage(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: cubit),
        BlocProvider.value(value: planCubit),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
        ),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reduceMotion,
            padding: safeArea,
            viewPadding: safeArea,
          ),
          child: RepaintBoundary(
            key: capture,
            child: buildTestNotificationHost(context, child),
          ),
        ),
      ),
    ),
  );
  await pumpHomeTransitions(tester);
  if (!direct) {
    unawaited(router.push<void>(AppRoutes.homePersonalization));
    await pumpHomeTransitions(tester);
  }
  return (cubit, plan, router);
}
