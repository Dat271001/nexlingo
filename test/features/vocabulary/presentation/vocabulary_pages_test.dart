import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/flashcard_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/mini_game_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_detail_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_home_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_list_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import '../helpers/vocabulary_fakes.dart';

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
      'roboto-regular.ttf',
      'roboto-medium.ttf',
      'roboto-bold.ttf',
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
            fonts.resolve('materialicons-regular.otf'),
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
      expect(find.byKey(const Key('vocabRate-GOOD')), findsNothing);
      await tester.tap(find.byKey(const Key('vocabReveal')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('vocabRate-GOOD')));
      await tester.tap(find.byKey(const Key('vocabRate-GOOD')));
      await tester.pumpAndSettle();
      expect(repo.reviews, hasLength(1));
      expect(find.text('Try again'), findsOneWidget);
      repo.failWrites = false;
      repo.reviewPending = Completer();
      await tester.ensureVisible(find.text('Try again'));
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(find.text('Saving answer'), findsOneWidget);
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
      await tester.pumpAndSettle();
      expect(find.textContaining('9'), findsWidgets);
      await tester.ensureVisible(find.byKey(const Key('vocabNext')));
      await tester.tap(find.byKey(const Key('vocabNext')));
      await tester.pumpAndSettle();
      expect(find.text('sun'), findsOneWidget);
      expect(find.byKey(const Key('vocabReveal')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
  testWidgets('learn-only flashcards never rate or award XP', (tester) async {
    final repo = VocabularyFakeRepository()
      ..words = [vocabularyTestWords.first];
    final audio = VocabularyFakeAudio();
    addTearDown(audio.states.close);
    await tester.pumpWidget(
      _app(FlashcardPage(repository: repo, playbackRepository: audio)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('vocabReveal')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('vocabNext')));
    await tester.tap(find.byKey(const Key('vocabNext')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('vocabSessionAgain')), findsOneWidget);
    expect(repo.reviews, isEmpty);
    expect(repo.games, isEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  testWidgets(
    'mini-game taps submit only once while pending and permit explicit next',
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
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('vocabReplay')));
      await tester.pump();
      expect(audio.played, hasLength(1));
      await tester.ensureVisible(find.byKey(const Key('vocabOption-1')));
      await tester.tap(find.byKey(const Key('vocabOption-1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('vocabOption-1')));
      await tester.pump();
      expect(repo.games, hasLength(1));
      repo.gamePending!.complete(
        const Result.success(MiniGameReceipt(xpEarned: 3)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('vocabNext')), findsOneWidget);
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
          builder: (_, _) => VocabularyHomePage(repository: repo),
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
    await tester.scrollUntilVisible(
      find.byKey(const Key('vocabPracticeWord')),
      200,
    );
    await tester.tap(find.byKey(const Key('vocabPracticeWord')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.vocabularyFlashcards);
    expect(find.byKey(const Key('vocabReveal')), findsOneWidget);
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
            builder: (_, _) => VocabularyHomePage(repository: repo),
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
      expect(find.byType(NexLingoFeatureCard), findsNWidgets(3));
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
            ),
          );
          await tester.pumpAndSettle();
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
}) => MaterialApp(
  theme: _testTheme(),
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: child,
);

ThemeData _testTheme() {
  final theme = AppTheme.light();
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
