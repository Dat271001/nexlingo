import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_minimal_pair.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/minimal_pairs_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../../helpers/notification_test_support.dart';
import 'pronunciation_learning_widget_test_app.dart';

void main() {
  setUpNotificationTests();
  testWidgets('loads minimal pairs and renders both sides', (tester) async {
    final repository = _FakePronunciationLearningRepository(
      result: Result<List<IpaMinimalPair>>.success(<IpaMinimalPair>[
        minimalPair(),
      ]),
    );

    await _pumpMinimalPairs(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(repository.minimalPairsCalls, 1);
    expect(find.byKey(const Key('minimalPairsScreen')), findsOneWidget);
    expect(find.byKey(const Key('minimalPairCard-7')), findsOneWidget);
    expect(find.text('Long i versus short i'), findsOneWidget);
    expect(find.text('Backend supplied sound contrast.'), findsOneWidget);
    expect(find.text('/i:/'), findsOneWidget);
    expect(find.text('sheep'), findsOneWidget);
    expect(find.text('/\u0283i:p/'), findsOneWidget);
    expect(find.text('/\u026a/'), findsOneWidget);
    expect(find.text('ship'), findsOneWidget);
    expect(find.text('/\u0283\u026ap/'), findsOneWidget);
  });

  testWidgets('empty response renders truthful empty state', (tester) async {
    final repository = _FakePronunciationLearningRepository(
      result: const Result<List<IpaMinimalPair>>.success(<IpaMinimalPair>[]),
    );

    await _pumpMinimalPairs(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(repository.minimalPairsCalls, 1);
    expect(find.byKey(const Key('minimalPairsEmpty')), findsOneWidget);
    expect(find.text('Coming soon'), findsNothing);
  });

  testWidgets('missing audio disables only that side action', (tester) async {
    final repository = _FakePronunciationLearningRepository(
      result: Result<List<IpaMinimalPair>>.success(<IpaMinimalPair>[
        minimalPair(
          audio1Url: null,
          audio2Url: 'https://audio.example.test/ship.mp3',
        ),
      ]),
    );

    await _pumpMinimalPairs(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(
      _audioButton(tester, const Key('minimalPairAudioButton-7-1')).onPressed,
      isNull,
    );
    expect(
      _audioButton(tester, const Key('minimalPairAudioButton-7-2')).onPressed,
      isNotNull,
    );
  });

  testWidgets('audio action uses pronunciation playback cubit', (tester) async {
    final repository = _FakePronunciationLearningRepository(
      result: Result<List<IpaMinimalPair>>.success(<IpaMinimalPair>[
        minimalPair(audio1Url: 'https://audio.example.test/sheep.mp3'),
      ]),
      preparedSource: const PlayableAudioSource.url(
        'https://audio.example.test/prepared-sheep.mp3',
      ),
    );
    final playbackRepository = _FakeAudioPlaybackRepository();

    await _pumpMinimalPairs(
      tester,
      repository: repository,
      playbackRepository: playbackRepository,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('minimalPairAudioButton-7-1')));
    await tester.pumpAndSettle();

    expect(repository.audioRequests, hasLength(1));
    expect(
      repository.audioRequests.single.targetType,
      PronunciationAudioTargetType.exampleWord,
    );
    expect(repository.audioRequests.single.text, 'sheep');
    expect(
      repository.audioRequests.single.directUrl,
      'https://audio.example.test/sheep.mp3',
    );
    expect(playbackRepository.playedUrls, <String>[
      'https://audio.example.test/prepared-sheep.mp3',
    ]);
  });

  testWidgets('failure response renders retryable error state', (tester) async {
    final repository = _FakePronunciationLearningRepository(
      result: const Result<List<IpaMinimalPair>>.failure(
        AppFailure(code: AppErrorCode.unknown, message: 'Backend unavailable'),
      ),
    );

    await _pumpMinimalPairs(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('minimalPairsFailure')), findsOneWidget);
    expect(find.text('Backend unavailable'), findsOneWidget);
    expect(find.byKey(const Key('minimalPairsRetryButton')), findsOneWidget);
  });

  testWidgets('rendered minimal pair states stay stable across viewports', (
    tester,
  ) async {
    final errors = await captureFlutterErrors(tester, () async {
      await _pumpMinimalPairs(
        tester,
        repository: _FakePronunciationLearningRepository(
          result: const Result<List<IpaMinimalPair>>.success(
            <IpaMinimalPair>[],
          ),
        ),
        size: const Size(320, 568),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('minimalPairsEmpty')), findsOneWidget);

      await resetPronunciationLearningWidgetTree(tester);
      await _pumpMinimalPairs(
        tester,
        repository: _FakePronunciationLearningRepository(
          result: const Result<List<IpaMinimalPair>>.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'Backend unavailable',
            ),
          ),
        ),
        textScaler: const TextScaler.linear(1.6),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('minimalPairsFailure')), findsOneWidget);
      expect(find.byKey(const Key('minimalPairsRetryButton')), findsOneWidget);

      for (final configuration in <(Size, TextScaler)>[
        (const Size(320, 568), TextScaler.noScaling),
        (const Size(390, 844), TextScaler.noScaling),
        (const Size(390, 844), const TextScaler.linear(1.6)),
        (const Size(1024, 768), TextScaler.noScaling),
      ]) {
        await resetPronunciationLearningWidgetTree(tester);
        await _pumpMinimalPairs(
          tester,
          repository: _FakePronunciationLearningRepository(
            result: Result<List<IpaMinimalPair>>.success(<IpaMinimalPair>[
              minimalPair(
                audio1Url: null,
                audio2Url: 'https://audio.example.test/ship.mp3',
              ),
            ]),
          ),
          size: configuration.$1,
          textScaler: configuration.$2,
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('minimalPairsScreen')), findsOneWidget);
        expect(find.byKey(const Key('minimalPairCard-7')), findsOneWidget);
        expect(
          find.byKey(const Key('minimalPairAudioButton-7-1')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('minimalPairAudioButton-7-2')),
          findsOneWidget,
        );
      }
    });

    expect(errors, isEmpty);
  });
}

