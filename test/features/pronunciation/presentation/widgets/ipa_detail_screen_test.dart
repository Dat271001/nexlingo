import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_detail_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_host.dart';

import '../../../../app/router/navigation_capture.dart';
import 'pronunciation_learning_widget_test_app.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  tearDown(AppNotification.removeCurrent);
  testWidgets('missing optional male audio disables only that action', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(
        audioMaleUrl: null,
        audioFemaleUrl: 'https://audio.example.test/i-female.mp3',
      ),
    );

    await pumpIpaDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaDetailScreen')), findsOneWidget);
    expect(find.byKey(const Key('ipaAudioButton-male')), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.descendant(
              of: find.byKey(const Key('ipaAudioButton-male')),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(find.byKey(const Key('ipaAudioButton-female')), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.descendant(
              of: find.byKey(const Key('ipaAudioButton-female')),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNotNull,
    );
    expect(
      find.byKey(const Key('ipaPracticeExampleButton-10')),
      findsOneWidget,
    );
  });

  testWidgets('missing video and tip does not block examples or practice', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(videoMouthUrl: null, pronunciationTip: null),
    );

    await pumpIpaDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('ipaDetailOptionalMediaUnavailable')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('ipaExampleWordCard-10')), findsOneWidget);
    expect(
      find.byKey(const Key('ipaPracticeExampleButton-10')),
      findsOneWidget,
    );
  });

  testWidgets('video-only optional media does not expose raw media URLs', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(pronunciationTip: null),
    );

    await pumpIpaDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('https://video.example.test/i.mp4'), findsNothing);
    expect(find.byKey(const Key('ipaExampleWordCard-10')), findsOneWidget);
    expect(
      find.byKey(const Key('ipaPracticeExampleButton-10')),
      findsOneWidget,
    );
  });

  testWidgets('tapping an example Practice button routes with verified IDs', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(),
    );
    final router = await pumpIpaDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ipaPracticeExampleButton-10')));
    await tester.pumpAndSettle();

    expect(
      router.state.uri.path,
      '/practice/pronunciation/ipa/1/examples/10/practice',
    );
    expect(find.byKey(const Key('ipaPracticeRouteTarget')), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ipaDetailScreen')), findsOneWidget);
  });

  testWidgets('tapping per-phoneme history action routes to phoneme history', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(),
    );
    final router = await pumpIpaDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(
      find.ancestor(
        of: find.byKey(const Key('ipaDetailHistoryAction')),
        matching: find.byType(AppBar),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('ipaDetailHistoryAction')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/practice/pronunciation/ipa/1/history');
    expect(find.byKey(const Key('ipaHistoryRouteTarget')), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ipaDetailScreen')), findsOneWidget);
  });

  testWidgets('detail keeps history in its dedicated screen only', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(),
      history: const <IpaPracticeHistoryItem>[
        IpaPracticeHistoryItem(id: 99, word: 'Past session'),
      ],
    );

    await pumpIpaDetail(tester, repository: repository);
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('ipaDetailScreen')),
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();

    expect(find.text('Past session'), findsNothing);
    expect(find.byKey(const Key('ipaDetailHistoryAction')), findsOneWidget);
  });

  testWidgets(
    'detail renders backend Vietnamese content without invented English copy',
    (tester) async {
      const vietnameseName = '\u00c2m i d\u00e0i';
      const vietnameseTip = 'K\u00e9o kh\u00f3e mi\u1ec7ng';
      final repository = FakePronunciationLearningRepository(
        detail: sampleIpaDetail(
          name: const BackendLocalizedText(vi: vietnameseName),
          pronunciationTip: const BackendLocalizedText(vi: vietnameseTip),
        ),
      );

      await pumpIpaDetail(tester, repository: repository);
      await tester.pumpAndSettle();

      expect(find.text(vietnameseName), findsOneWidget);
      expect(find.text(vietnameseTip), findsOneWidget);
      expect(find.text('Long ee'), findsNothing);
      expect(find.text('Keep the sound long.'), findsNothing);
    },
  );

  testWidgets('US and UK prefer their own protected TTS over static files', (
    tester,
  ) async {
    const sample =
        'https://test.example/api/v1/ipa/phonemes/tts/stream?text=%C9%94%CB%90&type=PHONEME&voice=';
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(
        audioMaleUrl: 'https://test.example/audio/ipa/us/p08.wav',
        audioFemaleUrl: 'https://test.example/audio/ipa/uk/p08.mp3',
        audioMaleTtsUrl: '${sample}MALE',
        audioFemaleTtsUrl: '${sample}FEMALE',
      ),
    );
    await pumpIpaDetail(
      tester,
      repository: repository,
      locale: const Locale('vi'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Giọng Mỹ (US)'), findsOneWidget);
    expect(find.text('Giọng Anh (UK)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ipaAudioButton-male')));
    await tester.pumpAndSettle();
    expect(repository.audioRequests.single.directUrl, '${sample}MALE');
    await tester.tap(find.byKey(const Key('ipaAudioButton-female')));
    await tester.pumpAndSettle();
    expect(repository.audioRequests, hasLength(2));
    expect(repository.audioRequests.last.directUrl, '${sample}FEMALE');
  });

  testWidgets('sample audio button sends a semantic playback request', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(
        audioFemaleUrl: 'https://audio.example.test/i-female.mp3',
      ),
    );

    await pumpIpaDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ipaAudioButton-female')));
    await tester.pumpAndSettle();

    expect(repository.audioRequests, hasLength(1));
    expect(
      repository.audioRequests.single.targetType,
      PronunciationAudioTargetType.phoneme,
    );
    expect(
      repository.audioRequests.single.directUrl,
      'https://audio.example.test/i-female.mp3',
    );
    expect(
      repository.audioRequests.single.voice,
      PronunciationAudioVoice.female,
    );
  });

  testWidgets('bookmark button resolves membership and toggles detail state', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(),
      bookmarks: <IpaBookmark>[sampleBookmark(phonemeId: 1)],
      bookmarkState: const IpaBookmarkState(phonemeId: 1, isBookmarked: false),
    );

    await pumpIpaDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Remove saved IPA sound'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ipaDetailBookmarkButton')));
    await tester.pumpAndSettle();

    expect(repository.toggleBookmarkCalls, <int>[1]);
    expect(repository.invalidatedBookmarkIds, <int>[1]);
    expect(find.byTooltip('Save IPA sound'), findsOneWidget);
  });

  testWidgets('bookmark lookup failure does not block detail content', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(),
      bookmarksFailure: const AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'offline',
      ),
    );

    await pumpIpaDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaDetailBookmarkError')), findsNothing);
    expect(AppNotification.listenable.value?.message, isNotNull);
    expect(find.byKey(const Key('ipaExampleWordCard-10')), findsOneWidget);
    expect(
      find.byKey(const Key('ipaPracticeExampleButton-10')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<IconButton>(
            find.descendant(
              of: find.byKey(const Key('ipaDetailBookmarkButton')),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets(
    'rendered detail states stay stable across viewports and text scale',
    (tester) async {
      final errors = await captureFlutterErrors(tester, () async {
        final completer = Completer<Result<IpaPhonemeDetail>>();
        await pumpIpaDetail(
          tester,
          repository: FakePronunciationLearningRepository(
            detailCompleter: completer,
          ),
        );
        await tester.pump();
        expect(find.byKey(const Key('ipaDetailLoading')), findsOneWidget);
        completer.complete(Result<IpaPhonemeDetail>.success(sampleIpaDetail()));
        await tester.pumpAndSettle();

        await resetPronunciationLearningWidgetTree(tester);
        await pumpIpaDetail(
          tester,
          repository: FakePronunciationLearningRepository(
            detailFailure: const AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'Backend unavailable',
            ),
          ),
          textScaler: const TextScaler.linear(1.6),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('ipaDetailFailure')), findsOneWidget);
        expect(find.byKey(const Key('ipaDetailRetryButton')), findsOneWidget);

        for (final configuration in <(Size, TextScaler)>[
          (const Size(320, 568), TextScaler.noScaling),
          (const Size(390, 844), TextScaler.noScaling),
          (const Size(390, 844), const TextScaler.linear(1.6)),
          (const Size(507, 768), const TextScaler.linear(1.3)),
          (const Size(820, 1180), TextScaler.noScaling),
          (const Size(1366, 1024), const TextScaler.linear(1.3)),
          (const Size(1024, 768), TextScaler.noScaling),
        ]) {
          final boundary = GlobalKey();
          await resetPronunciationLearningWidgetTree(tester);
          await pumpIpaDetail(
            tester,
            repository: FakePronunciationLearningRepository(
              detail: sampleIpaDetail(
                audioMaleUrl: null,
                audioFemaleUrl: null,
                videoMouthUrl: null,
                pronunciationTip: null,
              ),
              bookmarksFailure: const AppFailure(
                code: AppErrorCode.networkUnavailable,
                message: 'offline',
              ),
            ),
            size: configuration.$1,
            textScaler: configuration.$2,
            locale: const Locale('vi'),
            boundary: boundary,
          );
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('ipaDetailScreen')), findsOneWidget);
          expect(
            tester.getSize(find.byKey(const Key('ipaDetailScreen'))).width,
            lessThanOrEqualTo(720),
          );
          expect(find.byKey(const Key('ipaAudioButton-male')), findsOneWidget);
          expect(find.byKey(const Key('ipaDetailBookmarkError')), findsNothing);
          expect(
            find.byKey(const Key('ipaDetailOptionalMediaUnavailable')),
            findsOneWidget,
          );
          await tester.scrollUntilVisible(
            find.byKey(const Key('ipaPracticeExampleButton-10')),
            120,
            scrollable: find.descendant(
              of: find.byKey(const Key('ipaDetailScreen')),
              matching: find.byType(Scrollable),
            ),
          );
          expect(
            find.byKey(const Key('ipaPracticeExampleButton-10')),
            findsOneWidget,
          );
          await tester.ensureVisible(
            find.byKey(const Key('ipaExampleWordCard-10')),
          );
          await tester.pumpAndSettle();
          await captureNavigation(
            tester,
            boundary,
            'ipa-example-${configuration.$1.width}-${configuration.$2.scale(1)}',
          );
        }
      });

      expect(errors, isEmpty);
    },
  );
}

