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
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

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
    'progress overview uses four aligned API counters and one mastery ring',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pump(
        tester,
        _Repository()
          ..summary = const VocabularySummary(
            total: 6,
            newCount: 0,
            learningCount: 5,
            reviewingCount: 2,
            masteredCount: 1,
            dueTodayCount: 0,
          ),
        locale: const Locale('vi'),
      );
      expect(find.text('Tiến độ từ vựng'), findsOneWidget);
      final card = tester.getRect(
        find.byKey(const Key('learnProgressSummary')),
      );
      final divider = tester.getRect(
        find.byKey(const Key('learnStatusDivider')),
      );
      final counts = tester.getRect(find.byKey(const Key('learnStatusCounts')));
      expect(divider.left, closeTo(card.left, 2));
      expect(divider.right, closeTo(card.right, 2));
      expect(counts.top, closeTo(divider.bottom, 1));
      expect(counts.bottom, closeTo(card.bottom, 2));
      for (final (index, value) in [(0, '0'), (1, '5'), (2, '1'), (3, '0')]) {
        final counter = find.byKey(ValueKey('learnStatusCount-$index'));
        expect(tester.widget<Text>(counter).data, value);
        expect(
          tester.getRect(counter).bottom,
          closeTo(
            tester
                .getRect(find.byKey(const ValueKey('learnStatusCount-0')))
                .bottom,
            1,
          ),
        );
      }
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byKey(const Key('learnProgressRing')),
            )
            .value,
        1 / 6,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byKey(const Key('vocabPrimaryStudy')), findsNothing);
      final review = find.byKey(const Key('vocabReviewShape'));
      final size = tester.getSize(review);
      final path = tester.widget<ClipPath>(review).clipper!.getClip(size);
      expect(path.contains(Offset(size.width / 2, 2)), isFalse);
      expect(path.contains(Offset(size.width / 2, size.height / 2)), isTrue);
      expect(path.contains(Offset(2, size.height - 2)), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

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

  testWidgets(
    'large API counters fit the compact overview without truncation',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pump(
        tester,
        _Repository()
          ..summary = const VocabularySummary(
            total: 999999999,
            masteredCount: 123456789,
            newCount: 123456789,
            learningCount: 123456789,
            dueTodayCount: 123456789,
          ),
      );
      expect(find.text('123456789/999999999'), findsOneWidget);
      final summary = tester.getRect(
        find.byKey(const Key('learnProgressSummary')),
      );
      for (var i = 0; i < 4; i++) {
        final counter = find.byKey(ValueKey('learnStatusCount-$i'));
        expect(tester.widget<Text>(counter).data, '123456789');
        final fitted = find
            .ancestor(of: counter, matching: find.byType(FittedBox))
            .first;
        expect(tester.getRect(fitted).right, lessThanOrEqualTo(summary.right));
      }
      expect(tester.takeException(), isNull);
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
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == '12 of 40 words mastered',
      ),
      findsOneWidget,
    );
    expect(find.text("Today's progress"), findsNothing);
    expect(repo.summaries, 1);
    expect(repo.searches, isEmpty);
    expect(find.byKey(const Key('learnMascot')), findsNothing);
    expect(find.byKey(const Key('learnHeader')), findsNothing);
    expect(find.byType(AppBottomNavigationBar), findsNothing);
    final material = tester.widget<Material>(
      find.byKey(const Key('learnProgressSummary')),
    );
    expect(
      material.color,
      Theme.of(
        tester.element(find.byType(VocabularyHomePage)),
      ).scaffoldBackgroundColor,
    );
    expect(material.elevation, 0);
  });

  testWidgets(
    'overview refresh keeps the card without restoring introduction',
    (tester) async {
      final repo = _Repository();
      await _pump(tester, repo);
      repo.summary = const VocabularySummary(total: 40, masteredCount: 13);
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(find.text('13/40'), findsOneWidget);
      expect(find.byKey(const Key('learnHeader')), findsNothing);
      expect(find.byType(AppBottomNavigationBar), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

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
        expect(find.byKey(const Key('learnProgressBar')), findsNothing);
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

  testWidgets(
    'zero due has no learn-new button but review still opens the due queue',
    (tester) async {
      final boundary = GlobalKey();
      await _pump(
        tester,
        _Repository()
          ..summary = const VocabularySummary(
            total: 20,
            masteredCount: 0,
            dueTodayCount: 0,
          ),
        boundary: boundary,
      );
      expect(find.text('Learn new words'), findsNothing);
      expect(find.byKey(const Key('vocabPrimaryStudy')), findsNothing);
      expect(find.text('No words are due for review'), findsOneWidget);
      await captureNavigation(tester, boundary, 'overview-no-due');
      await _reveal(tester, 'vocabReviewNow');
      await tester.tap(find.byKey(const Key('vocabReviewNow')));
      await tester.pumpAndSettle();
      expect(find.text(AppRoutes.vocabularyReview), findsOneWidget);
    },
  );

  testWidgets(
    'pending reads stay single flight and refresh failure retains summary',
    (tester) async {
      final repo = _Repository()..pending = Completer();
      final boundary = GlobalKey();
      await _pump(tester, repo, settle: false, boundary: boundary);
      await tester.pump();
      expect(
        find.byKey(const Key('vocabularyOverviewSkeleton')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('learnProgressSummary')), findsNothing);
      await captureNavigation(tester, boundary, 'overview-cold-loading');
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
        expect(find.byKey(const Key('learnMascot')), findsNothing);
        expect(find.byKey(const Key('learnHeader')), findsNothing);
        expect(find.byType(AppBottomNavigationBar), findsNothing);
        final count = tester.getRect(
          find.byKey(const Key('learnProgressCount')),
        );
        expect(find.byKey(const Key('learnProgressRing')), findsOneWidget);
        final counts = tester.getRect(
          find.byKey(const Key('learnStatusCounts')),
        );
        final upperDivider = find.byKey(
          const Key('learnProgressVerticalDivider'),
        );
        if (upperDivider.evaluate().isNotEmpty) {
          final middleCell = scale * 14 <= 18 ? 2 : 1;
          expect(
            tester.getRect(upperDivider).center.dx,
            closeTo(
              tester
                  .getRect(find.byKey(Key('learnStatusCell-$middleCell')))
                  .left,
              1,
            ),
          );
          expect(
            tester
                .getSize(find.byKey(const Key('learnProgressRingFrame')))
                .width,
            lessThanOrEqualTo(124),
          );
        }
        for (var i = 0; i < 4; i++) {
          final label = find.byKey(Key('learnStatusLabel-$i'));
          expect(tester.widget<Text>(label).maxLines, 1);
          expect(
            tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
            isFalse,
          );
        }
        expect(find.byKey(const Key('vocabLearnNewWords')), findsNothing);
        final summary = tester.getRect(
          find.byKey(const Key('learnProgressSummary')),
        );
        expect(counts.top, greaterThan(count.bottom));
        expect(counts.bottom, lessThanOrEqualTo(summary.bottom));
        final suffix = '${width.toInt()}-$scale-$language';
        await captureNavigation(tester, boundary, '$suffix-top');
        final position = tester
            .state<ScrollableState>(
              find.descendant(
                of: find.byKey(const PageStorageKey('learnOverview')),
                matching: find.byType(Scrollable),
              ),
            )
            .position;
        final summaryBottom = summary.bottom + position.pixels;
        await _reveal(tester, 'vocabPrimaryStudy');
        final primaryAction = find.byKey(const Key('vocabPrimaryStudy'));
        expect(primaryAction.hitTestable(), findsOneWidget);
        final primary = tester.getRect(primaryAction);
        expect(primary.top + position.pixels, greaterThan(summaryBottom));
        // Measure while mounted: the lazy list can dispose earlier rows after
        // scrolling to Explore, especially on small screens with large text.
        final rowSizes = <String, Size>{};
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
          rowSizes[key] = bounds.size;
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
        final topics = rowSizes['learnTopics']!;
        final flashcards = rowSizes['learnFlashcards']!;
        expect(topics.width, flashcards.width);
        expect(topics.width, rowSizes['vocabBrowseWords']!.width);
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
                  builder: (context, _) => path == AppRoutes.learning
                      ? Scaffold(
                          appBar: nexLingoAppBar(
                            context,
                            title: Text(
                              AppLocalizations.of(context).vocabTitle,
                            ),
                            leading: BackButton(
                              onPressed: () => context.go(AppRoutes.practice),
                            ),
                          ),
                          body: VocabularyHomePage(repository: repo),
                        )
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
    newCount: 10,
    learningCount: 18,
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
