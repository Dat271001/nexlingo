import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/app/router/app_shell.dart';
import 'package:nexlingo/app/seasonal_home_scope.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/adaptive_learning_scope.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_personalization_page.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_season_cubit.dart';
import 'package:nexlingo/features/home/presentation/seasonal/seasonal_artwork.dart';
import 'package:nexlingo/features/home/presentation/seasonal/seasonal_home_header.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/vocabulary_routes.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_network_image_cache.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/flutter_sdk_fonts.dart';
import '../../../helpers/notification_test_support.dart';
import '../../adaptive_learning/adaptive_fixtures.dart';
import '../../vocabulary/helpers/vocabulary_fakes.dart';
import '../helpers/pump_home_transitions.dart';

class _Repository extends VocabularyFakeRepository {
  VocabularyStats stats = const VocabularyStats(totalXp: 770, currentStreak: 7);
  VocabularySummary summary = const VocabularySummary(
    total: 40,
    masteredCount: 12,
    dueTodayCount: 5,
  );
  bool failStats = false, failSummary = false;
  int statsCalls = 0, summaryCalls = 0;
  Completer<Result<VocabularyStats>>? pendingStats;
  Completer<Result<VocabularySummary>>? pendingSummary;

  @override
  Future<Result<VocabularyStats>> getStats() async {
    statsCalls++;
    if (pendingStats != null) return pendingStats!.future;
    return failStats
        ? const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'fixture',
            ),
          )
        : Result.success(stats);
  }

  @override
  Future<Result<VocabularySummary>> getSummary() async {
    summaryCalls++;
    if (pendingSummary != null) return pendingSummary!.future;
    return failSummary
        ? const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'fixture',
            ),
          )
        : Result.success(summary);
  }
}

