import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_rule_detail_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';

import '../../../../helpers/fakes/fake_network_image_cache.dart';
import 'pronunciation_learning_widget_test_app.dart';

void main() {
  setUp(AppNotification.removeCurrent);
  tearDown(AppNotification.removeCurrent);

  testWidgets(
    'Markdown remote images use shared cache and local assets stay local',
    (tester) async {
      final cache = installNetworkImageCache();
      final repository = FakePronunciationLearningRepository(
        detail: ruleDetail(
          contentMarkdown:
              '![Mouth position](https://images.example.test/mouth.png)\n\n'
              '![](resource:assets/logo/generated/nexlingo_splash_logo.png)',
        ),
      );
      await pumpRuleDetail(tester, repository: repository);
      await tester.pumpAndSettle();
      expect(find.byType(AppNetworkImage), findsOneWidget);
      expect(
        tester
            .widget<AppNetworkImage>(find.byType(AppNetworkImage))
            .semanticLabel,
        'Mouth position',
      );
      expect(cache.requests, ['https://images.example.test/mouth.png']);
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      expect(
        tester
            .widgetList<Image>(find.byType(Image))
            .any((image) => image.image is AssetImage),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('invalid rule ID makes no repository call', (tester) async {
    final repository = FakePronunciationLearningRepository();

    await pumpRuleDetail(tester, repository: repository, ruleId: null);
    await tester.pumpAndSettle();

    expect(repository.detailCalls, isEmpty);
    expect(
      find.byKey(const Key('pronunciationRuleDetailInvalidRoute')),
      findsOneWidget,
    );
    expect(find.text('Pronunciation rule unavailable'), findsOneWidget);
  });

  testWidgets('renders loading while detail is being fetched', (tester) async {
    final completer = Completer<Result<PronunciationRuleDetail>>();
    final repository = FakePronunciationLearningRepository(
      detailCompleter: completer,
    );

    await pumpRuleDetail(tester, repository: repository);
    await tester.pump();

    expect(
      find.byKey(const Key('pronunciationRuleDetailLoading')),
      findsOneWidget,
    );

    completer.complete(Result.success(ruleDetail()));
    await tester.pumpAndSettle();
  });

  testWidgets('detail renders formatted Markdown and its own AppBar title', (
    tester,
  ) async {
    const markdown = '### Backend heading\n\n- **Stress** in `record`';
    final repository = FakePronunciationLearningRepository(
      detail: ruleDetail(contentMarkdown: markdown),
    );

    await pumpRuleDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('pronunciationRuleDetailScreen')),
      findsOneWidget,
    );
    expect(find.text('Word stress'), findsWidgets);
    expect(find.text('Backend summary'), findsOneWidget);
    expect(find.text('Rule details'), findsOneWidget);
    expect(find.text(markdown), findsNothing);
    expect(
      find.textContaining('Backend heading', findRichText: true),
      findsWidgets,
    );
    expect(find.textContaining('Stress', findRichText: true), findsWidgets);
  });

  testWidgets('renders backend LaTeX right arrow as readable text', (
    tester,
  ) async {
    const markdown =
        '### Examples\n\n- Hold on '
        r'$\rightarrow$'
        ' read as one word.';
    final repository = FakePronunciationLearningRepository(
      detail: ruleDetail(contentMarkdown: markdown),
    );

    await pumpRuleDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.textContaining('rightarrow', findRichText: true), findsNothing);
    expect(find.textContaining('\u2192', findRichText: true), findsWidgets);
  });

  testWidgets('unknown category renders generic category label', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: ruleDetail(
        category: PronunciationRuleCategoryValue.fromRaw('FUTURE_CATEGORY'),
      ),
    );

    await pumpRuleDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('Other'), findsOneWidget);
    expect(find.text('FUTURE_CATEGORY'), findsNothing);
  });

  testWidgets('renders backend examples with optional audio action', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: ruleDetail(
        examples: const <PronunciationRuleExample>[
          PronunciationRuleExample(
            word: 'asked',
            ipa: '/aeskt/',
            meaning: 'past form',
            audioUrl: 'https://audio.example.test/asked.mp3',
          ),
        ],
      ),
    );

    await pumpRuleDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('Examples'), findsOneWidget);
    expect(find.text('asked'), findsOneWidget);
    expect(find.text('/aeskt/'), findsOneWidget);
    expect(find.text('past form'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pronunciationRuleExampleAudio-0')));
    await tester.pumpAndSettle();

    expect(repository.audioRequests, hasLength(1));
    expect(
      repository.audioRequests.single.targetType,
      PronunciationAudioTargetType.exampleWord,
    );
    expect(
      repository.audioRequests.single.directUrl,
      'https://audio.example.test/asked.mp3',
    );
    expect(repository.audioRequests.single.text, 'asked');
  });

  testWidgets('example cards have equal size and compact audio action', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      detail: ruleDetail(
        examples: const <PronunciationRuleExample>[
          PronunciationRuleExample(
            word: 'asked',
            audioUrl: 'https://audio.example.test/asked.mp3',
          ),
          PronunciationRuleExample(
            word: 'worked',
            ipa: '/wɜːrkt/',
            meaning: 'A longer meaning that wraps on a narrow phone.',
          ),
        ],
      ),
    );

    await pumpRuleDetail(
      tester,
      repository: repository,
      size: const Size(320, 568),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('pronunciationRuleExample-1')),
    );
    await tester.pumpAndSettle();

    final first = find.byKey(const Key('pronunciationRuleExample-0'));
    final second = find.byKey(const Key('pronunciationRuleExample-1'));
    final audio = find.byKey(const Key('pronunciationRuleExampleAudio-0'));
    expect(tester.getSize(first), tester.getSize(second));
    expect(
      find.descendant(of: audio, matching: find.byType(IconButton)),
      findsOneWidget,
    );
    expect(
      tester.getRect(audio).center.dx,
      greaterThan(tester.getRect(first).center.dx),
    );
    expect(
      tester.getRect(audio).center.dy,
      lessThan(tester.getRect(first).center.dy),
    );
    expect(find.text('Play example'), findsNothing);
  });

  testWidgets('renders error state and retries detail load', (tester) async {
    final repository = FakePronunciationLearningRepository(
      queuedResults: <Result<PronunciationRuleDetail>>[
        const Result.failure(
          AppFailure(code: AppErrorCode.server, message: 'Backend down'),
        ),
        Result.success(ruleDetail()),
      ],
    );

    await pumpRuleDetail(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('pronunciationRuleDetailError')),
      findsOneWidget,
    );
    expect(
      AppNotification.listenable.value?.title,
      'Could not load pronunciation rule',
    );
    expect(AppNotification.listenable.value?.message, 'Backend down');
    expect(find.text('Backend down'), findsNothing);

    await tester.tap(
      find.byKey(const Key('pronunciationRuleDetailRetryButton')),
    );
    await tester.pumpAndSettle();

    expect(repository.detailCalls, <int>[12, 12]);
    expect(
      find.byKey(const Key('pronunciationRuleDetailScreen')),
      findsOneWidget,
    );
  });

  testWidgets(
    'rendered rule detail states stay stable across viewports and text scale',
    (tester) async {
      final errors = await captureFlutterErrors(tester, () async {
        final completer = Completer<Result<PronunciationRuleDetail>>();
        await pumpRuleDetail(
          tester,
          repository: FakePronunciationLearningRepository(
            detailCompleter: completer,
          ),
        );
        await tester.pump();
        expect(
          find.byKey(const Key('pronunciationRuleDetailLoading')),
          findsOneWidget,
        );
        completer.complete(Result.success(ruleDetail()));
        await tester.pumpAndSettle();

        await resetPronunciationLearningWidgetTree(tester);
        await pumpRuleDetail(
          tester,
          repository: FakePronunciationLearningRepository(
            queuedResults: const <Result<PronunciationRuleDetail>>[
              Result<PronunciationRuleDetail>.failure(
                AppFailure(code: AppErrorCode.server, message: 'Backend down'),
              ),
            ],
          ),
          textScaler: const TextScaler.linear(1.6),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('pronunciationRuleDetailError')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('pronunciationRuleDetailRetryButton')),
          findsOneWidget,
        );

        for (final configuration in <(Size, TextScaler)>[
          (const Size(320, 568), TextScaler.noScaling),
          (const Size(390, 844), TextScaler.noScaling),
          (const Size(390, 844), const TextScaler.linear(1.6)),
          (const Size(1024, 768), TextScaler.noScaling),
        ]) {
          await resetPronunciationLearningWidgetTree(tester);
          await pumpRuleDetail(
            tester,
            repository: FakePronunciationLearningRepository(
              detail: ruleDetail(
                category: PronunciationRuleCategoryValue.fromRaw(
                  'FUTURE_CATEGORY',
                ),
                contentMarkdown:
                    'Backend markdown body with a longer paragraph.',
                examples: const <PronunciationRuleExample>[
                  PronunciationRuleExample(
                    word: 'asked',
                    ipa: '/aeskt/',
                    meaning: 'past form',
                    audioUrl: 'https://audio.example.test/asked.mp3',
                  ),
                ],
              ),
            ),
            size: configuration.$1,
            textScaler: configuration.$2,
          );
          await tester.pumpAndSettle();

          expect(
            find.byKey(const Key('pronunciationRuleDetailScreen')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('pronunciationRuleDetailContent')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('pronunciationRuleExampleAudio-0')),
            findsOneWidget,
          );
          expect(find.text('Other'), findsOneWidget);
        }
      });

      expect(errors, isEmpty);
    },
  );
}