Future<GoRouter> pumpIpaDetail(
  WidgetTester tester, {
  required FakePronunciationLearningRepository repository,
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
  GlobalKey? boundary,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final audioPlaybackRepository = FakeAudioPlaybackRepository();
  final screenKey = UniqueKey();
  final router = GoRouter(
    initialLocation: AppRoutes.pronunciationIpaDetail(1),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.pronunciationIpaLibrary,
        builder: (context, state) =>
            const Scaffold(body: SizedBox(key: Key('ipaLibraryRouteTarget'))),
        routes: <RouteBase>[
          GoRoute(
            path: ':phonemeId',
            builder: (context, state) => MediaQuery(
              data: MediaQueryData(size: size, textScaler: textScaler),
              child: IpaDetailScreen(
                key: screenKey,
                phonemeId: int.tryParse(
                  state.pathParameters['phonemeId'] ?? '',
                ),
                repository: repository,
                audioPlaybackRepository: audioPlaybackRepository,
              ),
            ),
            routes: <RouteBase>[
              GoRoute(
                path: 'history',
                builder: (context, state) => const Scaffold(
                  body: SizedBox(key: Key('ipaHistoryRouteTarget')),
                ),
              ),
              GoRoute(
                path: 'examples/:exampleWordId/practice',
                builder: (context, state) => const Scaffold(
                  body: SizedBox(key: Key('ipaPracticeRouteTarget')),
                ),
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
      theme: navigationCaptureTheme(AppTheme.light()),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, child) => RepaintBoundary(
        key: boundary,
        child: AppNotificationHost(child: child!),
      ),
    ),
  );
  return router;
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    IpaPhonemeDetail? detail,
    this.detailCompleter,
    this.detailFailure,
    this.history = const <IpaPracticeHistoryItem>[],
    this.bookmarks = const <IpaBookmark>[],
    this.bookmarksFailure,
    this.bookmarkState = const IpaBookmarkState(
      phonemeId: 1,
      isBookmarked: false,
    ),
    this.bookmarkFailure,
    this.preparedSource = const PlayableAudioSource.url(
      'https://audio.example.test/prepared.mp3',
    ),
  }) : detail = detail ?? sampleIpaDetail();

  final IpaPhonemeDetail detail;
  final Completer<Result<IpaPhonemeDetail>>? detailCompleter;
  final AppFailure? detailFailure;
  final List<IpaPracticeHistoryItem> history;
  final List<IpaBookmark> bookmarks;
  final AppFailure? bookmarksFailure;
  final IpaBookmarkState bookmarkState;
  final AppFailure? bookmarkFailure;
  final PlayableAudioSource preparedSource;
  final List<PronunciationAudioRequest> audioRequests =
      <PronunciationAudioRequest>[];
  final List<int> toggleBookmarkCalls = <int>[];
  final List<int> invalidatedBookmarkIds = <int>[];

  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) async {
    final completer = detailCompleter;
    if (completer != null) {
      return completer.future;
    }
    final failure = detailFailure;
    if (failure != null) {
      return Result<IpaPhonemeDetail>.failure(failure);
    }
    return Result<IpaPhonemeDetail>.success(detail);
  }

  @override
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(
    int phonemeId,
  ) async {
    return Result<List<IpaPracticeHistoryItem>>.success(history);
  }

  @override
  Future<Result<List<IpaBookmark>>> getBookmarks() async {
    final failure = bookmarksFailure;
    if (failure != null) {
      return Result<List<IpaBookmark>>.failure(failure);
    }
    return Result<List<IpaBookmark>>.success(bookmarks);
  }

  @override
  Future<Result<IpaBookmarkState>> toggleBookmark(int phonemeId) async {
    toggleBookmarkCalls.add(phonemeId);
    final failure = bookmarkFailure;
    if (failure != null) {
      return Result<IpaBookmarkState>.failure(failure);
    }
    return Result<IpaBookmarkState>.success(bookmarkState);
  }

  @override
  void invalidateAfterBookmarkSuccess({required int phonemeId}) {
    invalidatedBookmarkIds.add(phonemeId);
  }

  @override
  Future<Result<PlayableAudioSource>> prepareAudioSource(
    PronunciationAudioRequest request,
  ) async {
    audioRequests.add(request);
    return Result<PlayableAudioSource>.success(preparedSource);
  }

  @override
  Future<Result<void>> releaseTemporaryAudio(PlayableAudioSource source) async {
    return const Result<void>.success(null);
  }
}

