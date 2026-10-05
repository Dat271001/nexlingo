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
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/vocabulary_routes.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/mascot/src/mascot_controller.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';
import 'package:rive/rive.dart' as rive;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_network_image_cache.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../vocabulary/helpers/vocabulary_fakes.dart';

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
  testWidgets(
    'Home avatar uses shared cache and follows updated identity URL',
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
      final avatar = find.descendant(
        of: find.byKey(const Key('homeAvatar')),
        matching: find.byType(AppAvatar),
      );
      expect(
        tester.widget<AppAvatar>(avatar).url,
        'https://images.example.test/avatar-v1.png',
      );
      expect(find.text('M'), findsOneWidget);
      final size = tester.getSize(avatar);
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
      await tester.pumpAndSettle();
      expect(
        tester.widget<AppAvatar>(avatar).url,
        'https://images.example.test/avatar-v2.png',
      );
      expect(tester.getSize(avatar), size);
      expect(find.text('A'), findsOneWidget);
      expect(cache.requests, [
        'https://images.example.test/avatar-v1.png',
        'https://images.example.test/avatar-v2.png',
      ]);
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
    for (final scale in [1.0, 1.3, 1.6]) {
      testWidgets(
        'real Home Rive $width/$scale remains separate from text and CTA',
        (tester) async {
          final boundary = GlobalKey();
          final repo = _Repository();
          await _pump(
            tester,
            repo: repo,
            size: Size(width, height),
            scale: scale,
            boundary: boundary,
            settle: false,
            reducedMotion: false,
            dark: width == 430 && scale == 1.3,
          );
          for (
            var i = 0;
            i < 100 && find.byType(rive.RiveArtboardWidget).evaluate().isEmpty;
            i++
          ) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)),
            );
            await tester.pump();
          }
          expect(find.byType(rive.RiveArtboardWidget), findsOneWidget);
          final c =
              tester
                      .widget<rive.RiveArtboardWidget>(
                        find.byType(rive.RiveArtboardWidget),
                      )
                      .painter
                  as MascotController;
          for (var i = 0; i < 24; i++) {
            await tester.pump(const Duration(milliseconds: 16));
          }
          c.active = false;
          await tester.pump();
          final art = tester.getRect(find.byKey(const Key('homeHeroArt')));
          for (final key in [
            'homeHeroTitle',
            'homeHeroSubtitle',
            'homeContinueAction',
          ]) {
            expect(
              art.overlaps(tester.getRect(find.byKey(ValueKey(key)))),
              isFalse,
              reason:
                  '$key overlaps mascot: $art / ${tester.getRect(find.byKey(ValueKey(key)))}',
            );
          }
          expect(find.byType(NexLingoMascot), findsOneWidget);
          expect(tester.takeException(), isNull);
          await _capture(tester, boundary, 'rive-${width.toInt()}-$scale');
          if (width == 360 && scale == 1) {
            await tester.tap(find.byKey(const Key('appShellNavItem-2')));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 180));
            expect(c.active, isFalse);
            await tester.tap(find.byKey(const Key('appShellNavItem-0')));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 180));
            expect(
              tester
                  .widget<rive.RiveArtboardWidget>(
                    find.byType(rive.RiveArtboardWidget),
                  )
                  .painter,
              same(c),
            );
            expect(find.byType(rive.RiveArtboardWidget), findsOneWidget);
          }
          // The shared instance survives unrelated statistics and Home rebuilds.
          repo.stats = const VocabularyStats(totalXp: 771, currentStreak: 7);
          await tester
              .widget<RefreshIndicator>(find.byType(RefreshIndicator))
              .onRefresh();
          await tester.pump();
          expect(
            tester
                .widget<rive.RiveArtboardWidget>(
                  find.byType(rive.RiveArtboardWidget),
                )
                .painter,
            same(c),
          );
          c.active = false;
          await tester.ensureVisible(
            find.byKey(const Key('homeContinueAction')),
          );
          await tester.tap(find.byKey(const Key('homeContinueAction')));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text(AppRoutes.vocabularyReview), findsOneWidget);
          expect(c.active, isFalse);
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }
  setUpAll(() async {
    if (!const bool.fromEnvironment('HOME_CAPTURE')) return;
    final config =
        jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
            as Map<String, dynamic>;
    final packages = (config['packages'] as List).cast<Map<String, dynamic>>();
    final root = Uri.parse(
      packages.firstWhere((p) => p['name'] == 'flutter')['rootUri'] as String,
    );
    final fonts = root
        .replace(path: '${root.path}/')
        .resolve('../../bin/cache/artifacts/material_fonts/');
    final roboto = FontLoader('Roboto');
    for (final name in [
      'roboto-regular.ttf',
      'roboto-medium.ttf',
      'roboto-bold.ttf',
    ]) {
      roboto.addFont(
        File.fromUri(
          fonts.resolve(name),
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await roboto.load();
    await (FontLoader('MaterialIcons')..addFont(
          File.fromUri(
            fonts.resolve('materialicons-regular.otf'),
          ).readAsBytes().then(ByteData.sublistView),
        ))
        .load();
  });

  testWidgets(
    'Home uses real identity and progress on an opaque white canvas',
    (tester) async {
      final repo = _Repository();
      await _pump(tester, repo: repo);
      expect(find.text('NexLingo'), findsOneWidget);
      expect(find.byKey(const Key('homeGreetingText')), findsOneWidget);
      expect(find.text('Mina Tran'), findsOneWidget);
      expect(find.byKey(const Key('homeProfileAction')), findsNothing);
      expect(find.byKey(const Key('homeUpgradeAction')), findsOneWidget);
      expect(find.text('770'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(repo.statsCalls, 1);
      expect(repo.summaryCalls, 1);
      expect(repo.searches, isEmpty);
      expect(repo.games, isEmpty);
      final surface = tester.widget<ColoredBox>(
        find.byKey(const Key('homeBackgroundImage')),
      );
      expect(surface.color, Colors.white);
      expect(find.byKey(const Key('homeContentSheet')), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byKey(const Key('homeMasteryProgress')),
            )
            .value,
        12 / 40,
      );
      final character = tester.widget<NexLingoMascot>(
        find.byKey(const Key('homeHeroArt')),
      );
      expect(character.state, NexLingoMascotState.greeting);
      expect(find.byType(NexLingoMascot), findsOneWidget);
      expect(find.byKey(const Key('homeRecommendationArt')), findsOneWidget);
      final hero = tester.widget<Material>(
        find
            .descendant(
              of: find.byKey(const Key('homeHeroSurface')),
              matching: find.byType(Material),
            )
            .first,
      );
      final background = hero.color!;
      expect(background, Colors.white);
      expect(hero.elevation, 2);
      expect((hero.shape! as RoundedRectangleBorder).side.width, 1);
      final foreground = tester
          .widget<Text>(find.byKey(const Key('homeHeroSubtitle')))
          .style!
          .color!;
      for (final underlying in [Colors.black, Colors.white]) {
        final luminances = [
          Color.alphaBlend(background, underlying).computeLuminance(),
          foreground.computeLuminance(),
        ]..sort();
        expect(
          (luminances.last + .05) / (luminances.first + .05),
          greaterThanOrEqualTo(4.5),
          reason: 'Opaque hero text must retain AA contrast.',
        );
      }
      expect(find.textContaining('Premium'), findsNothing);
      expect(find.byType(Badge), findsNothing);
      final notification = tester.widget<IconButton>(
        find.byKey(const Key('homeNotificationsUnavailable')),
      );
      expect(notification.onPressed, isNull);
      expect(notification.tooltip, 'Notifications are not available yet');
      for (final (label, value) in [
        ('Day streak', '7'),
        ('XP', '770'),
        ('Mastered', '12'),
      ]) {
        expect(
          find.descendant(
            of: find.byKey(ValueKey('homeMetric-$label')),
            matching: find.text(value),
          ),
          findsOneWidget,
        );
      }
    },
  );

  for (final count in [0, 1, 2, 3]) {
    testWidgets(
      'renders exactly $count available stats without invented fields',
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
    await tester.ensureVisible(find.text('10M'));
    await tester.pumpAndSettle();
    expect(find.text('10M').hitTestable(), findsOneWidget);
    _expectStatsTextFits(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('header uses real name and avatar fallback, never email', (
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
      expect(find.byKey(const Key('homeAvatar')), findsOneWidget);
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
      findsOneWidget,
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
      expect(find.text('12'), findsOneWidget);
      expect(find.byKey(const Key('homeQuick-speaking')), findsOneWidget);
      await _capture(tester, key, 'partial-error');
      repo.failStats = false;
      await _tap(tester, 'homeRetry-stats');
      expect(find.text('770'), findsOneWidget);
      expect(repo.statsCalls, 2);
      expect(repo.summaryCalls, 1);
    },
  );

  testWidgets('summary error offers retry and stable Speaking recommendation', (
    tester,
  ) async {
    final repo = _Repository()..failSummary = true;
    await _pump(tester, repo: repo);
    expect(find.text('770'), findsOneWidget);
    expect(find.byKey(const Key('homeMasteryProgress')), findsNothing);
    await _tap(tester, 'homeRecommendationAction');
    expect(find.text(AppRoutes.speaking), findsOneWidget);
  });

  for (final (key, path) in [
    ('homeQuick-vocabulary', AppRoutes.vocabularyWords),
    ('homeQuick-pronunciation', AppRoutes.pronunciationList),
    ('homeQuick-speaking', AppRoutes.speaking),
    ('homeQuick-games', AppRoutes.vocabularyGames),
    ('homeUpgradeAction', AppRoutes.premium),
    ('appShellNavItem-3', AppRoutes.progress),
    ('appShellNavItem-1', AppRoutes.roadmap),
    ('homeContinueAction', AppRoutes.vocabularyReview),
    ('homeRecommendationAction', AppRoutes.vocabularyReview),
  ]) {
    testWidgets('$key navigates to $path', (tester) async {
      await _pump(tester);
      await _tap(tester, key);
      expect(find.text(path), findsOneWidget);
    });
  }

  testWidgets(
    'no due data: hero chooses Learning, recommendation chooses Speaking',
    (tester) async {
      for (final due in <int?>[0, null]) {
        final repo = _Repository()
          ..summary = VocabularySummary(dueTodayCount: due);
        final router = await _pump(tester, repo: repo);
        await _tap(tester, 'homeContinueAction');
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          AppRoutes.learning,
        );
        router.go(AppRoutes.home);
        await tester.pumpAndSettle();
        await _tap(tester, 'homeRecommendationAction');
        expect(find.text(AppRoutes.speaking), findsOneWidget);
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
    await tester.pumpAndSettle();
    expect(find.text('800'), findsOneWidget);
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
    expect(find.text('770'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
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
    await tester.pumpAndSettle();
  });

  testWidgets('retry and pull refresh share an in-flight stats read', (
    tester,
  ) async {
    final repo = _Repository()..failStats = true;
    await _pump(tester, repo: repo);
    repo.pendingStats = Completer();
    final retry = tester.widget<TextButton>(
      find.byKey(const Key('homeRetry-stats')),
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
    await tester.pumpAndSettle();
    expect(find.text('770'), findsOneWidget);
  });

  testWidgets('resume reads only when Home is visible', (tester) async {
    final repo = _Repository();
    final router = await _pump(tester, repo: repo);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(repo.statsCalls, 2);
    await _tap(tester, 'homeQuick-speaking');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(repo.statsCalls, 2);
    router.go(AppRoutes.home);
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('homeBrand')), findsOneWidget);
    expect(find.text('123'), findsOneWidget);
    oldStats.complete(const Result.success(VocabularyStats(totalXp: 999)));
    await tester.pumpAndSettle();
    expect(find.text('999'), findsNothing);
    expect(find.text('123'), findsOneWidget);
  });

  testWidgets('compact CTA trails and four shortcuts precede the lower sheet', (
    tester,
  ) async {
    await _pump(tester, locale: const Locale('vi'));
    final hero = tester.getRect(find.byKey(const Key('homeHeroSurface')));
    final header = tester.getRect(find.byKey(const Key('homeHeader')));
    expect(hero.right, closeTo(header.right, .01));
    expect(hero.left, greaterThan(header.left));
    expect(hero.width, lessThanOrEqualTo(AppMetrics.homeLearningCardMaxWidth));
    expect(
      hero.height,
      greaterThanOrEqualTo(
        hero.width / AppMetrics.homeLearningCardAspectRatio - .01,
      ),
    );
    expect(find.byKey(const Key('homeSearchAction')), findsNothing);
    final cta = tester.getRect(find.byKey(const Key('homeContinueAction')));
    expect(cta.width, lessThan(hero.width));
    expect(cta.center.dx, greaterThan(hero.center.dx));
    expect(cta.height, greaterThanOrEqualTo(AppMetrics.touchTarget));
    final theme = Theme.of(tester.element(find.byType(HomePage)));
    expect(
      tester
          .widget<Text>(find.byKey(const Key('homeHeroTitle')))
          .style!
          .fontSize,
      theme.textTheme.titleLarge!.fontSize,
    );
    final shortcuts = find.byKey(const Key('homeShortcutsSurface'));
    final surface = tester.widget<Material>(
      find.descendant(of: shortcuts, matching: find.byType(Material)).first,
    );
    expect(surface.color, theme.colorScheme.surface);
    expect(surface.elevation, 0);
    final notification = tester.widget<IconButton>(
      find.byKey(const Key('homeNotificationsUnavailable')),
    );
    expect(
      notification.style!.backgroundColor!.resolve({WidgetState.disabled})!.a,
      1,
    );
    expect(
      notification.style!.foregroundColor!.resolve({WidgetState.disabled}),
      theme.colorScheme.onSurface,
    );
    Rect? previous;
    for (final id in ['vocabulary', 'pronunciation', 'speaking', 'games']) {
      final item = find.byKey(ValueKey('homeQuick-$id'));
      expect(item, findsOneWidget);
      final rect = tester.getRect(item);
      expect(rect.width, greaterThanOrEqualTo(AppMetrics.touchTarget));
      if (previous != null) {
        expect(rect.top, previous.top);
        expect(rect.left, greaterThan(previous.right));
      }
      previous = rect;
      final circle = tester.widget<CircleAvatar>(
        find.descendant(of: item, matching: find.byType(CircleAvatar)),
      );
      expect(circle.backgroundColor, theme.colorScheme.primaryContainer);
      expect(circle.foregroundColor, theme.colorScheme.primary);
      expect(circle.backgroundColor!.a, 1);
      expect((circle.child! as Icon).size, AppMetrics.iconSmall);
    }
    final sheet = tester.getRect(find.byKey(const Key('homeContentSheet')));
    expect(sheet.top, greaterThan(tester.getRect(shortcuts).bottom));
    expect(
      sheet.top,
      greaterThanOrEqualTo(
        tester.getSize(find.byKey(const Key('homeScroll'))).height *
            AppMetrics.homeHeroViewportFraction,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('hero background reaches notch but header respects safe area', (
    tester,
  ) async {
    const insets = FakeViewPadding(top: 44, bottom: 34);
    tester.view.padding = insets;
    tester.view.viewPadding = insets;
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    await _pump(tester);
    expect(tester.getRect(find.byKey(const Key('homeBackgroundImage'))).top, 0);
    expect(
      tester.getRect(find.byKey(const Key('homeHeader'))).top,
      greaterThanOrEqualTo(44),
    );
    final notification = find.byKey(const Key('homeNotificationsUnavailable'));
    expect(notification.hitTestable(), findsOneWidget);
    expect(tester.getSize(notification).shortestSide, greaterThanOrEqualTo(44));
    expect(tester.takeException(), isNull);
  });

  testWidgets('quick action semantics identify a named button', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await _pump(tester);
      await tester.ensureVisible(find.byKey(const Key('homeQuick-speaking')));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byKey(const Key('homeQuick-speaking'))),
        matchesSemantics(
          label: 'Speaking',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
    } finally {
      semantics.dispose();
    }
  });

  for (final (width, height) in [
    (320.0, 568.0),
    (360.0, 780.0),
    (390.0, 844.0),
    (430.0, 932.0),
    (600.0, 960.0),
    (1024.0, 768.0),
  ]) {
    for (final scale in [1.0, 1.3, 1.6]) {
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
            );
            final suffix = '${width.toInt()}-$scale-$language';
            final header = tester.getRect(find.byKey(const Key('homeHeader')));
            final notification = tester.getRect(
              find.byKey(const Key('homeNotificationsUnavailable')),
            );
            expect(find.byKey(const Key('homeSearchAction')), findsNothing);
            expect(notification.right, lessThanOrEqualTo(header.right));
            expect(notification.size.shortestSide, greaterThanOrEqualTo(48));
            expect(
              header.top,
              greaterThanOrEqualTo(
                tester.getTopLeft(find.byKey(const Key('homeScroll'))).dy,
              ),
            );
            final sheet = tester.getRect(
              find.byKey(const Key('homeContentSheet')),
            );
            final background = tester.getRect(
              find.byKey(const Key('homeBackground')),
            );
            expect(
              background,
              tester.getRect(find.byKey(const Key('homeScroll'))),
            );
            expect(
              sheet.top,
              greaterThan(
                tester
                    .getRect(find.byKey(const Key('homeShortcutsSurface')))
                    .bottom,
              ),
            );
            final art = tester.getRect(find.byKey(const Key('homeHeroArt')));
            for (final copy in ['homeHeroTitle', 'homeHeroSubtitle']) {
              expect(
                art.overlaps(tester.getRect(find.byKey(ValueKey(copy)))),
                isFalse,
                reason: '$suffix: illustration must not cover $copy',
              );
            }
            expect(
              art.overlaps(
                tester.getRect(find.byKey(const Key('homeContinueAction'))),
              ),
              isFalse,
            );
            await _capture(tester, key, '$suffix-top');
            expect(
              tester
                  .getSize(find.byKey(const Key('homeUpgradeAction')))
                  .shortestSide,
              greaterThanOrEqualTo(48),
            );
            await tester.ensureVisible(
              find.byKey(const Key('homeContinueAction')),
            );
            await tester.pumpAndSettle();
            expect(
              find.byKey(const Key('homeContinueAction')).hitTestable(),
              findsOneWidget,
            );
            await _capture(tester, key, '$suffix-hero');
            final metrics = _homeMetrics();
            expect(metrics, findsNWidgets(3));
            _expectStatsTextFits(tester);
            for (var i = 0; i < 3; i++) {
              await tester.ensureVisible(metrics.at(i));
              await tester.pumpAndSettle();
              expect(metrics.at(i).hitTestable(), findsOneWidget);
              if (width == 320 || scale == 1.6) {
                final rect = tester.getRect(metrics.at(i));
                if (i > 0) {
                  final previous = tester.getRect(metrics.at(i - 1));
                  expect(rect.top, greaterThan(previous.bottom));
                  expect(rect.left, closeTo(previous.left, .01));
                  expect(rect.width, closeTo(previous.width, .01));
                }
              }
            }
            await _capture(tester, key, '$suffix-stats');
            await tester.ensureVisible(
              find.byKey(const Key('homeQuick-vocabulary')),
            );
            await tester.pumpAndSettle();
            await _capture(tester, key, '$suffix-actions');
            await tester.ensureVisible(
              find.byKey(const Key('homeRecommendationAction')),
            );
            await tester.pumpAndSettle();
            expect(
              find.byKey(const Key('homeRecommendationAction')).hitTestable(),
              findsOneWidget,
            );
            await _capture(tester, key, '$suffix-recommendation');
            final scroll = tester.state<ScrollableState>(
              find.descendant(
                of: find.byKey(const Key('homeScroll')),
                matching: find.byType(Scrollable),
              ),
            );
            scroll.position.jumpTo(scroll.position.maxScrollExtent);
            await tester.pumpAndSettle();
            expect(
              tester.getRect(find.byKey(const Key('homeHeader'))).top,
              lessThan(header.top),
            );
            expect(
              find
                  .byKey(const Key('homeNotificationsUnavailable'))
                  .hitTestable(),
              findsNothing,
            );
            expect(scroll.position.extentAfter, lessThan(1));
            expect(metrics.last.hitTestable(), findsOneWidget);
            expect(
              tester.getRect(find.byKey(const Key('homeBackground'))),
              background,
              reason: 'Only foreground content should move while scrolling.',
            );
            await _capture(tester, key, '$suffix-bottom');
            for (final module in [
              'vocabulary',
              'pronunciation',
              'speaking',
              'games',
            ]) {
              final paragraph = tester.renderObject<RenderParagraph>(
                find
                    .descendant(
                      of: find
                          .descendant(
                            of: find.byKey(ValueKey('homeQuick-$module')),
                            matching: find.byType(Text),
                          )
                          .first,
                      matching: find.byType(RichText),
                    )
                    .first,
              );
              expect(
                paragraph.getMinIntrinsicWidth(double.infinity),
                lessThanOrEqualTo(paragraph.size.width + .01),
                reason: '$suffix: feature titles must not break inside words',
              );
            }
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
    await tester.pumpAndSettle();
    await _capture(tester, key, 'dark-recommendation');
    expect(tester.takeException(), isNull);
  });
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
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<GoRouter> _pump(
  WidgetTester tester, {
  _Repository? repo,
  Size size = const Size(390, 844),
  double scale = 1,
  Locale locale = const Locale('en'),
  bool dark = false,
  bool settle = true,
  bool reducedMotion = true,
  GlobalKey? boundary,
  ValueChanged<SessionBloc>? onSession,
  AuthenticatedUser user = const AuthenticatedUser(
    id: 'u1',
    fullName: 'Mina Tran',
    email: 'mina@example.test',
  ),
}) async {
  await tester.pumpWidget(const SizedBox());
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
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
      StatefulShellRoute.indexedStack(
        builder: (_, state, shell) => AppShell(
          navigationShell: shell,
          showNavigation: AppRoutes.tabRootPaths.contains(state.topRoute?.path),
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
  if (const bool.fromEnvironment('HOME_CAPTURE')) {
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
            child: child!,
          ),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 50));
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