Future<void> _pumpMinimalPairs(
  WidgetTester tester, {
  required _FakePronunciationLearningRepository repository,
  _FakeAudioPlaybackRepository? playbackRepository,
  Size size = const Size(900, 760),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final screenKey = UniqueKey();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) =>
          buildTestNotificationHost(context, child, textScaler: textScaler),
      home: MediaQuery(
        data: MediaQueryData(size: size, textScaler: textScaler),
        child: MinimalPairsScreen(
          key: screenKey,
          repository: repository,
          audioPlaybackRepository:
              playbackRepository ?? _FakeAudioPlaybackRepository(),
        ),
      ),
    ),
  );
}

IconButton _audioButton(WidgetTester tester, Key key) {
  return tester.widget<IconButton>(
    find.descendant(of: find.byKey(key), matching: find.byType(IconButton)),
  );
}

final class _FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  _FakePronunciationLearningRepository({
    required this.result,
    this.preparedSource = const PlayableAudioSource.url(
      'https://audio.example.test/prepared.mp3',
    ),
  });

  final Result<List<IpaMinimalPair>> result;
  final PlayableAudioSource preparedSource;
  int minimalPairsCalls = 0;
  final List<PronunciationAudioRequest> audioRequests =
      <PronunciationAudioRequest>[];

  @override
  Future<Result<List<IpaMinimalPair>>> getMinimalPairs() async {
    minimalPairsCalls += 1;
    return result;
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

final class _FakeAudioPlaybackRepository implements AudioPlaybackRepository {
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

IpaMinimalPair minimalPair({
  int id = 7,
  String? audio1Url = 'https://audio.example.test/sheep.mp3',
  String? audio2Url = 'https://audio.example.test/ship.mp3',
}) {
  return IpaMinimalPair(
    id: id,
    title: 'Long i versus short i',
    description: 'Backend supplied sound contrast.',
    phoneme1Id: 10,
    phoneme1Symbol: '/i:/',
    word1: 'sheep',
    ipa1: '/\u0283i:p/',
    audio1Url: audio1Url,
    phoneme2Id: 11,
    phoneme2Symbol: '/\u026a/',
    word2: 'ship',
    ipa2: '/\u0283\u026ap/',
    audio2Url: audio2Url,
  );
}
