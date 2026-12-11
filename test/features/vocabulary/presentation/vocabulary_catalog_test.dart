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
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_list_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_network_image_cache.dart';
import '../helpers/vocabulary_fakes.dart';

const _words = [
  VocabularyWord(
    id: 1,
    word: 'Routine',
    ipaTranscription: '/ru:ti:n/',
    definitionVi: 'Thói quen hằng ngày, nề nếp sinh hoạt',
    cefrLevel: 'A1',
    audioUsUrl: 'https://example.test/routine.mp3',
    progress: VocabularyUserProgress(status: VocabularyStatus.reviewing),
  ),
  VocabularyWord(
    id: 2,
    word: 'Commute',
    ipaTranscription: '/kəˈmju:t/',
    definitionVi: 'Đi lại hằng ngày giữa nhà và nơi làm việc',
    cefrLevel: 'A2',
    audioUkUrl: 'https://example.test/commute.mp3',
    progress: VocabularyUserProgress(status: VocabularyStatus.learning),
  ),
  VocabularyWord(
    id: 3,
    word: 'Sibling',
    ipaTranscription: '/ˈsɪblɪŋ/',
    definitionVi: 'Anh chị em ruột',
    cefrLevel: 'A1',
    progress: VocabularyUserProgress(status: VocabularyStatus.learning),
  ),
];