Future<void> pumpRuleDetail(
  WidgetTester tester, {
  required FakePronunciationLearningRepository repository,
  int? ruleId = 12,
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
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
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(size: size, textScaler: textScaler),
        child: PronunciationRuleDetailScreen(
          key: screenKey,
          ruleId: ruleId,
          repository: repository,
          audioPlaybackRepository: FakeAudioPlaybackRepository(),
        ),
      ),
    ),
  );
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    PronunciationRuleDetail? detail,
    this.detailCompleter,
    List<Result<PronunciationRuleDetail>>? queuedResults,
    this.preparedSource = const PlayableAudioSource.url(
      'https://audio.example.test/prepared.mp3',
    ),
  }) : detail = detail ?? ruleDetail(),
       _queuedResults = List<Result<PronunciationRuleDetail>>.of(
         queuedResults ?? <Result<PronunciationRuleDetail>>[],
       );

  final PronunciationRuleDetail detail;
  final Completer<Result<PronunciationRuleDetail>>? detailCompleter;
  final List<Result<PronunciationRuleDetail>> _queuedResults;
  final PlayableAudioSource preparedSource;
  final List<int> detailCalls = <int>[];
  final List<PronunciationAudioRequest> audioRequests =
      <PronunciationAudioRequest>[];

  @override
  Future<Result<PronunciationRuleDetail>> getRuleDetail(int id) async {
    detailCalls.add(id);
    final completer = detailCompleter;
    if (completer != null) {
      return completer.future;
    }
    if (_queuedResults.isNotEmpty) {
      return _queuedResults.removeAt(0);
    }
    return Result<PronunciationRuleDetail>.success(detail);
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
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> stop() async => const Result<void>.success(null);
}

PronunciationRuleDetail ruleDetail({
  PronunciationRuleCategoryValue? category,
  String? contentMarkdown = 'Backend markdown body.',
  List<PronunciationRuleExample> examples = const <PronunciationRuleExample>[],
}) {
  return PronunciationRuleDetail(
    id: 12,
    category: category ?? PronunciationRuleCategoryValue.fromRaw('WORD_STRESS'),
    title: const BackendLocalizedText(en: 'Word stress'),
    summary: const BackendLocalizedText(en: 'Backend summary'),
    contentMarkdown: contentMarkdown,
    examples: examples,
  );
}
