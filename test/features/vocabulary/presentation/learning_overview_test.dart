import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/app/router/app_shell.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_home_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/mascot/src/mascot_controller.dart';
import 'package:rive/rive.dart' as rive;

import '../../../app/router/navigation_capture.dart';
import '../helpers/vocabulary_fakes.dart';

const _destinations = {
  'vocabBrowseWords': AppRoutes.vocabularyWords,
  'vocabReviewNow': AppRoutes.vocabularyReview,
  'learnGames': AppRoutes.vocabularyGames,
  'learnTopics': AppRoutes.vocabularyTopics,
  'learnFlashcards': AppRoutes.vocabularyFlashcards,
  'learnProgressSummary': AppRoutes.vocabularyProgress,
};

void main() {
  setUpAll(loadNavigationCaptureFonts);

  testWidgets(
    'all overview actions keep existing destinations and never write',
    (tester) async {
      final repo = _Repository();
      final router = await _pump(tester, repo);
      for (final entry in _destinations.entries) {
        await _reveal(tester, entry.key);
        await tester.tap(find.byKey(Key(entry.key)));
        await tester.pumpAndSettle();
        expect(find.text(entry.value), findsOneWidget);
        router.go(AppRoutes.learning);
        await tester.pumpAndSettle();
      }
      expect(repo.reviews, isEmpty);
      expect(repo.games, isEmpty);
      expect(repo.searches, isEmpty);
    },
  );

  testWidgets('summary uses overall mastery, never a daily word goal', (
    tester,
  ) async {
    final repo = _Repository();
    await _pump(tester, repo);
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byKey(const Key('learnProgressRing')),
          )
          .value,
      12 / 40,
    );
    expect(find.text('12/40'), findsOneWidget);
    expect(find.text('12 of 40 words mastered'), findsOneWidget);
    expect(find.text("Today's progress"), findsNothing);
    expect(repo.summaries, 1);
    expect(repo.searches, isEmpty);
    final mascot = tester.widget<NexLingoMascot>(
      find.byKey(const Key('learnMascot')),
    );
    expect(mascot.state, NexLingoMascotState.greeting);
    expect(mascot.size, lessThanOrEqualTo(88));
    expect(find.byType(rive.RiveArtboardWidget), findsNothing);
    expect(
      find.descendant(
        of: find.byType(NexLingoMascot),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
  });

  testWidgets('real Learn mascot survives refresh and pauses off route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final boundary = GlobalKey();
    final repo = _Repository();
    final router = await _pump(
      tester,
      repo,
      locale: const Locale('vi'),
      reducedMotion: false,
      settle: false,
      boundary: boundary,
    );
    // Wait for actual native readiness, not a fixed animation delay.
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
    final controller =
        tester
                .widget<rive.RiveArtboardWidget>(
                  find.byType(rive.RiveArtboardWidget),
                )
                .painter
            as MascotController;
    expect(controller.active, isTrue);
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    controller.active = false;
    await tester.pump();
    await captureNavigation(tester, boundary, 'compact-real-rive');
    repo.summary = const VocabularySummary(total: 40, masteredCount: 13);
    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pump();
    expect(
      tester
          .widget<rive.RiveArtboardWidget>(find.byType(rive.RiveArtboardWidget))
          .painter,
      same(controller),
    );
    router.go(AppRoutes.profile);
    await tester.pump();
    expect(controller.active, isFalse);
    router.go(AppRoutes.learning);
    await tester.pump();
    expect(
      tester
          .widget<rive.RiveArtboardWidget>(find.byType(rive.RiveArtboardWidget))
          .painter,
      same(controller),
    );
    expect(controller.active, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  for (final summary in [
    const VocabularySummary(),
    const VocabularySummary(total: 0, masteredCount: 0),
    const VocabularySummary(total: 4, masteredCount: 5),
    const VocabularySummary(total: 4, masteredCount: -1),
  ]) {
    testWidgets(
      'missing/invalid counters do not invent progress ${summary.masteredCount}/${summary.total}',
      (tester) async {
        await _pump(tester, _Repository()..summary = summary);
        expect(find.byKey(const Key('learnProgressRing')), findsNothing);
        expect(find.byKey(const Key('learnProgressCount')), findsNothing);
        await _reveal(tester, 'vocabBrowseWords');
        expect(
          find.byKey(const Key('vocabBrowseWords')).hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('zero due keeps browse route, not an invented review', (
    tester,
  ) async {
    await _pump(
      tester,
      _Repository()
        ..summary = const VocabularySummary(
          total: 20,
          masteredCount: 0,
          dueTodayCount: 0,
        ),
    );
    await _reveal(tester, 'vocabReviewNow');
    await tester.tap(find.byKey(const Key('vocabReviewNow')));
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.vocabularyWords), findsOneWidget);
  });

  testWidgets(
    'pending reads stay single flight and refresh failure retains summary',
    (tester) async {
      final repo = _Repository()..pending = Completer();
      await _pump(tester, repo, settle: false);
      await tester.pump();
      final refresh = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh;
      final first = refresh();
      final second = refresh();
      expect(repo.summaries, 1);
      await _reveal(tester, 'vocabBrowseWords', settle: false);
      expect(
        find.byKey(const Key('vocabBrowseWords')).hitTestable(),
        findsOneWidget,
      );
      repo.pending!.complete(Result.success(repo.summary));
      await Future.wait([first, second]);
      await tester.pumpAndSettle();
      repo.pending = null;
      repo.fail = true;
      await refresh();
      await tester.pumpAndSettle();
      await _reveal(tester, 'learnProgressSummary');
      expect(find.text('12/40'), findsOneWidget);
      await _reveal(tester, 'learnSummaryError');
      expect(find.byKey(const Key('learnSummaryError')), findsOneWidget);
      repo.fail = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(repo.summaries, 3);
      expect(find.byKey(const Key('learnSummaryError')), findsNothing);
      expect(repo.reviews, isEmpty);
    },
  );

  for (final (width, height, scale, dark) in [
    (390.0, 844.0, 1.0, false),
    (320.0, 568.0, 1.0, false),
    (320.0, 568.0, 1.6, false),
    (430.0, 932.0, 1.3, true),
    (1024.0, 768.0, 1.6, false),
  ]) {
    for (final language in ['en', 'vi']) {
      testWidgets('Learn layout $width/$scale/$language dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, height);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        final boundary = GlobalKey();
        await _pump(
          tester,
          _Repository(),
          locale: Locale(language),
          scale: scale,
          dark: dark,
          boundary: boundary,
        );
        final art = tester.getRect(find.byKey(const Key('learnMascot')));
        final header = tester.getRect(find.byKey(const Key('learnHeader')));
        expect(art.size.longestSide, lessThanOrEqualTo(88));
        expect(art.center.dy, closeTo(header.center.dy, .01));
        for (final key in ['learnTitle', 'learnSubtitle']) {
          final copy = tester.getRect(find.byKey(Key(key)));
          expect(art.overlaps(copy), isFalse);
          expect(copy.right, lessThan(art.left));
        }
        final title = tester.getRect(find.byKey(const Key('learnTitle')));
        final subtitle = tester.getRect(find.byKey(const Key('learnSubtitle')));
        final copyHeight = subtitle.bottom - title.top;
        expect(
          header.height,
          closeTo(copyHeight > art.height ? copyHeight : art.height, .01),
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('learnTitle')))
              .style!
              .fontSize,
          24,
        );
        final ring = tester.getRect(find.byKey(const Key('learnProgressRing')));
        final count = tester.getRect(
          find.byKey(const Key('learnProgressCount')),
        );
        final progressTitle = tester.getSize(
          find.text(
            language == 'vi' ? 'Tiến độ từ vựng' : 'Vocabulary progress',
          ),
        );
        expect(ring.size, const Size.square(64));
        expect(count.left, greaterThan(ring.right));
        final detailHeight = count.height + 8 + 6;
        expect(
          tester.getSize(find.byKey(const Key('learnProgressSummary'))).height,
          closeTo(
            32 +
                progressTitle.height +
                12 +
                (detailHeight > 64 ? detailHeight : 64),
            .01,
          ),
        );
        final suffix = '${width.toInt()}-$scale-$language';
        await captureNavigation(tester, boundary, '$suffix-top');
        for (final key in [
          'learnProgressSummary',
          'vocabBrowseWords',
          'vocabReviewNow',
          'learnGames',
          'learnTopics',
          'learnFlashcards',
        ]) {
          await _reveal(tester, key);
          final finder = find.byKey(Key(key));
          expect(finder.hitTestable(), findsOneWidget);
          final bounds = tester.getRect(finder);
          expect(bounds.left, greaterThanOrEqualTo(0));
          expect(bounds.right, lessThanOrEqualTo(width));
          expect(bounds.height, greaterThanOrEqualTo(48));
          for (final element
              in find
                  .descendant(of: finder, matching: find.byType(RichText))
                  .evaluate()) {
            expect(
              (element.renderObject! as RenderParagraph).didExceedMaxLines,
              isFalse,
            );
          }
          expect(tester.takeException(), isNull);
          if (['vocabBrowseWords', 'learnTopics'].contains(key)) {
            await captureNavigation(tester, boundary, '$suffix-$key');
          }
        }
        final topics = tester.getSize(find.byKey(const Key('learnTopics')));
        final flashcards = tester.getSize(
          find.byKey(const Key('learnFlashcards')),
        );
        expect(topics, flashcards);
        expect(find.byKey(const Key('learnHistory')), findsNothing);
        expect(find.byKey(const Key('learnProgressLink')), findsNothing);
        expect(find.text('Kiến thức hôm nay'), findsNothing);
        expect(find.text('What you learn today'), findsNothing);
      });
    }
  }
}

Future<void> _reveal(
  WidgetTester tester,
  String key, {
  bool settle = true,
}) async {
  final scroll = find.descendant(
    of: find.byKey(const PageStorageKey('learnOverview')),
    matching: find.byType(Scrollable),
  );
  final state = tester.state<ScrollableState>(scroll);
  state.position.jumpTo(0);
  await tester.pump();
  await tester.scrollUntilVisible(
    find.byKey(Key(key)),
    160,
    scrollable: scroll,
  );
  if (settle) await tester.pumpAndSettle();
}

Future<GoRouter> _pump(
  WidgetTester tester,
  _Repository repo, {
  Locale locale = const Locale('en'),
  double scale = 1,
  bool dark = false,
  bool settle = true,
  bool reducedMotion = true,
  GlobalKey? boundary,
}) async {
  final router = GoRouter(
    initialLocation: AppRoutes.learning,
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
            AppRoutes.learning,
            AppRoutes.practice,
            AppRoutes.progress,
            AppRoutes.profile,
          ])
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: path,
                  builder: (_, _) => path == AppRoutes.learning
                      ? VocabularyHomePage(repository: repo)
                      : Scaffold(body: Text(path)),
                ),
              ],
            ),
        ],
      ),
      for (final path in _destinations.values.toSet())
        GoRoute(
          path: path,
          builder: (_, _) => Scaffold(body: Text(path)),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => RepaintBoundary(
        key: boundary,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reducedMotion,
          ),
          child: child!,
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return router;
}

class _Repository extends VocabularyFakeRepository {
  VocabularySummary summary = const VocabularySummary(
    total: 40,
    masteredCount: 12,
    dueTodayCount: 5,
  );
  Completer<Result<VocabularySummary>>? pending;
  bool fail = false;
  @override
  Future<Result<VocabularySummary>> getSummary() async {
    summaries++;
    if (pending != null) return pending!.future;
    return fail
        ? const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'fixture',
            ),
          )
        : Result.success(summary);
  }
}