void main() {
  setUpAll(loadNavigationCaptureFonts);

  testWidgets('word lookup uses the localized Dictionary title', (
    tester,
  ) async {
    await _pump(tester, _Repository(), locale: const Locale('vi'));
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Từ điển')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('vocabSearch')), findsOneWidget);
  });

  testWidgets('level chips scroll in one row and keep server query identity', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = _Repository()..words = _words;
    await _pump(tester, repo, topicId: 1);
    final all = find.byKey(const Key('vocabLevel-all'));
    final first = tester.getRect(all);
    final second = tester.getRect(find.byKey(const Key('vocabLevel-A1')));
    expect(second.left - first.right, 8);
    expect(tester.widget<ChoiceChip>(all).selected, isTrue);
    for (final chip in find.byType(ChoiceChip).evaluate()) {
      final bounds = tester.getRect(find.byWidget(chip.widget));
      expect(bounds.center.dy, first.center.dy);
      expect(bounds.height, greaterThanOrEqualTo(48));
      expect(
        (chip.widget as ChoiceChip).elevation ?? ChipTheme.of(chip).elevation,
        0,
      );
    }
    await tester.enterText(find.byKey(const Key('vocabSearch')), 'Routine');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await _filterVisible(tester, 'C2');
    await tester.tap(find.byKey(const Key('vocabLevel-C2')));
    await tester.pumpAndSettle();
    expect(repo.searches.last, (0, 'Routine', CefrLevel.c2, 1));
    final reads = repo.searches.length;
    await tester.tap(find.byKey(const Key('vocabLevel-C2')));
    await tester.pumpAndSettle();
    expect(repo.searches.length, reads);
    await _filterVisible(tester, 'all');
    await tester.tap(all);
    await tester.pumpAndSettle();
    expect(repo.searches.last, (0, 'Routine', null, 1));
    expect(repo.reviews, isEmpty);
    expect(repo.games, isEmpty);
  });

  testWidgets(
    'circular audio is independent from card navigation and can stop',
    (tester) async {
      final audio = VocabularyFakeAudio()..pending = Completer();
      final router = await _pump(
        tester,
        _Repository()..words = _words,
        audio: audio,
      );
      await tester.tap(find.byKey(const Key('vocabAudio-1')));
      await tester.pump();
      expect(audio.played, ['https://example.test/routine.mp3']);
      expect(find.byType(VocabularyListPage), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('vocabAudio-1')),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('vocabAudio-1')));
      await tester.pump();
      audio.pending!.complete(const Result.success(null));
      await tester.pumpAndSettle();
      expect(audio.stops, greaterThanOrEqualTo(2));
      expect(
        tester.getSize(find.byKey(const Key('vocabAudio-1'))),
        const Size.square(48),
      );
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('vocabAudio-3')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Routine'));
      await tester.pumpAndSettle();
      expect(find.text('word-detail'), findsOneWidget);
      expect(router.canPop(), isTrue);
    },
  );

  for (final status in [null, ...VocabularyStatus.values]) {
    testWidgets('status badge represents only returned status $status', (
      tester,
    ) async {
      await _pump(
        tester,
        _Repository()
          ..words = [
            VocabularyWord(
              id: 1,
              word: 'Routine',
              progress: status == null
                  ? null
                  : VocabularyUserProgress(status: status),
            ),
          ],
      );
      final badge = find.byKey(const Key('vocabStatus-1'));
      expect(badge, status == null ? findsNothing : findsOneWidget);
      if (status != null) {
        expect(
          find.text(vocabularyStatusLabel(tester.element(badge), status)),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'missing and failed media keep a placeholder and missing audio disabled',
    (tester) async {
      installNetworkImageCache();
      await _pump(
        tester,
        _Repository()
          ..words = const [
            VocabularyWord(id: 1, word: 'Missing'),
            VocabularyWord(
              id: 2,
              word: 'Failed',
              imageUrl: 'https://example.test/missing.png',
            ),
          ],
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.image_outlined), findsNWidgets(2));
      for (final id in [1, 2]) {
        expect(
          tester
              .widget<IconButton>(find.byKey(Key('vocabAudio-$id')))
              .onPressed,
          isNull,
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('catalog loading error retry and empty retain the filter', (
    tester,
  ) async {
    final repo = _Repository()..pending = Completer();
    await _pump(tester, repo, settle: false);
    await tester.pump();
    expect(find.byType(NexLingoSkeleton), findsOneWidget);
    expect(find.byKey(const Key('vocabLevelFilter')), findsOneWidget);
    repo.pending!.complete(
      const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'fixture'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    repo.pending = null;
    repo.words = [];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    final l = AppLocalizations.of(
      tester.element(find.byType(VocabularyListPage)),
    );
    expect(find.text(l.vocabEmptyWords), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(7));
  });

  for (final (width, height, scale, dark) in [
    (320.0, 700.0, 1.0, false),
    (320.0, 700.0, 1.6, false),
    (390.0, 844.0, 1.0, false),
    (430.0, 932.0, 1.3, true),
    (1024.0, 768.0, 1.6, false),
  ]) {
    for (final language in ['en', 'vi']) {
      testWidgets('catalog render $width/$scale/$language dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, height);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        final repo = _Repository()..words = _words;
        await _pump(
          tester,
          repo,
          boundary: boundary,
          locale: Locale(language),
          scale: scale,
          dark: dark,
        );
        final appBar = tester.widget<AppBar>(find.byType(AppBar));
        expect(appBar.centerTitle, isTrue);
        expect(
          tester.getCenter(find.byWidget(appBar.title!)).dx,
          closeTo(width / 2, .01),
        );
        final name = '${width.toInt()}-$scale-$language';
        await captureNavigation(tester, boundary, '$name-catalog');
        for (final id in [1, 2, 3]) {
          final card = find.byKey(Key('vocabWord-$id'));
          await tester.scrollUntilVisible(card, 160, scrollable: _list());
          await tester.pumpAndSettle();
          expect(card.hitTestable(), findsOneWidget);
          final bounds = tester.getRect(card);
          expect(bounds.left, greaterThanOrEqualTo(0));
          expect(bounds.right, lessThanOrEqualTo(width));
          for (final element
              in find
                  .descendant(of: card, matching: find.byType(RichText))
                  .evaluate()) {
            final paragraph = element.renderObject! as RenderParagraph;
            expect(paragraph.didExceedMaxLines, isFalse);
            final rect = tester.getRect(find.byWidget(element.widget));
            expect(rect.left, greaterThanOrEqualTo(bounds.left - .01));
            expect(rect.right, lessThanOrEqualTo(bounds.right + .01));
          }
          expect(
            tester.getSize(find.byKey(Key('vocabAudio-$id'))).shortestSide,
            greaterThanOrEqualTo(48),
          );
          expect(tester.takeException(), isNull);
        }
        await captureNavigation(tester, boundary, '$name-cards');
        tester.state<ScrollableState>(_list()).position.jumpTo(0);
        await tester.pumpAndSettle();
        await _filterVisible(tester, 'C2');
        expect(
          find.byKey(const Key('vocabLevel-C2')).hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets(
    'long vocabulary stays spelled together and definition fully wraps',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pump(
        tester,
        _Repository()
          ..words = const [
            VocabularyWord(
              id: 1,
              word: 'Internationalization',
              definitionVi:
                  'A long definition that remains readable without a fixed card height or a truncated maximum line count.',
              cefrLevel: 'C2',
              progress: VocabularyUserProgress(
                status: VocabularyStatus.unknown,
              ),
            ),
          ],
        scale: 1.6,
      );
      final card = find.byKey(const Key('vocabWord-1'));
      await tester.scrollUntilVisible(card, 160, scrollable: _list());
      await tester.pumpAndSettle();
      final word = tester.getRect(find.text('Internationalization'));
      final sound = tester.getRect(find.byKey(const Key('vocabAudio-1')));
      expect(word.overlaps(sound), isFalse);
      for (final element
          in find
              .descendant(of: card, matching: find.byType(RichText))
              .evaluate()) {
        expect(
          (element.renderObject! as RenderParagraph).didExceedMaxLines,
          isFalse,
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
}

Finder _list() => find
    .descendant(
      of: find.byKey(const PageStorageKey('vocabularyPagedList')),
      matching: find.byType(Scrollable),
    )
    .first;

Future<void> _filterVisible(WidgetTester tester, String value) async {
  final scroll = find.descendant(
    of: find.byKey(const Key('vocabLevelFilter')),
    matching: find.byType(Scrollable),
  );
  final state = tester.state<ScrollableState>(scroll);
  if (value == 'all') {
    state.position.jumpTo(0);
  } else {
    await tester.drag(
      find.byKey(const Key('vocabLevelFilter')),
      Offset(-state.position.maxScrollExtent - 40, 0),
    );
  }
  await tester.pumpAndSettle();
}

Future<GoRouter> _pump(
  WidgetTester tester,
  _Repository repo, {
  VocabularyFakeAudio? audio,
  int? topicId,
  Locale locale = const Locale('en'),
  double scale = 1,
  bool dark = false,
  bool settle = true,
  GlobalKey? boundary,
}) async {
  audio ??= VocabularyFakeAudio();
  addTearDown(audio.states.close);
  final router = GoRouter(
    initialLocation: AppRoutes.vocabularyWords,
    routes: [
      GoRoute(
        path: AppRoutes.learning,
        builder: (_, _) => const Scaffold(),
        routes: [
          GoRoute(
            path: 'vocabulary/words',
            builder: (_, _) => VocabularyListPage(
              repository: repo,
              playbackRepository: audio!,
              topicId: topicId,
            ),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, _) => const Scaffold(body: Text('word-detail')),
              ),
            ],
          ),
        ],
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
            disableAnimations: true,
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
  Completer<Result<VocabPage<VocabularyWord>>>? pending;
  @override
  Future<Result<VocabPage<VocabularyWord>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  }) =>
      pending?.future ??
      super.getWords(
        page: page,
        size: size,
        topicId: topicId,
        cefrLevel: cefrLevel,
        wordSearch: wordSearch,
        partOfSpeech: partOfSpeech,
      );
}