void main() {
  setUpNotificationTests();
  testWidgets(
    'seasonal entry scrolls, cancels and applies without data reads or scroll resets',
    (tester) async {
      final repo = _Repository();
      final plan = AdaptiveFakeRepository();
      final router = await _pump(tester, repo: repo, adaptive: plan);
      final home = tester.state(find.byType(HomePage));
      final hero = find.byKey(const Key('homeScenicHeader'));
      final icon = find.byKey(const Key('homePersonalizeAction'));
      final initial = tester.getRect(icon);
      expect(initial.width, greaterThanOrEqualTo(48));
      expect(initial.height, greaterThanOrEqualTo(48));
      final scroll = tester.state<ScrollableState>(
        find.descendant(
          of: find.byKey(const Key('homeScroll')),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        ),
      );
      scroll.position.jumpTo(20);
      await tester.pump();
      expect(tester.getRect(icon).top, closeTo(initial.top - 20, .01));
      final savedOffset = scroll.position.pixels;
      final originalHero = tester.getSize(hero);
      for (final apply in [false, true]) {
        await tester.tap(icon);
        await pumpHomeTransitions(tester);
        expect(find.byType(HomePersonalizationPage), findsOneWidget);
        await tester.tap(find.byKey(const Key('chooseSeason-winter')));
        await pumpHomeTransitions(tester);
        await tester.tap(
          find.byKey(
            Key(apply ? 'applyHomeSeason' : 'homePersonalizationBack'),
          ),
        );
        await pumpHomeTransitions(tester);
        expect(router.state.uri.path, AppRoutes.home);
        expect(tester.state(find.byType(HomePage)), same(home));
        expect(scroll.position.pixels, closeTo(savedOffset, .01));
        expect(tester.getSize(hero), originalHero);
        expect(
          tester
              .widget<SeasonalHomeHeader>(find.byType(SeasonalHomeHeader))
              .artwork,
          'assets/images/seasons/${apply ? 'winter' : 'summer'}.jpg',
        );
        expect(plan.calls, 1);
        expect(repo.summaryCalls, 1);
        expect(repo.statsCalls, 1);
      }
      await tester.dragFrom(tester.getCenter(hero), const Offset(-150, 0));
      await pumpHomeTransitions(tester);
      expect(
        tester
            .widget<SeasonalHomeHeader>(find.byType(SeasonalHomeHeader))
            .artwork,
        'assets/images/seasons/winter.jpg',
      );
      await _tap(tester, 'homeQuick-speaking');
      router.pop();
      await pumpHomeTransitions(tester);
      expect(repo.summaryCalls, 2);
      expect(repo.statsCalls, 2);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'all Home seasons preserve backend values and have no image load errors',
    (tester) async {
      final plan = AdaptiveFakeRepository();
      final boundary = GlobalKey();
      await _pump(
        tester,
        adaptive: plan,
        boundary: boundary,
        locale: const Locale('vi'),
      );
      final cubit = tester
          .element(find.byType(HomePage))
          .read<HomeSeasonCubit>();
      final rect = tester.getRect(find.byKey(const Key('homeHeroSurface')));
      for (final season in HomeSeason.values) {
        await tester.runAsync(() async {
          await cubit.apply(season);
        });
        await pumpHomeTransitions(tester);
        expect(tester.getRect(find.byKey(const Key('homeHeroSurface'))), rect);
        _expectFloatingPlan(tester);
        final art = tester.widget<Image>(
          find.byKey(ValueKey('assets/images/seasons/${season.name}.jpg')),
        );
        expect(art.excludeFromSemantics, isTrue);
        expect(art.image, isA<ResizeImage>());
        expect(find.text('5 / 20 phút'), findsOneWidget);
        expect(
          tester
              .widget<LinearProgressIndicator>(
                find.byKey(const Key('homePlanProgress')),
              )
              .value,
          closeTo(.2778, .0001),
        );
        await _capture(tester, boundary, 'season-${season.name}-home');
        expect(tester.takeException(), isNull);
      }
      expect(plan.calls, 1);
    },
  );
  for (final (width, scale, locale, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.6, 'vi', false),
    (720.0, 1.6, 'en', true),
  ]) {
    testWidgets('Home first load keeps real card frames $width/$scale/$locale', (
      tester,
    ) async {
      final stats = Completer<Result<VocabularyStats>>();
      final summary = Completer<Result<VocabularySummary>>();
      final plan = Completer<Result<TodayPlan>>();
      final repo = _Repository()
        ..pendingStats = stats
        ..pendingSummary = summary;
      final adaptive = AdaptiveFakeRepository()..onLoad = () => plan.future;
      final boundary = GlobalKey();
      await _pump(
        tester,
        repo: repo,
        adaptive: adaptive,
        settle: false,
        size: Size(width, 844),
        scale: scale,
        locale: Locale(locale),
        dark: dark,
        boundary: boundary,
      );
      final hero = find.byKey(const Key('homeHeroSurface'));
      final card = find.byKey(const Key('homeContinueCard'));
      final initialHero = tester.getSize(hero);
      final initialScene = tester.getRect(
        find.byKey(const Key('homeScenicHeader')),
      );
      _expectFloatingPlan(tester);
      final initialCard = tester.getSize(card);
      expect(find.byKey(const Key('homePlanProgressLoading')), findsOneWidget);
      final progressSize = tester.getSize(
        find.byKey(const Key('homePlanProgressLoading')),
      );
      expect(find.byKey(const Key('homePlanProgress')), findsNothing);
      expect(find.byKey(const Key('homeMasteryProgress')), findsNothing);
      expect(
        tester.getSize(find.byKey(const Key('homeMasteryLoading'))).height,
        8,
      );
      expect(_homeMetrics(), findsNWidgets(3));
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('homePlanAction')))
            .onPressed,
        isNull,
      );
      await _capture(tester, boundary, 'stable-$width-$scale-$locale-loading');
      final metricsSize = tester.getSize(
        find.byKey(const Key('homeJourneyMetrics')),
      );
      stats.complete(Result.success(repo.stats));
      summary.complete(Result.success(repo.summary));
      plan.complete(adaptive.result);
      await pumpHomeTransitions(tester);
      expect(find.byKey(const Key('homePlanDate')), findsNothing);
      expect(tester.getSize(hero).width, initialHero.width);
      expect(tester.getSize(card).width, initialCard.width);
      expect(tester.getSize(card).height, closeTo(initialCard.height, 1));
      // A status headline may wrap differently; the summary remains card-sized.
      expect(
        tester.getSize(hero).height,
        closeTo(initialHero.height, 30 * scale),
      );
      expect(find.byKey(const Key('homePlanProgressLoading')), findsNothing);
      _expectFloatingPlan(tester);
      expect(
        tester.getRect(find.byKey(const Key('homeScenicHeader'))),
        initialScene,
      );
      expect(
        tester.getSize(find.byKey(const Key('homePlanProgress'))).height,
        progressSize.height,
      );
      expect(find.byKey(const Key('homeMasteryLoading')), findsNothing);
      expect(find.byKey(const Key('homeMasteryProgress')), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('homeJourneyMetrics'))).width,
        metricsSize.width,
      );
      expect(
        tester.getSize(find.byKey(const Key('homeJourneyMetrics'))).height,
        closeTo(metricsSize.height, 1),
      );
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('homePlanAction')))
            .onPressed,
        isNotNull,
      );
      expect(adaptive.calls, 1);
      expect(repo.statsCalls, 1);
      expect(repo.summaryCalls, 1);
      await _capture(tester, boundary, 'stable-$width-$scale-$locale-ready');
      await tester.ensureVisible(_homeMetrics().last);
      await pumpHomeTransitions(tester);
      await _capture(tester, boundary, 'stable-$width-$scale-$locale-journey');
      expect(tester.takeException(), isNull);
    });
  }
  for (final language in ['en', 'vi']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'Journey balances metrics inside one surface at $language/$scale',
        (tester) async {
          final boundary = GlobalKey();
          await _pump(
            tester,
            locale: Locale(language),
            size: Size(scale == 1 ? 390 : 320, 844),
            scale: scale,
            boundary: boundary,
          );
          final metrics = _homeMetrics();
          await tester.ensureVisible(metrics.last);
          await pumpHomeTransitions(tester);
          expect(metrics, findsNWidgets(3));
          final group = find.byKey(const Key('homeJourneyMetrics'));
          final surface = tester.widget<NexLingoCard>(group);
          expect(surface.borderRadius, BorderRadius.circular(AppRadius.xLarge));
          expect(surface.level, NexLingoCardLevel.standard);
          expect(
            surface.color,
            Theme.of(tester.element(group)).colorScheme.surface,
          );
          final accents =
              [
                    Icons.local_fire_department_outlined,
                    Icons.bolt_outlined,
                    Icons.school_outlined,
                  ]
                  .map(
                    (icon) => tester
                        .widget<Icon>(
                          find.descendant(
                            of: group,
                            matching: find.byIcon(icon),
                          ),
                        )
                        .color,
                  )
                  .toSet();
          expect(accents, hasLength(3));
          expect(accents, isNot(contains(null)));
          expect(
            find.descendant(of: group, matching: find.byType(NexLingoCard)),
            findsNothing,
          );
          final first = tester.getRect(metrics.first);
          final last = tester.getRect(metrics.last);
          expect(first.width, closeTo(last.width, .01));
          if (scale == 1) {
            expect(first.top, last.top);
            expect(first.height, last.height);
            expect(first.right, lessThan(last.left));
          } else {
            expect(first.left, last.left);
            expect(first.bottom, lessThan(last.top));
          }
          _expectStatsTextFits(tester);
          await _capture(tester, boundary, 'journey-$language-$scale');
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets(
    'compact Home header follows identity updates without fetching avatars',
    (tester) async {
      final cache = installNetworkImageCache();
      late SessionBloc session;
      await _pump(
        tester,
        onSession: (value) => session = value,
        user: const AuthenticatedUser(
          id: 'u',
          fullName: 'Mina',
          email: '',
          avatarUrl: 'https://images.example.test/avatar-v1.png',
        ),
      );
      expect(find.byType(AppAvatar), findsNothing);
      expect(find.text('Mina'), findsOneWidget);
      final name = tester.widget<Text>(find.byKey(const Key('homeUserName')));
      expect(name.maxLines, 1);
      expect(
        name.style?.fontSize,
        AppTheme.light().textTheme.titleSmall?.fontSize,
      );
      session.add(
        const SessionUserUpdated(
          AuthenticatedUser(
            id: 'u',
            fullName: 'Alex',
            email: '',
            avatarUrl: 'https://images.example.test/avatar-v2.png',
          ),
        ),
      );
      await pumpHomeTransitions(tester);
      expect(find.byType(AppAvatar), findsNothing);
      expect(find.text('Alex'), findsOneWidget);
      expect(cache.requests, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, height) in [
    (320.0, 568.0),
    (360.0, 780.0),
    (390.0, 844.0),
    (430.0, 932.0),
    (600.0, 960.0),
    (1024.0, 768.0),
  ]) {
    for (final scale in [1.0, 1.3, 1.6, 2.0]) {
      testWidgets(
        'daily-plan Home $width/$scale retains content and usable CTA',
        (tester) async {
          final boundary = GlobalKey();
          final repo = _Repository();
          final router = await _pump(
            tester,
            repo: repo,
            size: Size(width, height),
            scale: scale,
            boundary: boundary,
            reducedMotion: false,
            dark: width == 430,
          );
          expect(find.byType(NexLingoMascot), findsNothing);
          final home = tester.element(find.byType(HomePage));
          final title = tester.getRect(find.byKey(const Key('homeHeroTitle')));
          final action = tester.getRect(
            find.byKey(const Key('homePlanAction')),
          );
          expect(title.overlaps(action), isFalse);
          _expectReadableText(tester, find.byKey(const Key('homeHeroSurface')));
          if (width == 360 && scale == 1) {
            await _tap(tester, 'appShellNavItem-2');
            await _tap(tester, 'appShellNavItem-0');
            expect(tester.element(find.byType(HomePage)), same(home));
          }
          repo.stats = const VocabularyStats(totalXp: 771, currentStreak: 7);
          await tester
              .widget<RefreshIndicator>(find.byType(RefreshIndicator))
              .onRefresh();
          await pumpHomeTransitions(tester);
          expect(find.text('771\nVocabulary XP'), findsOneWidget);
          expect(tester.element(find.byType(HomePage)), same(home));
          await _capture(
            tester,
            boundary,
            'daily-plan-${width.toInt()}-$scale',
          );
          await tester.ensureVisible(find.byKey(const Key('homeHeroSurface')));
          await pumpHomeTransitions(tester);
          await _capture(
            tester,
            boundary,
            'daily-plan-${width.toInt()}-$scale-card',
          );
          await _tap(tester, 'homePlanAction');
          expect(find.text(AppRoutes.todayPlan), findsOneWidget);
          router.pop();
          await pumpHomeTransitions(tester);
          expect(tester.element(find.byType(HomePage)), same(home));
          expect(repo.reviews, isEmpty);
          expect(repo.games, isEmpty);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  setUpAll(() async {
    final configFile = File('.dart_tool/package_config.json');
    final config =
        jsonDecode(configFile.readAsStringSync()) as Map<String, dynamic>;
    final packages = (config['packages'] as List).cast<Map<String, dynamic>>();
    final fonts = flutterMaterialFontsUri(
      configFile.absolute.uri,
      packages.firstWhere((p) => p['name'] == 'flutter')['rootUri'] as String,
    );
    final roboto = FontLoader('Roboto');
    for (final name in [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]) {
      roboto.addFont(
        Future.value(
          ByteData.sublistView(
            File.fromUri(fonts.resolve(name)).readAsBytesSync(),
          ),
        ),
      );
    }
    await roboto.load();
    await (FontLoader('MaterialIcons')..addFont(
          Future.value(
            ByteData.sublistView(
              File.fromUri(
                fonts.resolve('MaterialIcons-Regular.otf'),
              ).readAsBytesSync(),
            ),
          ),
        ))
        .load();
  });

  testWidgets(
    'Home uses real identity and progress on an opaque white canvas',
    (tester) async {
      final repo = _Repository();
      await _pump(tester, repo: repo);
      expect(find.byKey(const Key('homeGreetingText')), findsOneWidget);
      expect(find.text('Mina Tran'), findsOneWidget);
      expect(find.byKey(const Key('homeProfileAction')), findsNothing);
      expect(find.byKey(const Key('homeUpgradeAction')), findsOneWidget);
      expect(find.text('770\nVocabulary XP'), findsOneWidget);
      expect(find.text('7\nDay streak'), findsOneWidget);
      expect(find.text('12 / 40 mastered'), findsOneWidget);
      expect(repo.statsCalls, 1);
      expect(repo.summaryCalls, 1);
      expect(repo.searches, isEmpty);
      expect(repo.games, isEmpty);
      final theme = Theme.of(tester.element(find.byType(HomePage)));
      expect(theme.scaffoldBackgroundColor, Colors.white);
      expect(find.byType(NexLingoMascot), findsNothing);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byKey(const Key('homeMasteryProgress')),
            )
            .value,
        12 / 40,
      );
      final hero = tester.widget<NexLingoCard>(
        find.byKey(const Key('homeHeroSurface')),
      );
      expect(hero.color, theme.colorScheme.surface);
      expect(
        find.byKey(const ValueKey('assets/images/seasons/summer.jpg')),
        findsOneWidget,
      );
      final foreground = tester
          .widget<Text>(find.byKey(const Key('homeHeroTitle')))
          .style!
          .color!;
      final luminances = [
        hero.color!.computeLuminance(),
        foreground.computeLuminance(),
      ]..sort();
      expect(
        (luminances.last + .05) / (luminances.first + .05),
        greaterThanOrEqualTo(4.5),
        reason: 'Daily plan text retains AA contrast.',
      );
      expect(find.textContaining('Premium'), findsNothing);
      expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
      final notification = tester.widget<IconButton>(
        find.byKey(const Key('homeNotifications')),
      );
      expect(notification.onPressed, isNotNull);
      expect(notification.tooltip, 'Notifications');
      for (final (label, value) in [
        ('Day streak', '7'),
        ('Vocabulary XP', '770'),
        ('Words mastered', '12'),
      ]) {
        expect(
          find.descendant(
            of: find.byKey(ValueKey('homeMetric-$label')),
            matching: find.text('$value\n$label'),
          ),
          findsOneWidget,
        );
      }
    },
  );

  for (final count in [0, 1, 2, 3]) {
    testWidgets(
      'renders available XP/streak for data case $count without inventing mastery',
      (tester) async {
        final repo = _Repository()
          ..stats = VocabularyStats(
            totalXp: count >= 1 ? 0 : null,
            currentStreak: count >= 2 ? 3 : null,
          )
          ..summary = VocabularySummary(masteredCount: count >= 3 ? 1 : null);
        await _pump(tester, repo: repo);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('homeMetric-'),
          ),
          findsNWidgets(count),
        );
        expect(find.byKey(const Key('homeMasteryProgress')), findsNothing);
        expect(find.text('A2'), findsNothing);
        expect(find.textContaining('lesson'), findsNothing);
      },
    );
  }

  for (final value in [0, 7, 999999]) {
    testWidgets(
      'unified statistics preserve backend values and refresh $value',
      (tester) async {
        final repo = _Repository()
          ..stats = VocabularyStats(totalXp: value, currentStreak: value)
          ..summary = VocabularySummary(
            total: value + 10,
            masteredCount: value,
          );
        final plan = AdaptiveFakeRepository();
        final boundary = GlobalKey();
        await _pump(tester, repo: repo, adaptive: plan, boundary: boundary);
        final group = find.byKey(const Key('homeJourneyMetrics'));
        final initial = tester.getSize(group);
        final captions = <String>[];
        for (final metric in _homeMetrics().evaluate()) {
          final text = find.descendant(
            of: find.byWidget(metric.widget),
            matching: find.byType(Text),
          );
          captions.add(tester.widget<Text>(text).textSpan!.toPlainText());
        }
        final expected = value == 999999 ? '1M' : '$value';
        expect(captions, [
          '$expected\nDay streak',
          '$expected\nVocabulary XP',
          '$expected\nWords mastered',
        ]);
        expect(initial.height, lessThanOrEqualTo(140));
        expect(
          tester.getRect(group).width,
          tester.getRect(find.byKey(const Key('homeHeroSurface'))).width,
        );
        expect(repo.statsCalls, 1);
        expect(repo.summaryCalls, 1);
        expect(plan.calls, 1);
        await tester.ensureVisible(group);
        await pumpHomeTransitions(tester);
        await _capture(tester, boundary, 'refined-statistics-initial-$value');
        final pendingStats = Completer<Result<VocabularyStats>>();
        final pendingSummary = Completer<Result<VocabularySummary>>();
        repo.pendingStats = pendingStats;
        repo.pendingSummary = pendingSummary;
        final refresh = tester
            .widget<RefreshIndicator>(find.byType(RefreshIndicator))
            .onRefresh();
        await tester.pump();
        expect(tester.getSize(group), initial);
        for (final caption in captions) {
          expect(find.text(caption), findsOneWidget);
        }
        pendingStats.complete(
          const Result.success(VocabularyStats(totalXp: 25, currentStreak: 2)),
        );
        pendingSummary.complete(
          const Result.success(VocabularySummary(total: 40, masteredCount: 4)),
        );
        await refresh;
        await pumpHomeTransitions(tester);
        expect(find.text('25\nVocabulary XP'), findsOneWidget);
        expect(find.text('2\nDay streak'), findsOneWidget);
        expect(find.text('4\nWords mastered'), findsOneWidget);
        expect(tester.getSize(group), initial);
        expect(repo.statsCalls, 2);
        expect(repo.summaryCalls, 2);
        expect(plan.calls, 2);
        _expectStatsTextFits(tester);
        await tester.ensureVisible(group);
        await pumpHomeTransitions(tester);
        await _capture(tester, boundary, 'refined-statistics-$value');
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final (name, completed, empty) in [
    ('completed', true, false),
    ('empty', false, true),
  ]) {
    for (final (width, scale, language, dark) in [
      (390.0, 1.0, 'vi', false),
      (320.0, 2.0, 'vi', false),
      (430.0, 1.6, 'en', true),
    ]) {
      testWidgets('refined plan $name fits $width/$scale/$language', (
        tester,
      ) async {
        final plan = AdaptiveFakeRepository()
          ..result = Result.success(
            TodayPlan(
              date: DateTime(2026, 10, 13),
              timezone: 'Asia/Ho_Chi_Minh',
              isCompleted: completed,
              activities: empty ? [] : fixturePlan().activities,
              budgetMinutes: 20,
              completedMinutes: completed ? 20 : 0,
              progressPercent: completed ? 100 : 0,
            ),
          );
        final boundary = GlobalKey();
        final router = await _pump(
          tester,
          adaptive: plan,
          size: Size(width, 844),
          scale: scale,
          locale: Locale(language),
          dark: dark,
          realFont: true,
          boundary: boundary,
        );
        final surface = find.byKey(const Key('homeHeroSurface'));
        _expectFloatingPlan(tester);
        final card = tester.widget<NexLingoCard>(surface);
        expect(card.borderRadius, BorderRadius.circular(AppRadius.x2Large));
        expect(card.level, NexLingoCardLevel.interactive);
        expect(
          find.descendant(of: surface, matching: find.byType(Image)),
          findsNothing,
        );
        expect(
          find.descendant(of: surface, matching: find.byType(NexLingoCard)),
          findsNothing,
        );
        final l = AppLocalizations.of(tester.element(surface));
        expect(
          find.text(
            completed ? l.todayPlanCompletedBody : l.todayPlanEmptyBody,
          ),
          findsOneWidget,
        );
        _expectReadableText(tester, surface);
        final action = find.byKey(const Key('homePlanAction'));
        expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
        if (scale == 1) {
          expect(tester.getSize(surface).height, lessThanOrEqualTo(240));
        }
        await tester.ensureVisible(surface);
        await pumpHomeTransitions(tester);
        await _capture(
          tester,
          boundary,
          'refined-plan-$name-$width-$scale-$language',
        );
        await _tap(tester, 'homePlanAction');
        expect(router.state.uri.path, AppRoutes.todayPlan);
        expect(plan.calls, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('empty and inconsistent summary never create progress percent', (
    tester,
  ) async {
    for (final summary in [
      const VocabularySummary(total: 0, masteredCount: 0, dueTodayCount: 0),
      const VocabularySummary(total: 2, masteredCount: 3),
    ]) {
      await _pump(tester, repo: _Repository()..summary = summary);
      expect(find.byKey(const Key('homeMasteryProgress')), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('long names and compact returned numbers fit narrow Home', (
    tester,
  ) async {
    await _pump(
      tester,
      size: const Size(320, 568),
      scale: 1.6,
      user: const AuthenticatedUser(
        id: 'long-name',
        fullName: 'Alexanderthelongestname Nguyen Minh Anh',
        email: 'long@example.test',
      ),
      repo: _Repository()
        ..stats = const VocabularyStats(totalXp: 9999999, currentStreak: 1234),
    );
    await tester.ensureVisible(find.text('10M\nVocabulary XP'));
    await pumpHomeTransitions(tester);
    expect(find.text('10M\nVocabulary XP').hitTestable(), findsOneWidget);
    _expectStatsTextFits(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('header uses compact real name without avatar or email', (
    tester,
  ) async {
    for (final (name, email) in [
      ('Mina Tran', 'learner@example.test'),
      ('', 'learner@example.test'),
      ('', ''),
    ]) {
      await _pump(
        tester,
        user: AuthenticatedUser(id: 'u', fullName: name, email: email),
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('homeUserName'))).data,
        name.isEmpty ? 'NexLingo' : name,
      );
      if (email.isNotEmpty) expect(find.text(email), findsNothing);
      expect(find.byKey(const Key('homeGreetingText')), findsOneWidget);
      expect(find.byKey(const Key('homeAvatar')), findsNothing);
      expect(find.byKey(const Key('homeUpgradeAction')), findsOneWidget);
    }
  });

  testWidgets('loading is local and retains usable learning actions', (
    tester,
  ) async {
    final repo = _Repository()
      ..pendingStats = Completer()
      ..pendingSummary = Completer();
    final key = GlobalKey();
    await _pump(tester, repo: repo, settle: false, boundary: key);
    expect(find.bySemanticsLabel('Loading your progress...'), findsNWidgets(2));
    expect(
      find.bySemanticsLabel('Checking your review queue...'),
      findsNothing,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('homeContinueAction')))
          .onPressed,
      isNotNull,
    );
    await _capture(tester, key, 'loading');
    await tester.pumpWidget(const SizedBox());
    repo.pendingStats!.complete(Result.success(repo.stats));
    repo.pendingSummary!.complete(Result.success(repo.summary));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'partial failure keeps summary and scoped retry reads only stats',
    (tester) async {
      final repo = _Repository()..failStats = true;
      final key = GlobalKey();
      await _pump(tester, repo: repo, boundary: key);
      expect(find.text('12 / 40 mastered'), findsOneWidget);
      expect(find.byKey(const Key('homeQuick-speaking')), findsOneWidget);
      await _capture(tester, key, 'partial-error');
      repo.failStats = false;
      await _tap(tester, 'appNotificationActionButton');
      expect(find.text('770\nVocabulary XP'), findsOneWidget);
      expect(repo.statsCalls, 2);
      expect(repo.summaryCalls, 1);
    },
  );

  testWidgets(
    'summary error offers banner retry and usable dictionary recommendation',
    (tester) async {
      final repo = _Repository()..failSummary = true;
      await _pump(tester, repo: repo);
      expect(find.text('770\nVocabulary XP'), findsOneWidget);
      expect(find.byKey(const Key('homeMasteryProgress')), findsNothing);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      repo.failSummary = false;
      await _tap(tester, 'appNotificationActionButton');
      expect(repo.summaryCalls, 2);
      expect(repo.statsCalls, 1);
      await _tap(tester, 'homeRecommendationAction');
      expect(find.text(AppRoutes.vocabularyReview), findsOneWidget);
    },
  );

  for (final (key, path) in [
    ('homePlanAction', AppRoutes.todayPlan),
    ('homeQuick-pronunciation', AppRoutes.pronunciationList),
    ('homeQuick-speaking', AppRoutes.speaking),
    ('homeQuick-games', AppRoutes.vocabularyGames),
    ('homeUpgradeAction', AppRoutes.premium),
    ('appShellNavItem-3', AppRoutes.progress),
    ('appShellNavItem-1', AppRoutes.roadmap),
    ('homeContinueAction', AppRoutes.learning),
    ('homeRecommendationAction', AppRoutes.vocabularyReview),
  ]) {
    testWidgets('$key navigates to $path', (tester) async {
      await _pump(tester);
      await _tap(tester, key);
      expect(find.text(path), findsOneWidget);
    });
  }

  testWidgets(
    'no due data: plan still opens Today Plan and recommendation opens Dictionary',
    (tester) async {
      for (final due in <int?>[0, null]) {
        final repo = _Repository()
          ..summary = VocabularySummary(dueTodayCount: due);
        final router = await _pump(tester, repo: repo);
        await _tap(tester, 'homePlanAction');
        expect(router.state.uri.path, AppRoutes.todayPlan);
        router.go(AppRoutes.home);
        await pumpHomeTransitions(tester);
        await _tap(tester, 'homeRecommendationAction');
        expect(find.text(AppRoutes.vocabularyWords), findsOneWidget);
      }
    },
  );

  testWidgets('return refreshes server stats without any mutation', (
    tester,
  ) async {
    final repo = _Repository();
    final router = await _pump(tester, repo: repo);
    await _tap(tester, 'homeQuick-speaking');
    repo.stats = const VocabularyStats(totalXp: 800);
    router.go(AppRoutes.home);
    await pumpHomeTransitions(tester);
    expect(find.text('800\nVocabulary XP'), findsOneWidget);
    expect(repo.statsCalls, 2);
    expect(repo.games, isEmpty);
    expect(repo.reviews, isEmpty);
  });

  testWidgets('refresh retains current content and shares in-flight reads', (
    tester,
  ) async {
    final repo = _Repository();
    await _pump(tester, repo: repo);
    repo.pendingStats = Completer();
    repo.pendingSummary = Completer();
    final refresh = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    final first = refresh.onRefresh();
    final second = refresh.onRefresh();
    expect(repo.statsCalls, 2);
    expect(repo.summaryCalls, 2);
    await tester.pump();
    expect(find.text('770\nVocabulary XP'), findsOneWidget);
    expect(find.text('12 / 40 mastered'), findsOneWidget);
    expect(find.byKey(const Key('homeStatsLoading')), findsNothing);
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byKey(const Key('homeMasteryProgress')),
          )
          .value,
      12 / 40,
    );
    repo.pendingStats!.complete(Result.success(repo.stats));
    repo.pendingSummary!.complete(Result.success(repo.summary));
    await first;
    await second;
    await pumpHomeTransitions(tester);
  });

  testWidgets('retry and pull refresh share an in-flight stats read', (
    tester,
  ) async {
    final repo = _Repository()..failStats = true;
    await _pump(tester, repo: repo);
    repo.pendingStats = Completer();
    final retry = tester.widget<TextButton>(
      find.byKey(const Key('appNotificationActionButton')),
    );
    retry.onPressed!();
    retry.onPressed!();
    final refresh = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    final pending = refresh.onRefresh();
    expect(repo.statsCalls, 2);
    repo.pendingStats!.complete(Result.success(repo.stats));
    await pending;
    await pumpHomeTransitions(tester);
    expect(find.text('770\nVocabulary XP'), findsOneWidget);
  });

  testWidgets('resume reads only when Home is visible', (tester) async {
    final repo = _Repository();
    final router = await _pump(tester, repo: repo);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpHomeTransitions(tester);
    expect(repo.statsCalls, 2);
    await _tap(tester, 'homeQuick-speaking');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpHomeTransitions(tester);
    expect(repo.statsCalls, 2);
    router.go(AppRoutes.home);
    await pumpHomeTransitions(tester);
    expect(repo.statsCalls, 3);
  });

  testWidgets('account-keyed Home ignores previous account delayed stats', (
    tester,
  ) async {
    final oldStats = Completer<Result<VocabularyStats>>();
    final repo = _Repository()..pendingStats = oldStats;
    late SessionBloc session;
    await _pump(
      tester,
      repo: repo,
      settle: false,
      onSession: (value) => session = value,
    );
    final oldSeason = tester
        .element(find.byType(HomePage))
        .read<HomeSeasonCubit>();
    await tester.runAsync(() async {
      await oldSeason.load();
      await oldSeason.apply(HomeSeason.winter);
    });
    await pumpHomeTransitions(tester);
    const nextUser = AuthenticatedUser(
      id: 'u2',
      fullName: 'Next Learner',
      email: 'next@example.test',
    );
    final cache = SharedPreferencesAccountSetupCache(
      await SharedPreferences.getInstance(),
    );
    await _acknowledge(cache, nextUser);
    repo.pendingStats = null;
    repo.stats = const VocabularyStats(totalXp: 123);
    session.add(const SessionAuthenticatedDetected(nextUser));
    await pumpHomeTransitions(tester);
    final nextSeason = tester
        .element(find.byType(HomePage))
        .read<HomeSeasonCubit>();
    await tester.runAsync(nextSeason.load);
    expect(oldSeason.isClosed, isTrue);
    expect(nextSeason.state.season, HomeSeason.summer);
    expect(find.text('Next Learner'), findsOneWidget);
    expect(find.text('123\nVocabulary XP'), findsOneWidget);
    oldStats.complete(const Result.success(VocabularyStats(totalXp: 999)));
    await pumpHomeTransitions(tester);
    expect(find.text('999\nVocabulary XP'), findsNothing);
    expect(find.text('123\nVocabulary XP'), findsOneWidget);
  });

  testWidgets(
    'compact daily CTA and equal horizontal suggestions retain real actions',
    (tester) async {
      final boundary = GlobalKey();
      await _pump(
        tester,
        locale: const Locale('vi'),
        realFont: true,
        boundary: boundary,
      );
      await _capture(tester, boundary, 'home-plan-compact-vi');
      final hero = tester.getRect(find.byKey(const Key('homeHeroSurface')));
      final header = tester.getRect(find.byKey(const Key('homeHeader')));
      expect(hero.right, closeTo(header.right, .01));
      expect(hero.left, closeTo(header.left, .01));
      final cta = tester.getRect(find.byKey(const Key('homePlanAction')));
      final ring = tester.getRect(find.byKey(const Key('homePlanProgress')));
      final section = tester.getRect(
        find.byKey(const Key('homeContinueSection')),
      );
      expect(hero.height, lessThanOrEqualTo(280));
      final metrics = tester.getRect(
        find.byKey(const Key('homeJourneyMetrics')),
      );
      expect(metrics.top - hero.bottom, 16);
      expect(section.top - metrics.bottom, 20);
      expect(ring.left - hero.left, closeTo(16, .01));
      expect(cta.left - ring.right, closeTo(16, .01));
      expect(ring.center.dy, inInclusiveRange(cta.top, cta.bottom));
      expect(find.text('5 / 20 phút'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byKey(const Key('homePlanProgress')),
            )
            .value,
        closeTo(.2778, .0001),
      );
      expect(find.text('2/3'), findsNothing);
      expect(cta.width, lessThan(hero.width * .5));
      expect(hero.right - cta.right, closeTo(16, .01));
      final colors = Theme.of(
        tester.element(find.byType(HomePage)),
      ).colorScheme;
      final style = tester
          .widget<FilledButton>(find.byKey(const Key('homePlanAction')))
          .style!;
      expect(style.backgroundColor!.resolve({}), colors.primaryContainer);
      expect(style.foregroundColor!.resolve({}), colors.primary);
      final vocabularyStyle = tester
          .widget<FilledButton>(find.byKey(const Key('homeContinueAction')))
          .style!;
      expect(
        style.minimumSize!.resolve({}),
        vocabularyStyle.minimumSize!.resolve({}),
      );
      expect(style.padding!.resolve({}), vocabularyStyle.padding!.resolve({}));
      expect(
        find.descendant(
          of: find.byKey(const Key('homePlanAction')),
          matching: find.byIcon(Icons.arrow_forward_rounded),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('homePlanAction')),
          matching: find.text('Tiếp tục'),
        ),
        findsOneWidget,
      );
      expect(cta.height, greaterThanOrEqualTo(AppMetrics.touchTarget));
      Rect? previous;
      for (final key in _suggestionKeys) {
        final rect = tester.getRect(find.byKey(ValueKey(key)));
        expect(rect.width, greaterThanOrEqualTo(AppMetrics.touchTarget));
        if (previous != null) {
          expect(rect.top, previous.top);
          expect(rect.left, greaterThan(previous.right));
          expect(rect.size, previous.size);
        }
        previous = rect;
      }
      for (final key in _suggestionKeys) {
        await tester.ensureVisible(find.byKey(ValueKey(key)));
        await pumpHomeTransitions(tester);
        expect(find.byKey(ValueKey(key)).hitTestable(), findsOneWidget);
      }
      expect(find.byKey(const Key('homeSearchAction')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'full-bleed header starts behind status bar; controls respect safe area',
    (tester) async {
      const insets = FakeViewPadding(top: 44, bottom: 34);
      tester.view.padding = insets;
      tester.view.viewPadding = insets;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      final boundary = GlobalKey();
      await _pump(tester, boundary: boundary);
      expect(tester.getRect(find.byKey(const Key('homeScroll'))).top, 0);
      expect(
        tester.getRect(find.byKey(const Key('homeHeader'))).top,
        greaterThanOrEqualTo(44),
      );
      final scene = tester.getRect(find.byKey(const Key('homeScenicHeader')));
      expect(scene.topLeft, Offset.zero);
      expect(scene.width, 390);
      expect(
        tester.getRect(find.byKey(const Key('homeHeroSurface'))).top,
        lessThan(scene.bottom),
      );
      _expectFloatingPlan(tester);
      final notification = find.byKey(const Key('homeNotifications'));
      final bellStyle = IconButtonTheme.of(tester.element(notification)).style!;
      expect(bellStyle.backgroundColor!.resolve({}), AppColors.white);
      expect(bellStyle.foregroundColor!.resolve({}), AppColors.primaryDark);
      expect(bellStyle.shape!.resolve({}), isA<CircleBorder>());
      final bellSurface = tester.getRect(
        find
            .descendant(of: notification, matching: find.byType(Material))
            .first,
      );
      final proSurface = tester.getRect(
        find
            .descendant(
              of: find.byKey(const Key('homeUpgradeAction')),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(bellSurface.height, AppMetrics.homeCompactButtonHeight);
      expect(bellSurface.height, proSurface.height);
      expect(bellSurface.width, bellSurface.height);
      expect(bellSurface.center.dy, proSurface.center.dy);
      expect(notification.hitTestable(), findsOneWidget);
      expect(
        tester.getSize(notification).shortestSide,
        greaterThanOrEqualTo(44),
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, boundary, 'home-bell-compact');
    },
  );

  testWidgets('quick action semantics identify a named button', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await _pump(tester);
      await tester.ensureVisible(find.byKey(const Key('homeQuick-speaking')));
      await pumpHomeTransitions(tester);
      final data = tester
          .getSemantics(find.byKey(const Key('homeQuick-speaking')))
          .getSemanticsData();
      expect(data.label, contains('AI Speaking'));
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isFocused, isNot(ui.Tristate.none));
      expect(data.hasAction(ui.SemanticsAction.tap), isTrue);
      expect(data.hasAction(ui.SemanticsAction.focus), isTrue);
    } finally {
      semantics.dispose();
    }
  });

  for (final (top, side, dpr) in [
    (24.0, 0.0, 1.0),
    (44.0, 0.0, 2.0),
    (59.0, 18.0, 3.0),
  ]) {
    testWidgets('seasonal status region follows scroll and cutouts $top/$dpr', (
      tester,
    ) async {
      final insets = FakeViewPadding(
        top: top * dpr,
        left: side * dpr,
        right: side * dpr,
        bottom: 24 * dpr,
      );
      tester.view.padding = insets;
      tester.view.viewPadding = insets;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      final boundary = GlobalKey();
      final router = await _pump(
        tester,
        size: const Size(390, 650),
        dpr: dpr,
        dark: true,
        boundary: boundary,
        locale: const Locale('vi'),
      );
      final scene = find.byKey(const Key('homeScenicHeader'));
      final rect = tester.getRect(scene);
      expect(rect.topLeft, Offset.zero);
      expect(rect.width, 390);
      final identity = tester.getRect(find.byKey(const Key('homeHeader')));
      expect(identity.top, greaterThanOrEqualTo(top));
      expect(identity.left, greaterThanOrEqualTo(side));
      expect(identity.right, lessThanOrEqualTo(390 - side));
      _expectFloatingPlan(tester);
      final image = find.descendant(of: scene, matching: find.byType(Image));
      expect(tester.getRect(image), rect);
      expect(
        (tester.widget<Image>(image).image as ResizeImage).width,
        lessThanOrEqualTo(1536),
      );
      SystemUiOverlayStyle? statusStyle() => tester
          .binding
          .renderViews
          .first
          .debugLayer!
          .find<SystemUiOverlayStyle>(Offset(195 * dpr, top * dpr / 2));
      expect(statusStyle()?.statusBarColor, Colors.transparent);
      expect(statusStyle()?.statusBarIconBrightness, Brightness.dark);
      final nav = find.byType(AppBottomNavigationBar);
      final navRect = tester.getRect(nav);
      await _capture(tester, boundary, 'season-cutout-$top-$dpr');
      final scroll = tester.state<ScrollableState>(
        find.descendant(
          of: find.byKey(const Key('homeScroll')),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        ),
      );
      expect(scroll.position.maxScrollExtent, greaterThan(rect.height));
      scroll.position.jumpTo(rect.height + 1);
      await pumpHomeTransitions(tester);
      expect(tester.getRect(scene).bottom, lessThanOrEqualTo(0));
      expect(
        find.byKey(const Key('homePersonalizeAction')).hitTestable(),
        findsNothing,
      );
      expect(statusStyle()?.statusBarIconBrightness, Brightness.light);
      expect(tester.getRect(nav), navRect);
      scroll.position.jumpTo(0);
      await pumpHomeTransitions(tester);
      expect(statusStyle()?.statusBarIconBrightness, Brightness.dark);
      await tester.tap(find.byKey(const Key('homePersonalizeAction')));
      await pumpHomeTransitions(tester);
      expect(router.state.uri.path, AppRoutes.homePersonalization);
      expect(find.byType(HomePage), findsNothing);
      expect(statusStyle()?.systemNavigationBarColor, Colors.transparent);
      expect(statusStyle()?.statusBarIconBrightness, Brightness.light);
      await tester.tap(find.byKey(const Key('homePersonalizationBack')));
      await pumpHomeTransitions(tester);
      expect(router.state.uri.path, AppRoutes.home);
      expect(statusStyle()?.systemNavigationBarColor, Colors.transparent);
      expect(scroll.position.pixels, 0);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (width, height) in [
    (320.0, 568.0),
    (360.0, 780.0),
    (390.0, 844.0),
    (430.0, 932.0),
    (600.0, 960.0),
    (1024.0, 768.0),
  ]) {
    for (final scale in [1.0, 1.3, 1.6, 2.0]) {
      for (final language in ['en', 'vi']) {
        testWidgets(
          'rendered Home $width/$scale/$language scroll and text fit',
          (tester) async {
            final key = GlobalKey();
            await _pump(
              tester,
              size: Size(width, height),
              scale: scale,
              locale: Locale(language),
              boundary: key,
              dark: width == 430,
            );
            final suffix = '${width.toInt()}-$scale-$language';
            final viewport = tester.getRect(
              find.byKey(const Key('homeScroll')),
            );
            final header = tester.getRect(find.byKey(const Key('homeHeader')));
            final notification = tester.getRect(
              find.byKey(const Key('homeNotifications')),
            );
            expect(notification.right, lessThanOrEqualTo(header.right));
            expect(notification.size.shortestSide, greaterThanOrEqualTo(48));
            expect(viewport.top, 0);
            final scenery = tester.getRect(
              find.byKey(const Key('homeScenicHeader')),
            );
            expect(scenery.topLeft, Offset.zero);
            expect(scenery.width, width);
            expect(header.bottom, lessThan(scenery.bottom));
            final palette = tester.getRect(
              find.byKey(const Key('homePersonalizeAction')),
            );
            final navigation = find.byType(AppBottomNavigationBar);
            final navigationRect = tester.getRect(navigation);
            final upgrade = tester.getRect(
              find.byKey(const Key('homeUpgradeAction')),
            );
            expect(upgrade.right, lessThanOrEqualTo(notification.left));
            expect(upgrade.center.dy, closeTo(notification.center.dy, .01));
            final hero = tester.getRect(
              find.byKey(const Key('homeHeroSurface')),
            );
            _expectFloatingPlan(tester);
            final fade = tester.getRect(
              find.byKey(const Key('homeScenicTransition')),
            );
            final continuation = tester.getRect(
              find.byKey(const Key('homeContinueCard')),
            );
            final suggestions = tester.getRect(
              find.byKey(const Key('homeSuggestions')),
            );
            expect(continuation.top, greaterThan(hero.bottom));
            expect(suggestions.top, greaterThan(continuation.bottom));
            await _capture(tester, key, '$suffix-top');
            for (final action in [
              'homePlanAction',
              'homeContinueAction',
              ..._suggestionKeys,
              'homeUpgradeAction',
            ]) {
              final target = find.byKey(ValueKey(action));
              await tester.ensureVisible(target);
              await pumpHomeTransitions(tester);
              expect(
                target.hitTestable(),
                findsOneWidget,
                reason: '$suffix: $action reachable',
              );
              expect(
                tester.getSize(target).shortestSide,
                greaterThanOrEqualTo(48),
              );
            }
            for (final surface in [
              'homeHeroSurface',
              'homeContinueCard',
              ..._suggestionKeys,
            ]) {
              _expectReadableText(tester, find.byKey(ValueKey(surface)));
            }
            expect(_homeMetrics(), findsNWidgets(3));
            _expectStatsTextFits(tester);
            final scroll = tester.state<ScrollableState>(
              find.descendant(
                of: find.byKey(const Key('homeScroll')),
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is Scrollable && w.axisDirection == AxisDirection.down,
                ),
              ),
            );
            scroll.position.jumpTo(scroll.position.maxScrollExtent);
            await pumpHomeTransitions(tester);
            expect(scroll.position.extentAfter, lessThan(1));
            expect(
              tester.getRect(find.byKey(const Key('homeHeader'))),
              rectMoreOrLessEquals(
                header.shift(Offset(0, -scroll.position.pixels)),
                epsilon: .01,
              ),
            );
            expect(tester.getRect(navigation), navigationRect);
            expect(
              tester.getRect(find.byKey(const Key('homeHeroSurface'))),
              rectMoreOrLessEquals(
                hero.shift(Offset(0, -scroll.position.pixels)),
                epsilon: .01,
              ),
            );
            expect(
              tester.getRect(find.byKey(const Key('homeScenicTransition'))),
              rectMoreOrLessEquals(
                fade.shift(Offset(0, -scroll.position.pixels)),
                epsilon: .01,
              ),
            );
            expect(
              find.byKey(const Key('homeNotifications')).hitTestable(),
              findsNothing,
            );
            expect(
              find.byKey(const Key('homeUpgradeAction')).hitTestable(),
              findsNothing,
            );
            expect(
              tester.getRect(find.byKey(const Key('homePersonalizeAction'))),
              rectMoreOrLessEquals(
                palette.shift(Offset(0, -scroll.position.pixels)),
                epsilon: .01,
              ),
            );
            if (scroll.position.pixels >= scenery.height) {
              expect(
                find.byKey(const Key('homePersonalizeAction')).hitTestable(),
                findsNothing,
              );
            }
            expect(
              tester.getRect(find.byKey(const Key('homeScroll'))),
              viewport,
            );
            await _capture(tester, key, '$suffix-bottom');
            final lastMetricText = find
                .descendant(
                  of: _homeMetrics().last,
                  matching: find.byType(RichText),
                )
                .last;
            await tester.ensureVisible(lastMetricText);
            await pumpHomeTransitions(tester);
            expect(lastMetricText.hitTestable(), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('dark large-text Home remains usable', (tester) async {
    final key = GlobalKey();
    await _pump(tester, dark: true, scale: 1.6, boundary: key);
    await _capture(tester, key, 'dark-top');
    await tester.ensureVisible(
      find.byKey(const Key('homeRecommendationAction')),
    );
    await pumpHomeTransitions(tester);
    await _capture(tester, key, 'dark-recommendation');
    expect(tester.takeException(), isNull);
  });
}

const _suggestionKeys = [
  'homeRecommendationAction',
  'homeQuick-pronunciation',
  'homeQuick-speaking',
  'homeQuick-games',
];

void _expectFloatingPlan(WidgetTester tester) {
  final header = tester.getRect(find.byType(SeasonalHomeHeader));
  final scene = tester.getRect(find.byKey(const Key('homeScenicHeader')));
  final plan = tester.getRect(find.byKey(const Key('homeHeroSurface')));
  final palette = tester.getRect(
    find.byKey(const Key('homePersonalizeAction')),
  );
  final stats = tester.getRect(find.byKey(const Key('homeJourneyMetrics')));
  final transition = find.byKey(const Key('homeScenicTransition'));
  final fade = tester.getRect(transition);
  expect(scene.bottom - plan.top, inInclusiveRange(64, 96));
  expect(plan.top, closeTo(header.bottom, .01));
  expect(plan.top - palette.bottom, closeTo(12, .01));
  expect(plan.overlaps(palette), isFalse);
  expect(palette.size.shortestSide, greaterThanOrEqualTo(48));
  final ambient = tester
      .widget<SeasonalArtwork>(find.byType(SeasonalArtwork))
      .ambientRegion
      .shift(scene.topLeft);
  final identity = tester.getRect(find.byKey(const Key('homeHeader')));
  expect(ambient.top - identity.bottom, closeTo(8, .01));
  expect(palette.top - ambient.bottom, closeTo(8, .01));
  final cta = tester.getRect(find.byKey(const Key('homePlanAction')));
  expect(cta.left - plan.left, greaterThanOrEqualTo(16));
  expect(plan.right - cta.right, closeTo(16, .01));
  expect(stats.top - plan.bottom, closeTo(16, .01));
  expect(stats.left, closeTo(plan.left, .01));
  expect(stats.right, closeTo(plan.right, .01));
  expect(fade.bottom, closeTo(scene.bottom, .01));
  expect(fade.left, scene.left);
  expect(fade.right, scene.right);
  expect(fade.top, lessThan(plan.top));
  final gradient =
      (tester.widget<DecoratedBox>(transition).decoration as BoxDecoration)
              .gradient!
          as LinearGradient;
  expect(gradient.begin, Alignment.topCenter);
  expect(gradient.end, Alignment.bottomCenter);
  expect(gradient.colors.first.a, 0);
  expect(
    gradient.colors.last,
    Theme.of(tester.element(find.byType(HomePage))).scaffoldBackgroundColor,
  );
  for (var i = 1; i < gradient.colors.length; i++) {
    expect(gradient.colors[i].a, greaterThan(gradient.colors[i - 1].a));
  }
  expect(
    find.descendant(
      of: find.byKey(const Key('homeScroll')),
      matching: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    ),
    findsOneWidget,
  );
  expect(find.byType(BackdropFilter), findsNothing);
}

void _expectReadableText(WidgetTester tester, Finder surface) {
  for (final element
      in find
          .descendant(of: surface, matching: find.byType(RichText))
          .evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    expect(
      paragraph.didExceedMaxLines,
      isFalse,
      reason: '${paragraph.text.toPlainText()} must remain readable',
    );
    expect(
      paragraph.size.width,
      lessThanOrEqualTo(tester.getSize(surface).width),
    );
  }
}

Finder _homeMetrics() => find.byWidgetPredicate(
  (widget) =>
      widget.key is ValueKey<String> &&
      (widget.key! as ValueKey<String>).value.startsWith('homeMetric-'),
);

void _expectStatsTextFits(WidgetTester tester) {
  for (final metric in _homeMetrics().evaluate()) {
    for (final element
        in find
            .descendant(
              of: find.byWidget(metric.widget),
              matching: find.byType(RichText),
            )
            .evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      expect(
        paragraph.didExceedMaxLines,
        isFalse,
        reason:
            '${metric.widget.key}: ${paragraph.text.toPlainText()} must remain fully readable',
      );
      expect(
        paragraph.size.height,
        lessThanOrEqualTo(tester.getSize(find.byWidget(metric.widget)).height),
      );
    }
  }
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await pumpHomeTransitions(tester);
  await tester.tap(finder);
  await pumpHomeTransitions(tester);
}

Future<GoRouter> _pump(
  WidgetTester tester, {
  _Repository? repo,
  AdaptiveFakeRepository? adaptive,
  Size size = const Size(390, 844),
  double dpr = 1,
  double scale = 1,
  Locale locale = const Locale('en'),
  bool dark = false,
  bool settle = true,
  bool reducedMotion = true,
  bool realFont = false,
  GlobalKey? boundary,
  ValueChanged<SessionBloc>? onSession,
  AuthenticatedUser user = const AuthenticatedUser(
    id: 'u1',
    fullName: 'Mina Tran',
    email: 'mina@example.test',
  ),
}) async {
  await tester.pumpWidget(const SizedBox());
  tester.view.physicalSize = size * dpr;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final cache = SharedPreferencesAccountSetupCache(
    await SharedPreferences.getInstance(),
  );
  await _acknowledge(cache, user);
  final auth = FakeAuthenticationRepository();
  final session = SessionBloc(
    appPreferences: FakeAppPreferences(),
    restoreSession: RestoreSessionUseCase(auth),
    deleteAccount: DeleteAccountUseCase(auth),
    logout: LogoutUseCase(auth),
    accountSetupResolver: AccountSetupResolver(
      repository: FakeOnboardingRepository(),
      cache: cache,
    ),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  )..add(SessionAuthenticatedDetected(user));
  onSession?.call(session);
  addTearDown(session.close);
  final repository = repo ?? _Repository();
  if (getIt.isRegistered<VocabularyRepository>()) {
    await getIt.unregister<VocabularyRepository>();
  }
  getIt.registerSingleton<VocabularyRepository>(repository);
  addTearDown(() async {
    if (getIt.isRegistered<VocabularyRepository>()) {
      await getIt.unregister<VocabularyRepository>();
    }
  });
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    observers: [vocabularyRouteObserver],
    routes: [
      GoRoute(
        path: AppRoutes.homePersonalization,
        builder: (_, _) => const HomePersonalizationPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, state, shell) => AppShell(
          navigationShell: shell,
          showNavigation: AppRoutes.tabRootPaths.contains(
            shell.shellRouteContext.match.matches.last.matchedLocation,
          ),
          onBranchChanging: () async => null,
        ),
        branches: [
          for (final path in [
            AppRoutes.home,
            AppRoutes.roadmap,
            AppRoutes.practice,
            AppRoutes.progress,
            AppRoutes.profile,
          ])
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: path,
                  builder: (_, _) => path == AppRoutes.home
                      ? VocabularyEntry(
                          builder: (repo) => HomePage(repository: repo),
                        )
                      : Scaffold(body: Text(path)),
                ),
              ],
            ),
        ],
      ),
      for (final path in {
        AppRoutes.todayPlan,
        AppRoutes.learning,
        AppRoutes.vocabularyWords,
        AppRoutes.pronunciationList,
        AppRoutes.speaking,
        AppRoutes.vocabularyGames,
        AppRoutes.vocabularyReview,
        AppRoutes.vocabularyProgress,
        AppRoutes.vocabularyGameHistory,
        AppRoutes.premium,
      })
        GoRoute(
          path: path,
          builder: (_, _) => Scaffold(body: Text(path)),
        ),
    ],
  );
  addTearDown(router.dispose);
  var theme = dark ? AppTheme.dark() : AppTheme.light();
  if (realFont || const bool.fromEnvironment('HOME_CAPTURE')) {
    final texts = theme.textTheme.apply(fontFamily: 'Roboto');
    theme = theme.copyWith(
      textTheme: texts,
      primaryTextTheme: texts,
      navigationRailTheme: theme.navigationRailTheme.copyWith(
        selectedLabelTextStyle: theme.navigationRailTheme.selectedLabelTextStyle
            ?.copyWith(fontFamily: 'Roboto'),
        unselectedLabelTextStyle: theme
            .navigationRailTheme
            .unselectedLabelTextStyle
            ?.copyWith(fontFamily: 'Roboto'),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: theme.filledButtonTheme.style?.copyWith(
          textStyle: WidgetStatePropertyAll(texts.labelLarge),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: theme.textButtonTheme.style?.copyWith(
          textStyle: WidgetStatePropertyAll(texts.labelLarge),
        ),
      ),
    );
  }
  await tester.pumpWidget(
    BlocProvider<SessionBloc>.value(
      value: session,
      child: SeasonalHomeScope(
        child: AdaptiveLearningScope(
          repository: adaptive ?? AdaptiveFakeRepository(),
          child: RepaintBoundary(
            key: boundary,
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: router,
              theme: theme,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: reducedMotion,
                ),
                child: buildTestNotificationHost(context, child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) {
    await pumpHomeTransitions(tester);
    final seasons = tester
        .element(find.byType(HomePage))
        .read<HomeSeasonCubit>();
    await tester.runAsync(seasons.load);
    await pumpHomeTransitions(tester);
  } else {
    await tester.pump();
  }
  return router;
}

Future<void> _acknowledge(AccountSetupCache cache, AuthenticatedUser user) =>
    cache.write(
      AccountSetupCache.accountKeyFor(user)!,
      AccountSetupSnapshot(
        backendOnboardingCompleted: true,
        placementCompleted: true,
        goalCompleted: true,
        settingsCompleted: true,
        completionAcknowledged: true,
        cachedAt: DateTime.now().toUtc(),
      ),
    );

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (!const bool.fromEnvironment('HOME_CAPTURE')) return;
  // Asset decoding runs outside the fake clock; settling frames alone does not
  // guarantee that fallback/illustration pixels exist in a captured frame.
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump();
  await tester.runAsync(() async {
    final image =
        await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory(
      const String.fromEnvironment(
        'HOME_CAPTURE_DIR',
        defaultValue: 'artifacts/ui-review/home-ui-ux-2026-09-17/rendered',
      ),
    )..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}
