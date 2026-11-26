import 'dart:async';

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
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_progress_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../../app/router/navigation_capture.dart';
import '../helpers/vocabulary_fakes.dart';

final _items = [
  VocabularyProgress(
    id: 1,
    vocabularyId: 11,
    word: 'Routine',
    status: VocabularyStatus.reviewing,
    nextReviewAt: DateTime(2026, 9, 24),
  ),
  const VocabularyProgress(
    id: 2,
    vocabularyId: 12,
    word: 'Commute',
    status: VocabularyStatus.learning,
  ),
  const VocabularyProgress(
    id: 3,
    vocabularyId: 13,
    word: 'Internationalization',
    status: VocabularyStatus.mastered,
  ),
  const VocabularyProgress(
    id: 4,
    vocabularyId: 14,
    word: 'A longer vocabulary expression',
    status: VocabularyStatus.unknown,
  ),
  const VocabularyProgress(
    id: 5,
    vocabularyId: 15,
    word: 'Sibling',
    status: VocabularyStatus.newWord,
  ),
];

void main() {
  setUpAll(loadNavigationCaptureFonts);

  testWidgets('proficient filter requests server data and retains due option', (
    tester,
  ) async {
    _size(tester, 320);
    final repo = _Repository();
    await _pump(tester, repo);
    final proficient = find.byKey(const Key('vocabProgressFilter-proficient'));
    await tester.ensureVisible(proficient);
    await tester.pumpAndSettle();
    await tester.tap(proficient);
    await tester.pumpAndSettle();
    expect(repo.queries.last, (0, VocabularyStatus.proficient, false));
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(repo.queries.last, (0, VocabularyStatus.proficient, true));
  });

  testWidgets(
    'progress chips scroll as one row with unchanged queries and Back',
    (tester) async {
      _size(tester, 320);
      final repo = _Repository();
      final router = await _pump(tester, repo);
      final page = tester.element(find.byType(VocabularyProgressPage));
      final all = find.byKey(const Key('vocabProgressFilter-all'));
      expect(find.text('Vocabulary progress'), findsOneWidget);
      expect(
        find.descendant(of: all, matching: find.text('All')),
        findsOneWidget,
      );
      expect(find.text('All statuses'), findsNothing);
      final first = tester.getRect(all);
      final next = tester.getRect(
        find.byKey(const Key('vocabProgressFilter-newWord')),
      );
      expect(next.left - first.right, 8);
      for (final element in find.byType(ChoiceChip).evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(rect.center.dy, first.center.dy);
        expect(rect.height, greaterThanOrEqualTo(48));
        expect(
          (element.widget as ChoiceChip).elevation ??
              ChipTheme.of(element).elevation,
          0,
        );
      }
      final filterScroll = tester.state<ScrollableState>(
        find.descendant(of: _filter, matching: find.byType(Scrollable)),
      );
      expect(filterScroll.position.maxScrollExtent, greaterThan(0));
      await tester.drag(_filter, const Offset(-1000, 0));
      await tester.pumpAndSettle();
      final mastered = find.byKey(const Key('vocabProgressFilter-mastered'));
      await tester.tap(mastered);
      await tester.pumpAndSettle();
      expect(repo.queries.last, (0, VocabularyStatus.mastered, false));
      final reads = repo.queries.length;
      await tester.tap(mastered);
      await tester.pumpAndSettle();
      expect(repo.queries.length, reads);
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      expect(repo.queries.last, (0, VocabularyStatus.mastered, true));
      final offset = filterScroll.position.pixels;
      await tester.tap(find.byKey(const Key('vocabProgress-1')));
      await tester.pumpAndSettle();
      expect(find.text('detail-11'), findsOneWidget);
      expect(router.canPop(), isTrue);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(VocabularyProgressPage)), same(page));
      expect(tester.widget<ChoiceChip>(mastered).selected, isTrue);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );
      expect(filterScroll.position.pixels, offset);
      expect(repo.queries.length, reads + 1);
      await tester.drag(_filter, const Offset(1000, 0));
      await tester.pumpAndSettle();
      await tester.tap(all);
      await tester.pumpAndSettle();
      expect(repo.queries.last, (0, null, true));
      expect(repo.reviews, isEmpty);
      expect(repo.games, isEmpty);
    },
  );

  testWidgets(
    'progress preserves loading retry empty refresh and paging states',
    (tester) async {
      final repo = _Repository()..pending = Completer();
      await _pump(tester, repo, settle: false);
      await tester.pump();
      expect(find.byType(NexLingoSkeleton), findsOneWidget);
      repo.pending!.complete(const Result.failure(_failure));
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);
      repo.pending = null;
      repo.items = [];
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(VocabularyProgressPage)),
      );
      expect(find.text(l.vocabEmptyProgress), findsOneWidget);
      repo.items = [_items.first];
      repo.totalPages = 2;
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      final card = find.byKey(const Key('vocabProgress-1'));
      expect(card, findsOneWidget);
      repo.fail = true;
      await tester.tap(find.text(l.vocabLoadMore));
      await tester.pumpAndSettle();
      expect(card, findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      repo.fail = false;
      repo.items = [_items[1]];
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(repo.queries.last.$1, 1);
      expect(card, findsOneWidget);
      expect(find.byKey(const Key('vocabProgress-2')), findsOneWidget);
      expect(repo.reviews, isEmpty);
      expect(repo.games, isEmpty);
    },
  );

  for (final (width, scale, dark) in [
    (320.0, 1.0, false),
    (320.0, 1.6, false),
    (360.0, 1.3, false),
    (390.0, 1.0, false),
    (430.0, 1.6, true),
    (1024.0, 1.6, false),
  ]) {
    for (final language in ['en', 'vi']) {
      testWidgets('progress render $width/$scale/$language dark=$dark', (
        tester,
      ) async {
        _size(tester, width);
        final boundary = GlobalKey();
        await _pump(
          tester,
          _Repository(),
          boundary: boundary,
          scale: scale,
          dark: dark,
          locale: Locale(language),
        );
        expect(find.byType(BackButton), findsOneWidget);
        final name = '${width.toInt()}-$scale-$language';
        await captureNavigation(tester, boundary, '$name-progress');
        for (final item in _items) {
          final card = find.byKey(Key('vocabProgress-${item.id}'));
          await tester.scrollUntilVisible(card, 160, scrollable: _list());
          await tester.pumpAndSettle();
          final bounds = tester.getRect(card);
          expect(bounds.left, greaterThanOrEqualTo(0));
          expect(bounds.right, lessThanOrEqualTo(width));
          expect(card.hitTestable(), findsOneWidget);
          final l = AppLocalizations.of(tester.element(card));
          expect(
            find.descendant(
              of: card,
              matching: find.text(
                vocabularyStatusLabel(tester.element(card), item.status),
              ),
            ),
            findsOneWidget,
          );
          final date = find.descendant(
            of: card,
            matching: find.textContaining(l.vocabNextReview),
          );
          expect(
            date,
            item.nextReviewAt == null ? findsNothing : findsOneWidget,
          );
          if (item.nextReviewAt case final nextReview?) {
            final formatted = MaterialLocalizations.of(
              tester.element(card),
            ).formatMediumDate(nextReview.toLocal());
            expect(
              find.descendant(
                of: card,
                matching: find.text('${l.vocabNextReview}: $formatted'),
              ),
              findsOneWidget,
            );
          }
          for (final element
              in find
                  .descendant(of: card, matching: find.byType(RichText))
                  .evaluate()) {
            final paragraph = element.renderObject! as RenderParagraph;
            expect(paragraph.didExceedMaxLines, isFalse);
            final rect = tester.getRect(find.byWidget(element.widget));
            expect(rect.left, greaterThanOrEqualTo(bounds.left - .01));
            expect(rect.right, lessThanOrEqualTo(bounds.right + .01));
            expect(rect.top, greaterThanOrEqualTo(bounds.top - .01));
            expect(rect.bottom, lessThanOrEqualTo(bounds.bottom + .01));
          }
          if (item.id == 3) {
            await captureNavigation(tester, boundary, '$name-progress-long');
          }
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}

final _filter = find.byKey(const PageStorageKey('vocabProgressFilter'));
Finder _list() => find
    .descendant(
      of: find.byKey(const PageStorageKey('vocabularyPagedList')),
      matching: find.byType(Scrollable),
    )
    .first;

void _size(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<GoRouter> _pump(
  WidgetTester tester,
  _Repository repo, {
  double scale = 1,
  bool dark = false,
  Locale locale = const Locale('en'),
  GlobalKey? boundary,
  bool settle = true,
}) async {
  final router = GoRouter(
    initialLocation: AppRoutes.vocabularyProgress,
    routes: [
      GoRoute(
        path: AppRoutes.learning,
        builder: (_, _) => const Scaffold(),
        routes: [
          GoRoute(
            path: 'vocabulary/progress',
            builder: (_, _) => VocabularyProgressPage(repository: repo),
          ),
        ],
      ),
      GoRoute(
        path: '${AppRoutes.vocabularyWords}/:id',
        builder: (_, state) => Scaffold(
          appBar: AppBar(),
          body: Text('detail-${state.pathParameters['id']}'),
        ),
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
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return router;
}

const _failure = AppFailure(
  code: AppErrorCode.networkUnavailable,
  message: 'fixture',
);

class _Repository extends VocabularyFakeRepository {
  List<VocabularyProgress> items = _items;
  final queries = <(int, VocabularyStatus?, bool)>[];
  Completer<Result<VocabPage<VocabularyProgress>>>? pending;
  bool fail = false;
  int totalPages = 1;
  @override
  Future<Result<VocabPage<VocabularyProgress>>> getProgress({
    int page = 0,
    int size = 20,
    VocabularyStatus? status,
    bool dueOnly = false,
  }) async {
    queries.add((page, status, dueOnly));
    return pending?.future ??
        (fail
            ? const Result.failure(_failure)
            : Result.success(
                VocabPage(
                  items: items,
                  page: page,
                  totalPages: totalPages,
                  totalElements: items.length,
                ),
              ));
  }
}
