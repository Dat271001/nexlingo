import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/flashcard_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/mini_game_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_detail_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_home_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_list_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';
import '../helpers/vocabulary_fakes.dart';

const _detailWord = VocabularyWord(
  id: 1,
  word: 'Routine',
  ipaTranscription: '/ru:ti:n/',
  cefrLevel: 'A1',
  definitionVi:
      'Th\u00f3i quen h\u1eb1ng ng\u00e0y, n\u1ec1 n\u1ebfp sinh ho\u1ea1t',
  audioUsUrl: 'https://example.test/us.mp3',
  audioUkUrl: 'https://example.test/uk.mp3',
  progress: VocabularyUserProgress(status: VocabularyStatus.reviewing),
  exampleSentences: [
    VocabularyExample(
      sentence: 'Reading a book is part of my daily routine.',
      translationVi:
          '\u0110\u1ecdc s\u00e1ch l\u00e0 m\u1ed9t ph\u1ea7n trong th\u00f3i quen h\u1eb1ng ng\u00e0y c\u1ee7a t\u00f4i.',
    ),
  ],
  collocations: [
    VocabularyCollocation(
      phrase: 'daily routine',
      meaningVi: 'th\u00f3i quen h\u1eb1ng ng\u00e0y',
    ),
    VocabularyCollocation(
      phrase: 'break the routine',
      meaningVi: 'thay \u0111\u1ed5i th\u00f3i quen',
    ),
  ],
  nuanceNote:
      'Use routine for a regular pattern of activities, rather than a single action. A routine can change over time.',
  dialogue: [
    VocabularyDialogueLine(
      speaker: 'A',
      text: 'What is your morning routine?',
      translationVi:
          'Bu\u1ed5i s\u00e1ng b\u1ea1n th\u01b0\u1eddng l\u00e0m g\u00ec?',
    ),
    VocabularyDialogueLine(
      speaker: 'B',
      text: 'I read a book before breakfast.',
      translationVi:
          'T\u00f4i \u0111\u1ecdc s\u00e1ch tr\u01b0\u1edbc b\u1eefa s\u00e1ng.',
    ),
  ],
);

