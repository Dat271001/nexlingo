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
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_bookmarks_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../../helpers/notification_test_support.dart';
import 'pronunciation_learning_widget_test_app.dart';

void main() {
  setUpNotificationTests();
  testWidgets('renders loading while bookmarks are being fetched', (
    tester,
  ) async {
    final completer = Completer<Result<List<IpaBookmark>>>();
    final repository = FakePronunciationLearningRepository(
      bookmarksCompleter: completer,
    );

    await pumpIpaBookmarks(tester, repository: repository);
    await tester.pump();

    expect(find.byKey(const Key('ipaBookmarksLoading')), findsOneWidget);

    completer.complete(const Result.success(<IpaBookmark>[]));
    await tester.pumpAndSettle();
  });

  testWidgets('empty bookmarks route back to IPA Library', (tester) async {
    final repository = FakePronunciationLearningRepository();
    final router = await pumpIpaBookmarks(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaBookmarksEmpty')), findsOneWidget);
    expect(find.text('No saved IPA sounds yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ipaBookmarksBrowseLibraryAction')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.pronunciationIpaLibrary);
    expect(find.byKey(const Key('ipaLibraryRouteTarget')), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ipaBookmarksEmpty')), findsOneWidget);
  });

  testWidgets('loaded bookmarks route to IPA Detail', (tester) async {
    final repository = FakePronunciationLearningRepository(
      bookmarks: <IpaBookmark>[sampleBookmark(phonemeId: 7)],
    );
    final router = await pumpIpaBookmarks(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaBookmarksScreen')), findsOneWidget);
    expect(find.byKey(const Key('ipaBookmarkCard-7')), findsOneWidget);

    await tester.tap(find.byKey(const Key('ipaBookmarkCard-7')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.pronunciationIpaDetail(7));
    expect(find.byKey(const Key('ipaDetailRouteTarget')), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ipaBookmarkCard-7')), findsOneWidget);
  });

  testWidgets('failure state retries bookmark loading', (tester) async {
    final repository = FakePronunciationLearningRepository(
      queuedBookmarkResults: <Result<List<IpaBookmark>>>[
        const Result.failure(
          AppFailure(
            code: AppErrorCode.networkUnavailable,
            message: 'Network down',
          ),
        ),
        Result.success(<IpaBookmark>[sampleBookmark(phonemeId: 9)]),
      ],
    );

    await pumpIpaBookmarks(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaBookmarksFailure')), findsOneWidget);
    expect(find.text('Network down'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ipaBookmarksRetryButton')));
    await tester.pumpAndSettle();

    expect(repository.bookmarkListCalls, 2);
    expect(find.byKey(const Key('ipaBookmarkCard-9')), findsOneWidget);
  });

  testWidgets(
    'rendered bookmark states stay stable across viewports and text scale',
    (tester) async {
      final errors = await captureFlutterErrors(tester, () async {
        final completer = Completer<Result<List<IpaBookmark>>>();
        await pumpIpaBookmarks(
          tester,
          repository: FakePronunciationLearningRepository(
            bookmarksCompleter: completer,
          ),
        );
        await tester.pump();
        expect(find.byKey(const Key('ipaBookmarksLoading')), findsOneWidget);
        completer.complete(const Result.success(<IpaBookmark>[]));
        await tester.pumpAndSettle();

        await resetPronunciationLearningWidgetTree(tester);
        await pumpIpaBookmarks(
          tester,
          repository: FakePronunciationLearningRepository(),
          size: const Size(320, 568),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('ipaBookmarksEmpty')), findsOneWidget);
        expect(
          find.byKey(const Key('ipaBookmarksBrowseLibraryAction')),
          findsOneWidget,
        );

        await resetPronunciationLearningWidgetTree(tester);
        await pumpIpaBookmarks(
          tester,
          repository: FakePronunciationLearningRepository(
            queuedBookmarkResults: const <Result<List<IpaBookmark>>>[
              Result<List<IpaBookmark>>.failure(
                AppFailure(
                  code: AppErrorCode.networkUnavailable,
                  message: 'Network down',
                ),
              ),
            ],
          ),
          textScaler: const TextScaler.linear(1.6),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('ipaBookmarksFailure')), findsOneWidget);
        expect(
          find.byKey(const Key('ipaBookmarksRetryButton')),
          findsOneWidget,
        );

        for (final configuration in <(Size, TextScaler)>[
          (const Size(320, 568), TextScaler.noScaling),
          (const Size(390, 844), TextScaler.noScaling),
          (const Size(390, 844), const TextScaler.linear(1.6)),
          (const Size(1024, 768), TextScaler.noScaling),
        ]) {
          await resetPronunciationLearningWidgetTree(tester);
          await pumpIpaBookmarks(
            tester,
            repository: FakePronunciationLearningRepository(
              bookmarks: <IpaBookmark>[
                sampleBookmark(
                  phonemeId: 7,
                  symbol: '/future-long-backend-symbol/',
                ),
              ],
            ),
            size: configuration.$1,
            textScaler: configuration.$2,
          );
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('ipaBookmarksScreen')), findsOneWidget);
          expect(find.byKey(const Key('ipaBookmarkCard-7')), findsOneWidget);
          expect(find.byKey(const Key('ipaBookmarkToggle-7')), findsOneWidget);
        }
      });

      expect(errors, isEmpty);
    },
  );
}

Future<GoRouter> pumpIpaBookmarks(
  WidgetTester tester, {
  required FakePronunciationLearningRepository repository,
  Size size = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final screenKey = UniqueKey();
  final router = GoRouter(
    initialLocation: AppRoutes.pronunciationBookmarks,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.pronunciationIpaLibrary,
        builder: (context, state) =>
            const Scaffold(body: SizedBox(key: Key('ipaLibraryRouteTarget'))),
        routes: <RouteBase>[
          GoRoute(
            path: ':phonemeId',
            builder: (context, state) => const Scaffold(
              body: SizedBox(key: Key('ipaDetailRouteTarget')),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.pronunciationBookmarks,
        builder: (context, state) => MediaQuery(
          data: MediaQueryData(size: size, textScaler: textScaler),
          child: IpaBookmarksScreen(key: screenKey, repository: repository),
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
      builder: (context, child) =>
          buildTestNotificationHost(context, child, textScaler: textScaler),
    ),
  );
  return router;
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    this.bookmarks = const <IpaBookmark>[],
    this.bookmarksCompleter,
    List<Result<List<IpaBookmark>>>? queuedBookmarkResults,
  }) : _queuedBookmarkResults = List<Result<List<IpaBookmark>>>.of(
         queuedBookmarkResults ?? <Result<List<IpaBookmark>>>[],
       );

  final List<IpaBookmark> bookmarks;
  final Completer<Result<List<IpaBookmark>>>? bookmarksCompleter;
  final List<Result<List<IpaBookmark>>> _queuedBookmarkResults;
  int bookmarkListCalls = 0;

  @override
  Future<Result<List<IpaBookmark>>> getBookmarks() async {
    bookmarkListCalls += 1;
    final completer = bookmarksCompleter;
    if (completer != null) {
      return completer.future;
    }
    if (_queuedBookmarkResults.isNotEmpty) {
      return _queuedBookmarkResults.removeAt(0);
    }
    return Result<List<IpaBookmark>>.success(bookmarks);
  }

  @override
  Future<Result<IpaBookmarkState>> toggleBookmark(int phonemeId) async {
    return Result<IpaBookmarkState>.success(
      IpaBookmarkState(phonemeId: phonemeId, isBookmarked: false),
    );
  }

  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) async {
    return Result<IpaPhonemeDetail>.success(
      IpaPhonemeDetail(
        phoneme: IpaPhoneme(
          id: id,
          symbol: '/i:/',
          type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
          name: const BackendLocalizedText(en: 'Long ee'),
        ),
        examples: const <IpaExampleWord>[],
      ),
    );
  }

  @override
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(
    int phonemeId,
  ) async {
    return const Result<List<IpaPracticeHistoryItem>>.success(
      <IpaPracticeHistoryItem>[],
    );
  }

  @override
  Future<Result<PlayableAudioSource>> prepareAudioSource(
    PronunciationAudioRequest request,
  ) async {
    return const Result<PlayableAudioSource>.success(
      PlayableAudioSource.unavailable(),
    );
  }

  @override
  Future<Result<void>> releaseTemporaryAudio(PlayableAudioSource source) async {
    return const Result<void>.success(null);
  }
}

IpaBookmark sampleBookmark({required int phonemeId, String symbol = '/i:/'}) {
  return IpaBookmark(
    phonemeId: phonemeId,
    symbol: symbol,
    type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
    name: const BackendLocalizedText(en: 'Long ee'),
    isCommonVietnameseError: true,
  );
}