final class FakeAudioPlaybackRepository implements AudioPlaybackRepository {
  final List<String> playedUrls = <String>[];

  @override
  Stream<PlaybackState> get playbackState =>
      const Stream<PlaybackState>.empty();

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  Future<Result<void>> pause() async => const Result<void>.success(null);

  @override
  Future<Result<void>> playFromFile(String filePath) async {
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

IpaPhonemeDetail sampleIpaDetail({
  String? audioMaleUrl = 'https://audio.example.test/i-male.mp3',
  String? audioFemaleUrl,
  String? audioMaleTtsUrl,
  String? audioFemaleTtsUrl,
  String? videoMouthUrl = 'https://video.example.test/i.mp4',
  BackendLocalizedText? name = const BackendLocalizedText(
    en: 'Long ee',
    vi: 'Nguyen am i dai',
  ),
  BackendLocalizedText? pronunciationTip = const BackendLocalizedText(
    en: 'Keep the sound long.',
  ),
}) {
  return IpaPhonemeDetail(
    phoneme: IpaPhoneme(
      id: 1,
      symbol: '/i:/',
      type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
      name: name ?? const BackendLocalizedText(en: 'Long ee'),
      isCommonVietnameseError: true,
      audioMaleUrl: audioMaleUrl,
      audioFemaleUrl: audioFemaleUrl,
    ),
    audioMaleTtsUrl: audioMaleTtsUrl,
    audioFemaleTtsUrl: audioFemaleTtsUrl,
    videoMouthUrl: videoMouthUrl,
    pronunciationTip: pronunciationTip,
    examples: const <IpaExampleWord>[
      IpaExampleWord(
        id: 10,
        word: 'sheep',
        ipaTranscription: '/shi:p/',
        audioUrl: 'https://audio.example.test/sheep.mp3',
      ),
    ],
  );
}

IpaBookmark sampleBookmark({required int phonemeId}) {
  return IpaBookmark(
    phonemeId: phonemeId,
    symbol: '/i:/',
    type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
    name: const BackendLocalizedText(en: 'Long ee'),
  );
}
