import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_history_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import 'pronunciation_learning_widget_test_app.dart';

void main() {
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

  testWidgets('empty history renders truthful empty state with detail action', (
    tester,
  ) async {
    final repository = _FakePronunciationLearningRepository();

    final router = await _pumpHistoryRoute(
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

    await tester.tap(find.byKey(const Key('ipaHistoryBackToDetail')));
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.pronunciationIpaDetail(42),
    );
    expect(find.byKey(const Key('ipaDetailPlaceholder-42')), findsOneWidget);
  });

  testWidgets('loaded history renders backend fields only', (tester) async {
    final repository = _FakePronunciationLearningRepository(
      items: <IpaPracticeHistoryItem>[
        IpaPracticeHistoryItem(
          id: 7,
          word: 'ship',
          ipaTranscription: '/ship/',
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
        expect(find.byKey(const Key('ipaHistoryBackToDetail')), findsOneWidget);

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
  Size size = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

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
          ),
        ),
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
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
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
  });

  List<IpaPracticeHistoryItem> items;
  AppFailure? failure;
  final List<int> historyCalls = <int>[];

  @override
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(
    int phonemeId,
  ) async {
    historyCalls.add(phonemeId);
    final failure = this.failure;
    if (failure != null) {
      return Result<List<IpaPracticeHistoryItem>>.failure(failure);
    }
    return Result<List<IpaPracticeHistoryItem>>.success(items);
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
