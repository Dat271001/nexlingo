import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_history_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../../helpers/notification_test_support.dart';
import 'pronunciation_learning_widget_test_app.dart';

void main() {
  setUpNotificationTests();
  testWidgets('invalid ID renders invalid route and makes no repository call', (
    tester,
  ) async {
    final repository = _FakePronunciationLearningRepository();

    await _pumpHistoryRoute(
      tester,
      repository: repository,
      initialLocation: '/practice/pronunciation/ipa/not-a-number/history',
    );

    expect(repository.historyCalls, isEmpty);
    expect(find.byKey(const Key('ipaHistoryInvalidRoute')), findsOneWidget);
    expect(find.text('This IPA sound link is not valid.'), findsOneWidget);
  });

  testWidgets(
    'empty history renders truthful empty state without extra action',
    (tester) async {
      final repository = _FakePronunciationLearningRepository();

      await _pumpHistoryRoute(
        tester,
        repository: repository,
        initialLocation: AppRoutes.pronunciationIpaHistory(42),
      );

      expect(repository.historyCalls, <int>[42]);
      expect(find.byKey(const Key('ipaHistoryEmpty')), findsOneWidget);
      expect(find.text('No practice history yet'), findsOneWidget);
      expect(
        find.text('Practice results for this IPA sound will appear here.'),
        findsOneWidget,
      );

      expect(find.byKey(const Key('ipaHistoryBackToDetail')), findsNothing);
    },
  );

  testWidgets('loaded history renders backend fields only', (tester) async {
    final repository = _FakePronunciationLearningRepository(
      items: <IpaPracticeHistoryItem>[
        IpaPracticeHistoryItem(
          id: 7,
          word: 'ship',
          ipaTranscription: '/ship/',
          meaningVi: 'con tàu',
          overallScore: 86,
          fluencyScore: 75.5,
          completenessScore: 92,
          stressCorrect: false,
          scoreColor: 'YELLOW',
          practicedAt: DateTime(2026, 9, 1, 14, 5),
        ),
      ],
    );

    await _pumpHistoryRoute(
      tester,
      repository: repository,
      initialLocation: AppRoutes.pronunciationIpaHistory(42),
    );

    expect(find.byKey(const Key('ipaHistoryLoaded')), findsOneWidget);
    expect(find.byKey(const Key('ipaHistoryItem-7')), findsOneWidget);
    expect(find.text('ship'), findsOneWidget);
    expect(find.text('/ship/'), findsOneWidget);
    expect(find.text('con tàu'), findsOneWidget);
    expect(find.text('Overall score'), findsOneWidget);
    expect(find.text('86'), findsOneWidget);
    expect(find.text('Fluency score'), findsOneWidget);
    expect(find.text('75.5'), findsOneWidget);
    expect(find.text('Completeness score'), findsOneWidget);
    expect(find.text('92'), findsOneWidget);
    expect(find.text('Stress needs practice'), findsOneWidget);
    expect(find.textContaining('Practiced Sep 1, 2026'), findsOneWidget);
    expect(find.byKey(const Key('ipaScoreColorChip-YELLOW')), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
    expect(find.text('Excellent'), findsNothing);
  });

  testWidgets('failure state offers retry', (tester) async {
    final repository = _FakePronunciationLearningRepository(
      failure: const AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'Network unavailable.',
      ),
    );

    await _pumpHistoryRoute(
      tester,
      repository: repository,
      initialLocation: AppRoutes.pronunciationIpaHistory(42),
    );

    expect(find.byKey(const Key('ipaHistoryFailure')), findsOneWidget);
    expect(find.text('Network unavailable.'), findsOneWidget);

    repository.failure = null;
    repository.items = const <IpaPracticeHistoryItem>[
      IpaPracticeHistoryItem(id: 8, word: 'sheep'),
    ];
    await tester.tap(find.byKey(const Key('ipaHistoryRetryButton')));
    await tester.pumpAndSettle();

    expect(repository.historyCalls, <int>[42, 42]);
    expect(find.text('sheep'), findsOneWidget);
  });

  testWidgets(
    'infinite scroll loads next page, recovers from inline load-more failure, and supports word filter chips',
    (tester) async {
      final page0Items = List<IpaPracticeHistoryItem>.generate(
        8,
        (index) => IpaPracticeHistoryItem(
          id: 100 - index,
          exampleWordId: index.isEven ? 20 : 21,
          phonemeId: 10,
          word: index.isEven ? 'ball' : 'call',
          overallScore: 80 + index,
        ),
      );
      final repository = _FakePronunciationLearningRepository(
        scriptedPages: <int, Result<IpaPracticeHistoryPage>>{
          0: Result.success(
            IpaPracticeHistoryPage(
              currentPage: 0,
              pageSize: 8,
              totalPages: 2,
              totalElements: 9,
              items: page0Items,
            ),
          ),
          1: const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'Could not load page 2.',
            ),
          ),
        },
      );

      await _pumpHistoryRoute(
        tester,
        repository: repository,
        initialLocation: AppRoutes.pronunciationIpaHistory(10),
      );

      expect(find.byKey(const Key('ipaHistoryWordFilter-20')), findsOneWidget);
      expect(find.byKey(const Key('ipaHistoryWordFilter-21')), findsOneWidget);

      // Scroll near the bottom to trigger next-page fetch (fails first).
      await tester.drag(
        find.byKey(const Key('ipaHistoryLoaded')),
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();

      // Existing items remain visible alongside inline retry footer.
      expect(
        find.byKey(const Key('ipaHistoryLoadMoreRetryButton')),
        findsOneWidget,
      );

      repository.scriptedPages[1] = const Result.success(
        IpaPracticeHistoryPage(
          currentPage: 1,
          pageSize: 8,
          totalPages: 2,
          totalElements: 9,
          items: <IpaPracticeHistoryItem>[
            IpaPracticeHistoryItem(
              id: 50,
              exampleWordId: 22,
              phonemeId: 10,
              word: 'tall',
              overallScore: 91,
            ),
          ],
        ),
      );

      await tester.ensureVisible(
        find.byKey(const Key('ipaHistoryLoadMoreRetryButton')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ipaHistoryLoadMoreRetryButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ipaHistoryItem-50')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('ipaHistoryItem-50')),
          matching: find.text('tall'),
        ),
        findsOneWidget,
      );

      // Selecting word filter resets pagination and filters by exampleWordId=20.
      repository.scriptedPages[0] = const Result.success(
        IpaPracticeHistoryPage(
          currentPage: 0,
          pageSize: 20,
          totalPages: 1,
          totalElements: 1,
          items: <IpaPracticeHistoryItem>[
            IpaPracticeHistoryItem(
              id: 52,
              exampleWordId: 20,
              phonemeId: 10,
              word: 'ball',
              overallScore: 88,
            ),
          ],
        ),
      );

      await tester.tap(find.byKey(const Key('ipaHistoryWordFilter-20')));
      await tester.pumpAndSettle();

      expect(repository.requests.last.exampleWordId, 20);
      expect(repository.requests.last.page, 0);
      expect(find.byKey(const Key('ipaHistoryItem-52')), findsOneWidget);
    },
  );

  testWidgets(
    'tapping history card opens detail with stored assessment, hides empty syllables, plays reference audio only, navigates to practice, and preserves scroll/pagination on back',
    (tester) async {
      final page0Items = List<IpaPracticeHistoryItem>.generate(
        8,
        (index) => IpaPracticeHistoryItem(
          id: 60 - index,
          exampleWordId: 20,
          phonemeId: 10,
          word: 'word-$index',
          overallScore: 85,
        ),
      );
      final playback = _FakeAudioPlaybackRepository();
      final repository = _FakePronunciationLearningRepository(
        scriptedPages: <int, Result<IpaPracticeHistoryPage>>{
          0: Result.success(
            IpaPracticeHistoryPage(
              currentPage: 0,
              pageSize: 8,
              totalPages: 2,
              totalElements: 9,
              items: page0Items,
            ),
          ),
          1: const Result.success(
            IpaPracticeHistoryPage(
              currentPage: 1,
              pageSize: 8,
              totalPages: 2,
              totalElements: 9,
              items: <IpaPracticeHistoryItem>[
                IpaPracticeHistoryItem(
                  id: 52,
                  exampleWordId: 20,
                  phonemeId: 10,
                  word: 'ball',
                  ipaTranscription: '/bɔːl/',
                  overallScore: 88,
                  scoreLevel: 'GOOD',
                  scoreColor: 'GREEN',
                ),
              ],
            ),
          ),
        },
        detailsById: <int, Result<IpaPracticeHistoryDetail>>{
          52: const Result.success(
            IpaPracticeHistoryDetail(
              practiceId: 52,
              exampleWordId: 20,
              phonemeId: 10,
              phonemeSymbol: '/ɔː/',
              word: 'ball',
              ipaTranscription: '/bɔːl/',
              meaningVi: 'quả bóng',
              wordAudioUrl: 'https://cdn.example/ball.mp3',
              ttsUrl: '/api/v1/ipa/phonemes/tts/stream?text=ball&type=WORD',
              scoreColor: 'GREEN',
              result: IpaPracticeResult(
                practiceId: 52,
                exampleWordId: 20,
                phonemeId: 10,
                overallScore: 88,
                scoreLevel: 'GOOD',
                fluencyScore: 85,
                completenessScore: 95,
                stressCorrect: true,
                syllableScores: <IpaSyllableScore>[],
                phonemeScores: <IpaPhonemeScore>[
                  IpaPhonemeScore(
                    phoneme: 'ɔː',
                    expectedPhoneme: 'ɔː',
                    recognizedPhoneme: 'ɒ',
                    accuracyScore: 72,
                    errorType: 'MISPRONUNCIATION',
                    correctionHint: 'Round your lips more.',
                    scoreLevel: 'NEEDS_PRACTICE',
                    color: 'ORANGE',
                  ),
                ],
              ),
            ),
          ),
        },
      );

      final router = await _pumpHistoryRoute(
        tester,
        repository: repository,
        playbackRepository: playback,
        initialLocation: AppRoutes.pronunciationIpaHistory(10),
      );

      // Scroll down to load page 1 so item 52 is visible.
      await tester.drag(
        find.byKey(const Key('ipaHistoryLoaded')),
        const Offset(0, -950),
      );
      await tester.pumpAndSettle();

      final listFinder = find.byKey(const Key('ipaHistoryLoaded'));
      await tester.ensureVisible(find.byKey(const Key('ipaHistoryItem-52')));
      await tester.pumpAndSettle();
      final scrollBefore = tester
          .widget<ListView>(listFinder)
          .controller!
          .offset;
      expect(scrollBefore, greaterThan(0));
      expect(find.byKey(const Key('ipaHistoryItem-52')), findsOneWidget);

      await tester.tap(find.byKey(const Key('ipaHistoryItem-52')));
      await tester.pumpAndSettle();

      expect(repository.detailCalls, <int>[52]);
      expect(find.byKey(const Key('ipaHistoryDetailLoaded')), findsOneWidget);
      expect(find.text('ball'), findsOneWidget);
      expect(find.text('quả bóng'), findsOneWidget);
      expect(find.text('Round your lips more.'), findsOneWidget);
      expect(find.text('ɒ'), findsOneWidget);
      // Empty syllables array must hide syllable breakdown section cleanly.
      expect(find.text('Syllables'), findsNothing);
      // Historical detail NEVER shows "Play your recording" button.
      expect(
        find.byKey(const Key('ipaResultPlayUserRecordingButton')),
        findsNothing,
      );
      expect(find.text('Play your recording'), findsNothing);

      // Reference audio plays preferred wordAudioUrl.
      await tester.tap(
        find.byKey(const Key('ipaHistoryDetailPlayReferenceButton')),
      );
      await tester.pump();
      expect(playback.playedUrls, <String>['https://cdn.example/ball.mp3']);

      // Returning to history preserves loaded page 1 items and scroll offset without reloading.
      final historyCallCountBeforePop = repository.requests.length;
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(repository.requests.length, historyCallCountBeforePop);
      expect(find.byKey(const Key('ipaHistoryItem-52')), findsOneWidget);
      expect(
        tester.widget<ListView>(listFinder).controller!.offset,
        closeTo(scrollBefore, 1.0),
      );

      // Open detail again and tap "Practice this word" -> navigates to IPA practice route.
      await tester.ensureVisible(find.byKey(const Key('ipaHistoryItem-52')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ipaHistoryItem-52')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('ipaPracticeAgainButton')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ipaPracticeAgainButton')));
      await tester.pumpAndSettle();

      expect(
        router.state.uri.path,
        AppRoutes.pronunciationIpaPractice(10, 20),
      );
      expect(
        find.byKey(const Key('ipaPracticeRoutePlaceholder-10-20')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'history detail 9105 not found returns to history and triggers refresh',
    (tester) async {
      final repository = _FakePronunciationLearningRepository(
        items: const <IpaPracticeHistoryItem>[
          IpaPracticeHistoryItem(id: 99, phonemeId: 10, word: 'deleted-word'),
        ],
        detailsById: <int, Result<IpaPracticeHistoryDetail>>{
          99: const Result.failure(
            AppFailure(
              code: AppErrorCode.unknown,
              message: 'Not found',
              cause: IpaApiError(code: 9105, message: 'Practice log not found'),
            ),
          ),
        },
      );

      await _pumpHistoryRoute(
        tester,
        repository: repository,
        initialLocation: AppRoutes.pronunciationIpaHistory(10),
        locale: const Locale('vi'),
      );

      await tester.tap(find.byKey(const Key('ipaHistoryItem-99')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ipaHistoryDetailNotFound')), findsOneWidget);
      expect(
        find.text('Không tìm thấy bản ghi lịch sử luyện tập này.'),
        findsOneWidget,
      );

      repository.items = const <IpaPracticeHistoryItem>[
        IpaPracticeHistoryItem(id: 100, phonemeId: 10, word: 'fresh-word'),
      ];
      await tester.tap(
        find.byKey(const Key('ipaHistoryDetailBackAndRefreshButton')),
      );
      await tester.pumpAndSettle();

      expect(repository.requests.last.forceRefresh, isTrue);
      expect(find.text('fresh-word'), findsOneWidget);
      expect(find.text('deleted-word'), findsNothing);
    },
  );

  testWidgets(
    'rendered history states stay stable across viewports and text scale',
    (tester) async {
      final errors = await captureFlutterErrors(tester, () async {
        await _pumpHistoryRoute(
          tester,
          repository: _FakePronunciationLearningRepository(),
          initialLocation: AppRoutes.pronunciationIpaHistory(42),
          size: const Size(320, 568),
        );
        expect(find.byKey(const Key('ipaHistoryEmpty')), findsOneWidget);
        expect(find.byKey(const Key('ipaHistoryBackToDetail')), findsNothing);

        await resetPronunciationLearningWidgetTree(tester);
        await _pumpHistoryRoute(
          tester,
          repository: _FakePronunciationLearningRepository(
            failure: const AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'Network unavailable.',
            ),
          ),
          initialLocation: AppRoutes.pronunciationIpaHistory(42),
          textScaler: const TextScaler.linear(1.6),
        );
        expect(find.byKey(const Key('ipaHistoryFailure')), findsOneWidget);
        expect(find.byKey(const Key('ipaHistoryRetryButton')), findsOneWidget);

        for (final configuration in <(Size, TextScaler)>[
          (const Size(320, 568), TextScaler.noScaling),
          (const Size(390, 844), TextScaler.noScaling),
          (const Size(390, 844), const TextScaler.linear(1.6)),
          (const Size(1024, 768), TextScaler.noScaling),
        ]) {
          await resetPronunciationLearningWidgetTree(tester);
          await _pumpHistoryRoute(
            tester,
            repository: _FakePronunciationLearningRepository(
              items: <IpaPracticeHistoryItem>[
                IpaPracticeHistoryItem(
                  id: 7,
                  word: 'a very long backend supplied practice word',
                  ipaTranscription: '/backend-transcription/',
                  overallScore: 86,
                  fluencyScore: 75.5,
                  completenessScore: 92,
                  stressCorrect: false,
                  scoreColor: 'MAGENTA',
                  practicedAt: DateTime(2026, 9, 1, 14, 5),
                ),
              ],
            ),
            initialLocation: AppRoutes.pronunciationIpaHistory(42),
            size: configuration.$1,
            textScaler: configuration.$2,
          );

          expect(find.byKey(const Key('ipaHistoryLoaded')), findsOneWidget);
          expect(find.byKey(const Key('ipaHistoryItem-7')), findsOneWidget);
          expect(
            find.byKey(const Key('ipaScoreColorChip-MAGENTA')),
            findsOneWidget,
          );
        }
      });

      expect(errors, isEmpty);
    },
  );
}

Future<GoRouter> _pumpHistoryRoute(
  WidgetTester tester, {
  required _FakePronunciationLearningRepository repository,
  required String initialLocation,
  AudioPlaybackRepository? playbackRepository,
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final audioRepo = playbackRepository ?? _FakeAudioPlaybackRepository();
  final screenKey = UniqueKey();
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/practice/pronunciation/ipa/:phonemeId/history',
        builder: (context, state) => MediaQuery(
          data: MediaQueryData(size: size, textScaler: textScaler),
          child: IpaHistoryScreen(
            key: screenKey,
            phonemeId: _strictPositiveInt(state.pathParameters['phonemeId']),
            repository: repository,
            audioPlaybackRepository: audioRepo,
          ),
        ),
      ),
      GoRoute(
        path:
            '/practice/pronunciation/ipa/:phonemeId/examples/:exampleWordId/practice',
        builder: (context, state) {
          final phonemeId = state.pathParameters['phonemeId']!;
          final wordId = state.pathParameters['exampleWordId']!;
          return Scaffold(
            body: KeyedSubtree(
              key: Key('ipaPracticeRoutePlaceholder-$phonemeId-$wordId'),
              child: const SizedBox.shrink(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/practice/pronunciation/ipa/:phonemeId',
        builder: (context, state) {
          final phonemeId = state.pathParameters['phonemeId']!;
          return Scaffold(
            body: KeyedSubtree(
              key: Key('ipaDetailPlaceholder-$phonemeId'),
              child: const SizedBox.shrink(),
            ),
          );
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      locale: locale,
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) =>
          buildTestNotificationHost(context, child, textScaler: textScaler),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

int? _strictPositiveInt(String? value) {
  if (value == null || !RegExp(r'^[1-9]\d*$').hasMatch(value)) {
    return null;
  }
  return int.tryParse(value);
}

final class _FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  _FakePronunciationLearningRepository({
    this.items = const <IpaPracticeHistoryItem>[],
    this.failure,
    Map<int, Result<IpaPracticeHistoryPage>>? scriptedPages,
    Map<int, Result<IpaPracticeHistoryDetail>>? detailsById,
  }) : scriptedPages =
           scriptedPages ?? <int, Result<IpaPracticeHistoryPage>>{},
       detailsById = detailsById ?? <int, Result<IpaPracticeHistoryDetail>>{};

  List<IpaPracticeHistoryItem> items;
  AppFailure? failure;
  final Map<int, Result<IpaPracticeHistoryPage>> scriptedPages;
  final Map<int, Result<IpaPracticeHistoryDetail>> detailsById;
  final List<int> historyCalls = <int>[];
  final List<int> detailCalls = <int>[];
  final List<
    ({
      int phonemeId,
      int page,
      int size,
      int? exampleWordId,
      bool forceRefresh,
    })
  >
  requests =
      <
        ({
          int phonemeId,
          int page,
          int size,
          int? exampleWordId,
          bool forceRefresh,
        })
      >[];

  @override
  Future<Result<IpaPracticeHistoryPage>> getPhonemeHistoryPage(
    int phonemeId, {
    int page = 0,
    int size = 20,
    int? exampleWordId,
    bool forceRefresh = false,
  }) async {
    historyCalls.add(phonemeId);
    requests.add((
      phonemeId: phonemeId,
      page: page,
      size: size,
      exampleWordId: exampleWordId,
      forceRefresh: forceRefresh,
    ));
    final scripted = scriptedPages[page];
    if (scripted != null) {
      return scripted;
    }
    final currentFailure = failure;
    if (currentFailure != null) {
      return Result<IpaPracticeHistoryPage>.failure(currentFailure);
    }
    return Result<IpaPracticeHistoryPage>.success(
      IpaPracticeHistoryPage(
        currentPage: page,
        pageSize: size,
        totalPages: items.isEmpty ? 0 : 1,
        totalElements: items.length,
        items: items,
      ),
    );
  }

  @override
  Future<Result<IpaPracticeHistoryDetail>> getPracticeHistoryDetail(
    int practiceId,
  ) async {
    detailCalls.add(practiceId);
    final configured = detailsById[practiceId];
    if (configured != null) {
      return configured;
    }
    return Result<IpaPracticeHistoryDetail>.success(
      IpaPracticeHistoryDetail(
        practiceId: practiceId,
        exampleWordId: 20,
        phonemeId: 10,
        word: 'ball',
        result: IpaPracticeResult(
          practiceId: practiceId,
          overallScore: 88,
          phonemeScores: const <IpaPhonemeScore>[],
        ),
      ),
    );
  }

  @override
  Future<Result<PlayableAudioSource>> prepareAudioSource(
    PronunciationAudioRequest request,
  ) async {
    final url = request.directUrl ?? request.ttsUrl;
    if (url != null) {
      return Result.success(PlayableAudioSource.url(url));
    }
    return const Result.success(PlayableAudioSource.unavailable());
  }

  @override
  Future<Result<void>> releaseTemporaryAudio(PlayableAudioSource source) async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<List<IpaBookmark>>> getBookmarks() async {
    return const Result<List<IpaBookmark>>.success(<IpaBookmark>[]);
  }

  @override
  Future<Result<List<IpaPhoneme>>> getPhonemes({
    IpaPhonemeTypeValue? type,
    bool? isCommonError,
  }) async {
    return const Result<List<IpaPhoneme>>.success(<IpaPhoneme>[]);
  }
}

final class _FakeAudioPlaybackRepository implements AudioPlaybackRepository {
  final StreamController<PlaybackState> _controller =
      StreamController<PlaybackState>.broadcast();
  final List<String> playedUrls = <String>[];
  final List<String> playedFiles = <String>[];

  @override
  Stream<PlaybackState> get playbackState => _controller.stream;

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  Future<Result<void>> pause() async => const Result<void>.success(null);

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    playedFiles.add(filePath);
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> playFromUrl(String url) async {
    playedUrls.add(url);
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> stop() async => const Result<void>.success(null);
}