void main() {
  setUpAll(() async {
    if (!const bool.fromEnvironment('VOCAB_CAPTURE')) return;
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
    for (final file in [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]) {
      roboto.addFont(
        File.fromUri(
          fonts.resolve(file),
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await roboto.load();
    await (FontLoader('MaterialIcons')..addFont(
          File.fromUri(
            fonts.resolve('MaterialIcons-Regular.otf'),
          ).readAsBytes().then(ByteData.sublistView),
        ))
        .load();
  });
  testWidgets(
    'SRS reveal, real rating, loading lock, failure and same-attempt retry',
    (tester) async {
      final repo = VocabularyFakeRepository()..failWrites = true;
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      await tester.pumpWidget(
        _app(
          FlashcardPage(
            repository: repo,
            playbackRepository: audio,
            review: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.reviews, isEmpty);
      expect(find.byKey(const Key('vocabRate-GOOD')), findsOneWidget);
      await tester.tap(find.byKey(const Key('vocabReveal')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('vocabReveal')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('vocabRevealedMeaning')), findsNothing);
      expect(repo.reviews, isEmpty);
      await tester.tap(find.byKey(const Key('vocabReveal')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('vocabRate-GOOD')));
      await tester.tap(find.byKey(const Key('vocabRate-GOOD')));
      await tester.pumpAndSettle();
      expect(repo.reviews, hasLength(1));
      expect(find.text('Try again'), findsNothing);
      repo.failWrites = false;
      repo.reviewPending = Completer();
      await tester.ensureVisible(find.byKey(const Key('vocabRate-GOOD')));
      await tester.tap(find.byKey(const Key('vocabRate-GOOD')));
      await tester.pump();
      expect(find.text('Saving answer'), findsNothing);
      expect(find.byType(NexLingoLoader), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(find.byKey(const Key('vocabRate-EASY')))
            .onPressed,
        isNull,
      );
      expect(repo.reviews, hasLength(2));
      expect(repo.reviews[1], repo.reviews[0]);
      repo.reviewPending!.complete(
        const Result.success(ReviewReceipt(vocabularyId: 1, xpEarned: 9)),
      );
      await tester.pump();
      expect(find.text('+9 XP'), findsNothing);
      expect(find.byKey(const Key('vocabNext')), findsNothing);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('sun'), findsOneWidget);
      expect(find.byKey(const Key('vocabRevealedMeaning')), findsNothing);
      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .pixels,
        0,
      );
      expect(find.byKey(const Key('vocabReveal')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
  testWidgets(
    'learning flashcards reveal without mutation then submit rating',
    (tester) async {
      final repo = VocabularyFakeRepository()
        ..words = [vocabularyTestWords.first];
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      await tester.pumpWidget(
        _app(FlashcardPage(repository: repo, playbackRepository: audio)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('vocabNext')), findsNothing);
      await tester.tap(find.byKey(const Key('vocabReveal')));
      await tester.pumpAndSettle();
      expect(repo.reviews, isEmpty);
      expect(find.byKey(const Key('vocabNext')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('vocabRate-GOOD')));
      await tester.tap(find.byKey(const Key('vocabRate-GOOD')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const Key('vocabSessionAgain')), findsOneWidget);
      expect(repo.reviews.single.$2, ReviewRating.good);
      expect(repo.games, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
  testWidgets(
    'mini-game taps submit once and advance without waiting for persistence',
    (tester) async {
      final repo = VocabularyFakeRepository()..gamePending = Completer();
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      await tester.pumpWidget(
        _app(
          MiniGamePage(
            repository: repo,
            playbackRepository: audio,
            gameType: MiniGameType.listenChoose,
          ),
          reducedMotion: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('miniGameDismissReaction')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('vocabReplay')));
      await tester.tap(find.byKey(const Key('vocabReplay')));
      await tester.pump();
      expect(audio.played, hasLength(1));
      await tester.ensureVisible(find.byKey(const Key('vocabOption-1')));
      await tester.tap(find.byKey(const Key('vocabOption-1')));
      await tester.tap(find.byKey(const Key('vocabOption-1')));
      await tester.pump();
      expect(repo.games, hasLength(1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('vocabNext')), findsNothing);
      repo.gamePending!.complete(
        const Result.success(MiniGameReceipt(xpEarned: 3)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('vocabNext')), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
  testWidgets(
    'word search debounces and audio tap does not navigate to detail',
    (tester) async {
      final repo = VocabularyFakeRepository();
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      await tester.pumpWidget(
        _app(VocabularyListPage(repository: repo, playbackRepository: audio)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('vocabAudio-1')));
      await tester.pump();
      expect(audio.played, hasLength(1));
      await tester.enterText(find.byKey(const Key('vocabSearch')), 'ca');
      await tester.pump(const Duration(milliseconds: 200));
      expect(repo.searches, hasLength(1));
      await tester.enterText(find.byKey(const Key('vocabSearch')), 'cat');
      await tester.pump(const Duration(milliseconds: 349));
      expect(repo.searches, hasLength(1));
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(repo.searches.last.$2, 'cat');
      expect(find.text('sun'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
  testWidgets('actual catalog and practice controls reach their routes', (
    tester,
  ) async {
    final repo = VocabularyFakeRepository();
    final audio = VocabularyFakeAudio();
    addTearDown(audio.states.close);
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, _) =>
              _reducedMotion(context, VocabularyHomePage(repository: repo)),
        ),
        GoRoute(
          path: AppRoutes.vocabularyWords,
          builder: (_, _) =>
              VocabularyListPage(repository: repo, playbackRepository: audio),
        ),
        GoRoute(
          path: '/learning/vocabulary/words/:id',
          builder: (_, state) => VocabularyDetailPage(
            repository: repo,
            playbackRepository: audio,
            wordId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: AppRoutes.vocabularyFlashcards,
          builder: (_, state) => FlashcardPage(
            repository: repo,
            playbackRepository: audio,
            wordId: int.parse(state.uri.queryParameters['wordId']!),
          ),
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
    await tester.ensureVisible(find.byKey(const Key('vocabBrowseWords')));
    await tester.tap(find.byKey(const Key('vocabBrowseWords')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.vocabularyWords);
    await tester.ensureVisible(find.byKey(const Key('vocabWord-1')));
    await tester.tap(find.byKey(const Key('vocabWord-1')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.vocabularyDetail(1));
    final detail = tester.element(find.byType(VocabularyDetailPage));
    await tester.scrollUntilVisible(
      find.byKey(const Key('vocabPracticeWord')),
      200,
    );
    await tester.tap(find.byKey(const Key('vocabPracticeWord')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.vocabularyFlashcards);
    expect(find.byKey(const Key('vocabReveal')), findsOneWidget);
    await tester.tap(find.byKey(const Key('vocabReveal')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('vocabRate-GOOD')));
    await tester.tap(find.byKey(const Key('vocabRate-GOOD')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.ensureVisible(find.byKey(const Key('vocabSessionBack')));
    await tester.tap(find.byKey(const Key('vocabSessionBack')));
    await tester.pumpAndSettle();
    expect(tester.element(find.byType(VocabularyDetailPage)), same(detail));
    expect(repo.reviews, hasLength(1));
    expect(repo.games, isEmpty);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(VocabularyListPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  testWidgets(
    'Learn is a compact overview with reachable catalog and study entries',
    (tester) async {
      final repo = VocabularyFakeRepository();
      final destinations = {
        'vocabBrowseWords': AppRoutes.vocabularyWords,
        'vocabReviewNow': AppRoutes.vocabularyReview,
        'learnGames': AppRoutes.vocabularyGames,
        'learnTopics': AppRoutes.vocabularyTopics,
        'learnFlashcards': AppRoutes.vocabularyFlashcards,
      };
      final router = GoRouter(
        initialLocation: '/overview',
        routes: [
          GoRoute(
            path: '/overview',
            builder: (context, _) =>
                _reducedMotion(context, VocabularyHomePage(repository: repo)),
          ),
          for (final path in destinations.values)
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
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('learnProgressRing')), findsOneWidget);
      expect(find.text('cat'), findsNothing);
      expect(find.text('Everyday'), findsNothing);
      expect(repo.searches, isEmpty);
      for (final entry in destinations.entries) {
        final finder = find.byKey(Key(entry.key));
        await tester.scrollUntilVisible(finder, 200);
        await tester.tap(finder);
        await tester.pumpAndSettle();
        expect(find.text(entry.value), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
      }
      expect(repo.reviews, isEmpty);
      expect(repo.games, isEmpty);
    },
  );

  testWidgets('detail polish audio keeps US UK playback and stop ownership', (
    tester,
  ) async {
    final audio = VocabularyFakeAudio()..pending = Completer();
    addTearDown(audio.states.close);
    final repo = VocabularyFakeRepository()..words = [_detailWord];
    await tester.pumpWidget(
      _app(
        VocabularyDetailPage(
          repository: repo,
          playbackRepository: audio,
          wordId: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Vocabulary detail'), findsOneWidget);
    final us = find.byKey(const Key('vocabDetailUs'));
    final uk = find.byKey(const Key('vocabDetailUk'));
    await _detailVisible(tester, us);
    await tester.tap(us);
    await tester.pump();
    expect(audio.played, [_detailWord.audioUsUrl]);
    expect(
      find.descendant(of: us, matching: find.byType(CircularProgressIndicator)),
      findsOneWidget,
    );
    await tester.tap(us);
    await tester.pump();
    audio.pending!.complete(const Result.success(null));
    audio.pending = null;
    await tester.pumpAndSettle();
    await tester.tap(uk);
    await tester.pumpAndSettle();
    expect(audio.played, [_detailWord.audioUsUrl, _detailWord.audioUkUrl]);
    expect(
      find.descendant(
        of: uk,
        matching: find.byIcon(Icons.stop_circle_outlined),
      ),
      findsOneWidget,
    );
    expect(repo.reviews, isEmpty);
    expect(repo.games, isEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(audio.stops, greaterThanOrEqualTo(3));
  });

  testWidgets(
    'detail polish missing fields stay absent with neutral placeholder',
    (tester) async {
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      final repo = VocabularyFakeRepository()
        ..words = [const VocabularyWord(id: 1, word: 'Routine')];
      await tester.pumpWidget(
        _app(
          VocabularyDetailPage(
            repository: repo,
            playbackRepository: audio,
            wordId: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final image = tester.widget<VocabularyImage>(
        find.byType(VocabularyImage),
      );
      expect(image.placeholderColor, AppColors.neutral100);
      expect(find.byType(ExpansionTile), findsNothing);
      expect(find.text('A1'), findsNothing);
      expect(find.text('Reviewing'), findsNothing);
      for (final key in ['vocabDetailUs', 'vocabDetailUk']) {
        expect(
          tester.widget<TextButton>(find.byKey(Key(key))).onPressed,
          isNull,
        );
      }
      await _detailVisible(tester, find.byKey(const Key('vocabPracticeWord')));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'detail polish sections retain expansion through refresh error and retry',
    (tester) async {
      final repo = _DetailRepository()..pending = Completer();
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      await tester.pumpWidget(
        _app(
          VocabularyDetailPage(
            repository: repo,
            playbackRepository: audio,
            wordId: 1,
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      repo.pending!.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'fixture'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Try again'), findsOneWidget);
      repo.pending = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text(_detailWord.nuanceNote!), findsNothing);
      await _detailVisible(tester, find.text('Usage notes'));
      await tester.tap(find.text('Usage notes'));
      await tester.pumpAndSettle();
      await _detailVisible(tester, find.text('In context'));
      await tester.tap(find.text('In context'));
      await tester.pumpAndSettle();
      expect(find.text(_detailWord.nuanceNote!), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      repo.fail = true;
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(find.text(_detailWord.nuanceNote!), findsOneWidget);
      expect(find.text(_detailWord.dialogue.first.text), findsOneWidget);
      repo.fail = false;
      await _detailVisible(tester, find.text('Try again'), delta: -200);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      await _detailVisible(tester, find.text('Usage notes'));
      expect(find.text(_detailWord.nuanceNote!), findsOneWidget);
      await tester.tap(find.text('Usage notes'));
      await tester.pumpAndSettle();
      expect(find.text(_detailWord.nuanceNote!), findsNothing);
      expect(find.text(_detailWord.dialogue.first.text), findsOneWidget);
      expect(repo.reviews, isEmpty);
      expect(repo.games, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'detail expanders have no pressed flash and retain keyboard focus',
    (tester) async {
      final audio = VocabularyFakeAudio();
      addTearDown(audio.states.close);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        _app(
          RepaintBoundary(
            key: boundary,
            child: VocabularyDetailPage(
              repository: _DetailRepository(),
              playbackRepository: audio,
              wordId: 1,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final (title, content) in [
        ('Usage notes', _detailWord.nuanceNote!),
        ('In context', _detailWord.dialogue.first.text),
      ]) {
        final heading = find.text(title);
        await _detailVisible(tester, heading);
        final tile = find.ancestor(
          of: heading,
          matching: find.byType(ExpansionTile),
        );
        final theme = Theme.of(tester.element(tile));
        expect(theme.splashFactory, NoSplash.splashFactory);
        expect(theme.highlightColor, Colors.transparent);
        expect(theme.focusColor.a, greaterThan(0));
        final before = await _detailPixels(tester, boundary);
        final gesture = await tester.startGesture(tester.getCenter(heading));
        await tester.pump(kPressTimeout);
        await tester.pumpAndSettle();
        final pressed = await _detailPixels(tester, boundary);
        expect(pressed.length, before.length);
        expect(
          pressed.indexed.where((entry) => entry.$2 != before[entry.$1]).length,
          0,
          reason: 'Holding $title must not tint or flash the section',
        );
        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.text(content), findsOneWidget);
        await _detailVisible(tester, heading);
        final node = Focus.of(tester.element(heading));
        node.requestFocus();
        await tester.pumpAndSettle();
        expect(node.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text(content), findsNothing);
        node.unfocus();
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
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
      testWidgets('detail polish layout $width/$scale/$language dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = VocabularyFakeRepository()..words = [_detailWord];
        final audio = VocabularyFakeAudio();
        addTearDown(audio.states.close);
        final boundary = GlobalKey();
        await tester.pumpWidget(
          _app(
            RepaintBoundary(
              key: boundary,
              child: Navigator(
                onGenerateInitialRoutes: (_, _) => [
                  MaterialPageRoute<void>(builder: (_) => const Scaffold()),
                  MaterialPageRoute<void>(
                    builder: (_) => VocabularyDetailPage(
                      repository: repo,
                      playbackRepository: audio,
                      wordId: 1,
                    ),
                  ),
                ],
              ),
            ),
            scale: scale,
            locale: Locale(language),
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(
          tester.element(find.byType(VocabularyDetailPage)),
        );
        expect(find.byType(BackButton), findsOneWidget);
        expect(find.text(l.vocabDetailTitle), findsOneWidget);
        final name = '${width.toInt()}-$scale-$language';
        await _captureDetail(tester, boundary, '$name-summary');
        final practice = find.byKey(const Key('vocabPracticeWord'));
        await _detailVisible(tester, practice);
        expect(practice.hitTestable(), findsOneWidget);
        for (final title in [l.vocabNuance, l.vocabDialogue]) {
          await _detailVisible(tester, find.text(title));
          await tester.tap(find.text(title));
          await tester.pumpAndSettle();
        }
        expect(find.text(_detailWord.nuanceNote!), findsOneWidget);
        expect(find.text(_detailWord.dialogue.first.text), findsOneWidget);
        for (final (part, text) in [
          ('example', l.vocabExamples),
          ('phrases', l.vocabCollocations),
          ('notes', l.vocabNuance),
          ('dialogue', l.vocabDialogue),
        ]) {
          await _detailVisible(
            tester,
            find.text(text),
            delta: part == 'example' ? -200 : 200,
          );
          await _captureDetail(tester, boundary, '$name-$part');
          expect(tester.takeException(), isNull);
        }
        final body = find.byType(VocabularyBody);
        for (final element
            in find
                .descendant(of: body, matching: find.byType(RichText))
                .evaluate()) {
          final paragraph = element.renderObject! as RenderParagraph;
          expect(paragraph.didExceedMaxLines, isFalse);
          final bounds = tester.getRect(find.byWidget(element.widget));
          expect(bounds.left, greaterThanOrEqualTo(-.01));
          expect(bounds.right, lessThanOrEqualTo(width + .01));
        }
        expect(repo.reviews, isEmpty);
        expect(repo.games, isEmpty);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(VocabularyDetailPage), findsNothing);
      });
    }
  }

  for (final viewport in [
    (390.0, 844.0, 1.0),
    (320.0, 568.0, 1.0),
    (320.0, 568.0, 1.6),
    (1024.0, 768.0, 1.0),
  ]) {
    testWidgets(
      'rendered vocabulary surfaces at $viewport capture all layout errors',
      (tester) async {
        tester.view.physicalSize = Size(viewport.$1, viewport.$2);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final errors = <FlutterErrorDetails>[];
        final previous = FlutterError.onError;
        FlutterError.onError = errors.add;
        addTearDown(() => FlutterError.onError = previous);
        final repo = VocabularyFakeRepository();
        final audio = VocabularyFakeAudio();
        addTearDown(audio.states.close);
        final surfaces = <String, Widget>{
          'home': VocabularyHomePage(repository: repo),
          'detail': VocabularyDetailPage(
            repository: repo,
            playbackRepository: audio,
            wordId: 1,
          ),
          'review': FlashcardPage(
            repository: repo,
            playbackRepository: audio,
            review: true,
          ),
          'matching': MiniGamePage(
            repository: repo,
            playbackRepository: audio,
            gameType: MiniGameType.matchingFlash,
          ),
          'scramble': MiniGamePage(
            repository: repo,
            playbackRepository: audio,
            gameType: MiniGameType.wordScramble,
          ),
          'listen': MiniGamePage(
            repository: repo,
            playbackRepository: audio,
            gameType: MiniGameType.listenChoose,
          ),
        };
        for (final entry in surfaces.entries) {
          final boundary = GlobalKey();
          await tester.pumpWidget(
            _app(
              RepaintBoundary(key: boundary, child: entry.value),
              scale: viewport.$3,
              locale: const Locale('vi'),
              reducedMotion:
                  entry.value is VocabularyHomePage ||
                  entry.value is MiniGamePage,
            ),
          );
          await tester.pumpAndSettle();
          if (entry.value is MiniGamePage) {
            await tester.tap(find.byKey(const Key('miniGameDismissReaction')));
            await tester.pump();
          }
          if (const bool.fromEnvironment('VOCAB_CAPTURE')) {
            await tester.runAsync(() async {
              final image =
                  await (boundary.currentContext!.findRenderObject()!
                          as RenderRepaintBoundary)
                      .toImage();
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final dir = Directory('artifacts/vocabulary-ui')
                ..createSync(recursive: true);
              File(
                '${dir.path}/${entry.key}-${viewport.$1.toInt()}-${viewport.$3}.png',
              ).writeAsBytesSync(bytes!.buffer.asUint8List());
              image.dispose();
            });
          }
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -600),
          );
          await tester.pumpAndSettle();
          expect(errors, isEmpty, reason: '${entry.key}: $errors');
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        }
      },
    );
  }
}

Widget _app(
  Widget child, {
  double scale = 1,
  Locale locale = const Locale('en'),
  bool reducedMotion = false,
  bool dark = false,
}) => MaterialApp(
  theme: _testTheme(dark: dark),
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
  home: child,
);

// Business/navigation fixtures settle without decorative animation. The Learn
// overview suite separately executes the real Rive asset and lifecycle.
Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);

ThemeData _testTheme({bool dark = false}) {
  final theme = dark ? AppTheme.dark() : AppTheme.light();
  if (!const bool.fromEnvironment('VOCAB_CAPTURE')) return theme;
  // Render the same Android typography, not flutter_test's Ahem placeholders.
  return theme.copyWith(
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: theme.filledButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(
          theme.textTheme.labelLarge?.copyWith(fontFamily: 'Roboto'),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: theme.textButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(
          theme.textTheme.labelLarge?.copyWith(fontFamily: 'Roboto'),
        ),
      ),
    ),
  );
}

Future<List<int>> _detailPixels(
  WidgetTester tester,
  GlobalKey boundary,
) async => (await tester.runAsync(() async {
  final image =
      await (boundary.currentContext!.findRenderObject()!
              as RenderRepaintBoundary)
          .toImage();
  final data = await image.toByteData();
  image.dispose();
  return data!.buffer.asUint8List().toList();
}))!;

Future<void> _captureDetail(
  WidgetTester tester,
  GlobalKey boundary,
  String name,
) async {
  if (!const bool.fromEnvironment('VOCAB_CAPTURE')) return;
  await tester.runAsync(() async {
    final image =
        await (boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final directory = Directory(
      const String.fromEnvironment(
        'VOCAB_DETAIL_CAPTURE_DIR',
        defaultValue: 'artifacts/ui-review/vocabulary-detail-sep21',
      ),
    )..createSync(recursive: true);
    File(
      '${directory.path}/$name.png',
    ).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> _detailVisible(
  WidgetTester tester,
  Finder finder, {
  double delta = 200,
}) async {
  await tester.scrollUntilVisible(finder, delta, maxScrolls: 60);
  await tester.pumpAndSettle();
  // Refine after the lazy list has laid out its variable-height context sections.
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  expect(finder.hitTestable(), findsOneWidget);
}

class _DetailRepository extends VocabularyFakeRepository {
  Completer<Result<VocabularyWord>>? pending;
  bool fail = false;
  @override
  Future<Result<VocabularyWord>> getWord(int id) async =>
      pending?.future ??
      (fail
          ? const Result.failure(
              AppFailure(
                code: AppErrorCode.networkUnavailable,
                message: 'fixture',
              ),
            )
          : const Result.success(_detailWord));
}
