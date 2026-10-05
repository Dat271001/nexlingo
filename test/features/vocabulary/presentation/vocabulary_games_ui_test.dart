import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/mini_game_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_progress_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/game_history_widgets.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_game_card.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../../app/router/navigation_capture.dart';
import '../helpers/vocabulary_fakes.dart';

final _history = [
  MiniGameHistoryItem(
    id: 1,
    gameType: MiniGameType.listenChoose,
    score: 85,
    xpEarned: 12,
    topicName: 'Everyday conversations / Giao tiếp hằng ngày',
    playedAt: DateTime(2026, 9, 30, 10, 25),
    durationSeconds: 45,
  ),
  const MiniGameHistoryItem(
    id: 2,
    gameType: MiniGameType.wordScramble,
    score: 0,
    xpEarned: 0,
    durationSeconds: 0,
  ),
  const MiniGameHistoryItem(id: 3),
];

void main() {
  setUpAll(loadNavigationCaptureFonts);

  testWidgets(
    'picker opens all four games with topic and history returns to caller',
    (tester) async {
      _size(tester, 390);
      final repo = _Repository()..items = [];
      final router = GoRouter(
        initialLocation: '/caller',
        routes: [
          GoRoute(
            path: '/caller',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    context.push('${AppRoutes.vocabularyGames}?topicId=7'),
                child: const Text('Open games'),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.vocabularyGames,
            builder: (_, state) => VocabularyGamesPage(
              topicId: int.tryParse(state.uri.queryParameters['topicId'] ?? ''),
            ),
          ),
          GoRoute(
            path: '${AppRoutes.vocabularyGames}/:type',
            builder: (_, state) => Scaffold(
              appBar: AppBar(),
              body: Text('game-${state.pathParameters['type']}'),
            ),
          ),
          GoRoute(
            path: AppRoutes.vocabularyGameHistory,
            redirect: (_, _) => AppRoutes.progressHistory,
          ),
          GoRoute(
            path: AppRoutes.progressHistory,
            builder: (_, _) => VocabularyGameHistoryPage(repository: repo),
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
      await tester.tap(find.text('Open games'));
      await tester.pumpAndSettle();
      final picker = tester.element(find.byType(VocabularyGamesPage));
      expect(find.byType(ListTile), findsNothing);
      expect(find.byTooltip('Game history'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Game history'), findsNothing);
      final historyAction = find.byKey(const Key('vocabGameHistoryAction'));
      expect(
        find.descendant(of: find.byType(AppBar), matching: historyAction),
        findsOneWidget,
      );
      expect(
        tester.getSize(historyAction).shortestSide,
        greaterThanOrEqualTo(48),
      );
      for (final type in MiniGameType.values) {
        final card = find.byKey(ValueKey('vocabGame-${type.name}'));
        await tester.ensureVisible(card);
        await tester.tap(card);
        await tester.pumpAndSettle();
        final gameContext = tester.element(
          find.text('game-${type.backendValue}'),
        );
        expect(
          GoRouterState.of(gameContext).uri.path,
          AppRoutes.vocabularyGame(type.backendValue),
        );
        expect(
          GoRouterState.of(gameContext).uri.queryParameters['topicId'],
          '7',
        );
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(tester.element(find.byType(VocabularyGamesPage)), same(picker));
      }
      await tester.tap(historyAction);
      await tester.pumpAndSettle();
      expect(find.byType(AppEmptyState), findsOneWidget);
      await tester.tap(find.byKey(const Key('gameHistoryPlay')));
      await tester.pumpAndSettle();
      expect(find.byType(VocabularyGamesPage), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(VocabularyGameHistoryPage), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(VocabularyGamesPage)), same(picker));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Open games'), findsOneWidget);
      expect(repo.games, isEmpty);
      expect(repo.reads, [0]);
    },
  );

  for (final reduced in [false, true]) {
    testWidgets('game card press feedback respects reduced motion $reduced', (
      tester,
    ) async {
      var taps = 0;
      await _pump(
        tester,
        Scaffold(
          body: VocabularyGameCard(
            type: MiniGameType.listenChoose,
            onTap: () => taps++,
          ),
        ),
        reduced: reduced,
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(VocabularyGameCard)),
      );
      await tester.pump(kPressTimeout);
      final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(scale.scale, reduced ? 1 : lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    });
  }

  testWidgets(
    'history loading, sanitized error, retry and real optional fields',
    (tester) async {
      _size(tester, 390);
      final pending = Completer<Result<VocabPage<MiniGameHistoryItem>>>();
      final repo = _Repository()..pending = pending;
      await _pump(tester, VocabularyGameHistoryPage(repository: repo));
      expect(find.byType(GameHistorySkeleton), findsOneWidget);
      expect(find.byType(NexLingoSkeleton), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(AppEmptyState), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
      repo.pending = null;
      pending.complete(const Result.failure(_failure));
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text(_failure.message), findsNothing);
      await tester.tap(find.byKey(const Key('gameHistoryRetry')));
      await tester.pumpAndSettle();
      expect(repo.reads, [0, 0]);
      expect(find.text('Score: 85'), findsOneWidget);
      expect(find.text('+12 XP'), findsOneWidget);
      expect(find.text('45 seconds'), findsOneWidget);
      final context = tester.element(find.byType(GameHistoryItemCard).first);
      final time = MaterialLocalizations.of(
        context,
      ).formatTimeOfDay(const TimeOfDay(hour: 10, minute: 25));
      expect(find.textContaining(time), findsOneWidget);
      expect(find.text('Score: 0'), findsOneWidget);
      expect(find.text('+0 XP'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('gameHistory-3')),
        200,
      );
      final missing = find.byKey(const ValueKey('gameHistory-3'));
      expect(
        find.descendant(of: missing, matching: find.text('Quick games')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: missing, matching: find.textContaining('Score')),
        findsNothing,
      );
      expect(
        find.descendant(of: missing, matching: find.byType(InkWell)),
        findsNothing,
      );
      expect(repo.games, isEmpty);
    },
  );

  testWidgets(
    'history paging retry keeps data and does not invent an all-time best',
    (tester) async {
      final repo = _Repository()
        ..items = [_history.first]
        ..totalPages = 2
        ..total = 57;
      await _pump(tester, VocabularyGameHistoryPage(repository: repo));
      expect(find.text('57'), findsOneWidget);
      expect(find.text('Recorded results'), findsOneWidget);
      repo.fail = true;
      await tester.tap(find.text('Load more'));
      await tester.pumpAndSettle();
      expect(repo.reads, [0, 1]);
      expect(find.text('Score: 85'), findsOneWidget);
      repo.fail = false;
      repo.items = [_history[1]];
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(repo.reads, [0, 1, 1]);
      expect(find.text('Score: 85'), findsOneWidget);
      expect(find.text('Score: 0'), findsOneWidget);
      expect(find.text('Load more'), findsNothing);
      expect(find.textContaining('%'), findsNothing);
      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      repo.pending = Completer();
      final refreshing = refresh.onRefresh();
      await tester.pump();
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(GameHistorySkeleton), findsNothing);
      expect(find.text('Score: 85'), findsOneWidget);
      repo.pending!.complete(const Result.failure(_failure));
      repo.pending = null;
      await refreshing;
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorState), findsNothing);
      expect(find.text('Score: 0'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(repo.reads, [0, 1, 1, 0, 0]);
    },
  );

  testWidgets('unknown total is labeled as loaded results', (tester) async {
    await _pump(
      tester,
      const Scaffold(body: GameHistorySummary(loadedCount: 1)),
    );
    expect(find.text('Results loaded'), findsOneWidget);
    expect(find.text('Recorded results'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  for (final (width, scale, language, dark) in [
    (320.0, 1.0, 'en', false),
    (320.0, 1.6, 'vi', false),
    (360.0, 1.0, 'vi', false),
    (390.0, 1.0, 'vi', false),
    (430.0, 1.6, 'en', false),
    (600.0, 1.0, 'vi', false),
    (390.0, 1.0, 'vi', true),
    (320.0, 1.6, 'en', true),
  ]) {
    final name = '$width-$scale-$language-${dark ? 'dark' : 'light'}';
    testWidgets('games and history render all states $name', (tester) async {
      _size(tester, width);
      for (final scene in ['picker', 'data', 'empty', 'error', 'loading']) {
        final repo = _Repository();
        if (scene == 'empty') repo.items = [];
        if (scene == 'error') repo.fail = true;
        if (scene == 'loading') repo.pending = Completer();
        final captureKey = GlobalKey();
        await _pump(
          tester,
          scene == 'picker'
              ? const VocabularyGamesPage()
              : VocabularyGameHistoryPage(repository: repo),
          scale: scale,
          locale: Locale(language),
          dark: dark,
          boundary: captureKey,
          withBack: true,
        );
        expect(tester.takeException(), isNull);
        final title = tester.widget<Text>(
          find
              .descendant(of: find.byType(AppBar), matching: find.byType(Text))
              .first,
        );
        expect(title.textScaler!.scale(20), 20 * scale);
        _expectTextFits(tester);
        await captureNavigation(tester, captureKey, 'games-$scene-$name');
        if (scene == 'picker') {
          for (final type in MiniGameType.values) {
            final card = find.byKey(ValueKey('vocabGame-${type.name}'));
            await tester.ensureVisible(card);
            await tester.pumpAndSettle();
            _expectTextFits(tester);
          }
        } else {
          await tester.drag(find.byType(ListView), const Offset(0, -600));
          await tester.pumpAndSettle();
          _expectTextFits(tester);
        }
        expect(tester.takeException(), isNull);
        repo.pending?.complete(
          const Result.success(
            VocabPage(items: [], page: 0, totalPages: 0, totalElements: 0),
          ),
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      }
    });
  }
}

void _expectTextFits(WidgetTester tester) {
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    expect(
      paragraph.didExceedMaxLines,
      isFalse,
      reason: paragraph.text.toPlainText(),
    );
    // Wrapped trailing spaces can extend selection boxes without painted text.
    for (final word in RegExp(
      r'\S+',
    ).allMatches(paragraph.text.toPlainText())) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      );
      for (final box in boxes) {
        expect(
          box.right,
          lessThanOrEqualTo(paragraph.size.width + 1),
          reason: paragraph.text.toPlainText(),
        );
      }
    }
  }
}

void _size(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double scale = 1,
  Locale locale = const Locale('en'),
  bool dark = false,
  bool reduced = true,
  bool withBack = false,
  GlobalKey? boundary,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => RepaintBoundary(
        key: boundary,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reduced,
          ),
          child: child!,
        ),
      ),
      home: withBack ? const Scaffold() : child,
      initialRoute: withBack ? '/screen' : '/',
      routes: {if (withBack) '/screen': (_) => child},
    ),
  );
  await tester.pumpAndSettle();
}

const _failure = AppFailure(
  code: AppErrorCode.networkUnavailable,
  message: 'private diagnostic must not be rendered',
);

class _Repository extends VocabularyFakeRepository {
  List<MiniGameHistoryItem> items = _history;
  int totalPages = 1;
  int total = 3;
  bool fail = false;
  final reads = <int>[];
  Completer<Result<VocabPage<MiniGameHistoryItem>>>? pending;

  @override
  Future<Result<VocabPage<MiniGameHistoryItem>>> getGameHistory({
    int page = 0,
    int size = 20,
  }) async {
    reads.add(page);
    return pending?.future ??
        (fail
            ? const Result.failure(_failure)
            : Result.success(
                VocabPage(
                  items: items,
                  page: page,
                  totalPages: totalPages,
                  totalElements: total,
                ),
              ));
  }
}
