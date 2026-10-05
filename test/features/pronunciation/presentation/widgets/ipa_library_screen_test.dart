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
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_library_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../../helpers/notification_test_support.dart';
import 'pronunciation_learning_widget_test_app.dart';

void main() {
  setUpNotificationTests();
  testWidgets('first-load skeleton scrolls in a short viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 240);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final pending = Completer<Result<List<IpaPhoneme>>>();
    await pumpIpaLibrary(
      tester,
      repository: FakePronunciationLearningRepository(
        phonemesCompleter: pending,
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('ipaLibraryLoading')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byKey(const Key('ipaLibraryLoading')),
      const Offset(0, -120),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    pending.complete(const Result.success(<IpaPhoneme>[]));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('renders loading while phonemes are being fetched', (
    tester,
  ) async {
    final completer = Completer<Result<List<IpaPhoneme>>>();
    final repository = FakePronunciationLearningRepository(
      phonemesCompleter: completer,
    );

    await pumpIpaLibrary(tester, repository: repository);
    await tester.pump();

    expect(find.byKey(const Key('ipaLibraryLoading')), findsOneWidget);

    completer.complete(const Result.success(<IpaPhoneme>[]));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'renders loaded phonemes, filters, badges, unknown group, and no old cards',
    (tester) async {
      final repository = FakePronunciationLearningRepository(
        phonemes: <IpaPhoneme>[
          IpaPhoneme(
            id: 7,
            symbol: '/i:/',
            type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
            name: const BackendLocalizedText(en: 'Long ee'),
            isCommonVietnameseError: true,
            cefrIntroLevel: IpaCefrLevelValue.fromRaw('A1'),
          ),
          IpaPhoneme(
            id: 9,
            symbol: '/future/',
            type: IpaPhonemeTypeValue.fromRaw('FUTURE_TYPE'),
            name: const BackendLocalizedText(vi: 'Am moi'),
            isCommonVietnameseError: false,
          ),
        ],
      );

      await pumpIpaLibrary(tester, repository: repository);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ipaLibraryScreen')), findsOneWidget);
      expect(find.text('IPA Library'), findsWidgets);
      expect(
        find.text(
          'Browse IPA sounds, filter by type, and open details to practice.',
        ),
        findsNothing,
      );
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Monophthongs'), findsWidgets);
      expect(find.text('Diphthongs'), findsOneWidget);
      expect(find.text('Consonants'), findsOneWidget);
      expect(find.text('Special'), findsOneWidget);
      expect(find.text('Common Vietnamese errors'), findsOneWidget);
      expect(find.text('Other/Future'), findsOneWidget);
      expect(find.byKey(const Key('ipaPhonemeCard-7')), findsOneWidget);
      expect(find.byKey(const Key('ipaPhonemeCard-9')), findsOneWidget);
      expect(find.text('/i:/'), findsOneWidget);
      expect(find.text('/future/'), findsOneWidget);
      expect(find.text('Long ee'), findsOneWidget);
      expect(find.text('Am moi'), findsOneWidget);
      expect(find.byTooltip('Common Vietnamese error'), findsOneWidget);
      expect(find.text('A1'), findsOneWidget);
      expect(find.byKey(const Key('pronunciationExerciseList')), findsNothing);
    },
  );

  testWidgets('renders empty state after an empty backend result', (
    tester,
  ) async {
    await pumpIpaLibrary(
      tester,
      repository: FakePronunciationLearningRepository(),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaLibraryEmpty')), findsOneWidget);
    expect(find.text('No IPA sounds yet'), findsOneWidget);
    expect(
      find.text('Try another filter or refresh the library.'),
      findsOneWidget,
    );
  });

  testWidgets('renders failure state and retries the same operation', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      queuedResults: <Result<List<IpaPhoneme>>>[
        const Result.failure(
          AppFailure(
            code: AppErrorCode.networkUnavailable,
            message: 'Network down',
          ),
        ),
        Result.success(<IpaPhoneme>[ipaPhoneme(id: 4)]),
      ],
    );

    await pumpIpaLibrary(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaLibraryFailure')), findsOneWidget);
    expect(find.text('Could not load IPA library'), findsOneWidget);
    expect(find.text('Network down'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ipaLibraryRetryButton')));
    await tester.pumpAndSettle();

    expect(repository.getPhonemesCallCount, 2);
    expect(find.byKey(const Key('ipaPhonemeCard-4')), findsOneWidget);
  });

  testWidgets('rendered loading state reports no errors', (tester) async {
    final errors = await captureFlutterErrors(tester, () async {
      final completer = Completer<Result<List<IpaPhoneme>>>();
      await pumpIpaLibrary(
        tester,
        repository: FakePronunciationLearningRepository(
          phonemesCompleter: completer,
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('ipaLibraryLoading')), findsOneWidget);
      completer.complete(const Result.success(<IpaPhoneme>[]));
      await tester.pumpAndSettle();
    });

    expect(errors, isEmpty);
  });

  testWidgets('rendered empty state reports no errors at narrow width', (
    tester,
  ) async {
    final errors = await captureFlutterErrors(tester, () async {
      await pumpIpaLibrary(
        tester,
        repository: FakePronunciationLearningRepository(),
        size: const Size(320, 568),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ipaLibraryScreen')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('ipaLibraryEmpty')),
        80,
        scrollable: pronunciationContentScrollable(
          const Key('ipaLibraryScreen'),
        ),
      );
      expect(find.byKey(const Key('ipaLibraryEmpty')), findsOneWidget);
    });

    expect(errors, isEmpty);
  });

  testWidgets('rendered failure state reports no errors with retry control', (
    tester,
  ) async {
    final errors = await captureFlutterErrors(tester, () async {
      await pumpIpaLibrary(
        tester,
        repository: FakePronunciationLearningRepository(
          queuedResults: const <Result<List<IpaPhoneme>>>[
            Result<List<IpaPhoneme>>.failure(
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
      expect(find.byKey(const Key('ipaLibraryFailure')), findsOneWidget);
      expect(find.byKey(const Key('ipaLibraryRetryButton')), findsOneWidget);
    });

    expect(errors, isEmpty);
  });

  testWidgets('filter controls use Vietnamese localized labels', (
    tester,
  ) async {
    await pumpIpaLibrary(
      tester,
      repository: FakePronunciationLearningRepository(
        phonemes: <IpaPhoneme>[ipaPhoneme(id: 5)],
      ),
      locale: const Locale('vi'),
    );
    await tester.pumpAndSettle();

    expect(find.text('T\u1ea5t c\u1ea3'), findsOneWidget);
    expect(find.text('Nguy\u00ean \u00e2m \u0111\u01a1n'), findsWidgets);
    expect(find.text('Nguy\u00ean \u00e2m \u0111\u00f4i'), findsOneWidget);
    expect(find.text('Ph\u1ee5 \u00e2m'), findsOneWidget);
    expect(find.text('\u00c2m \u0111\u1eb7c bi\u1ec7t'), findsOneWidget);
    expect(
      find.text('L\u1ed7i ti\u1ebfng Vi\u1ec7t th\u01b0\u1eddng g\u1eb7p'),
      findsOneWidget,
    );
  });

  testWidgets('renders without overflow at supported viewport extremes', (
    tester,
  ) async {
    final errors = await captureFlutterErrors(tester, () async {
      for (final configuration in <(Size, TextScaler)>[
        (const Size(320, 568), TextScaler.noScaling),
        (const Size(390, 844), TextScaler.noScaling),
        (const Size(390, 844), const TextScaler.linear(1.6)),
        (const Size(1024, 768), TextScaler.noScaling),
      ]) {
        await resetPronunciationLearningWidgetTree(tester);
        await pumpIpaLibrary(
          tester,
          repository: FakePronunciationLearningRepository(
            phonemes: <IpaPhoneme>[
              IpaPhoneme(
                id: 6,
                symbol: '/i:/',
                type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
                name: const BackendLocalizedText(
                  en: 'Long close front unrounded vowel',
                  vi: 'Nguyen am don',
                ),
                isCommonVietnameseError: true,
                cefrIntroLevel: IpaCefrLevelValue.fromRaw('A1'),
              ),
              IpaPhoneme(
                id: 7,
                symbol: '/future/',
                type: IpaPhonemeTypeValue.fromRaw('FUTURE_TYPE'),
                name: const BackendLocalizedText(en: 'Future sound'),
                isCommonVietnameseError: false,
              ),
            ],
          ),
          size: configuration.$1,
          textScaler: configuration.$2,
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('ipaLibraryScreen')), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byKey(const Key('ipaPhonemeCard-6')),
          80,
          scrollable: pronunciationContentScrollable(
            const Key('ipaLibraryScreen'),
          ),
        );
        expect(find.byKey(const Key('ipaPhonemeCard-6')), findsOneWidget);
        expect(find.byKey(const Key('ipaLibraryFilter-all')), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byKey(const Key('ipaLibraryGroup-other')),
          80,
          scrollable: pronunciationContentScrollable(
            const Key('ipaLibraryScreen'),
          ),
        );
        expect(find.byKey(const Key('ipaLibraryGroup-other')), findsOneWidget);
      }
    });

    expect(errors, isEmpty);
  });

  testWidgets('tapping a phoneme card routes to IPA detail with backend ID', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      phonemes: <IpaPhoneme>[ipaPhoneme(id: 42)],
    );
    final router = GoRouter(
      initialLocation: AppRoutes.pronunciationIpaLibrary,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.pronunciationIpaLibrary,
          builder: (context, state) => IpaLibraryScreen(repository: repository),
          routes: <RouteBase>[
            GoRoute(
              path: ':phonemeId',
              builder: (context, state) => const Scaffold(
                body: SizedBox(key: Key('ipaDetailRouteTarget')),
              ),
            ),
          ],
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

    await tester.tap(find.byKey(const Key('ipaPhonemeCard-42')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.pronunciationIpaDetail(42));
    expect(find.byKey(const Key('ipaDetailRouteTarget')), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ipaPhonemeCard-42')), findsOneWidget);
  });
}

Future<void> pumpIpaLibrary(
  WidgetTester tester, {
  required FakePronunciationLearningRepository repository,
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
      builder: (context, child) =>
          buildTestNotificationHost(context, child, textScaler: textScaler),
      home: MediaQuery(
        data: MediaQueryData(size: size, textScaler: textScaler),
        child: IpaLibraryScreen(key: screenKey, repository: repository),
      ),
    ),
  );
}

IpaPhoneme ipaPhoneme({required int id}) {
  return IpaPhoneme(
    id: id,
    symbol: '/i:/',
    type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
    name: const BackendLocalizedText(en: 'Long ee', vi: 'Nguyen am don'),
    isCommonVietnameseError: false,
  );
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    this.phonemes = const <IpaPhoneme>[],
    this.phonemesCompleter,
    List<Result<List<IpaPhoneme>>>? queuedResults,
  }) : _queuedResults = List<Result<List<IpaPhoneme>>>.of(
         queuedResults ?? <Result<List<IpaPhoneme>>>[],
       );

  final List<IpaPhoneme> phonemes;
  final Completer<Result<List<IpaPhoneme>>>? phonemesCompleter;
  final List<Result<List<IpaPhoneme>>> _queuedResults;
  int getPhonemesCallCount = 0;
  IpaPhonemeTypeValue? lastType;
  bool? lastIsCommonError;

  @override
  Future<Result<List<IpaPhoneme>>> getPhonemes({
    IpaPhonemeTypeValue? type,
    bool? isCommonError,
  }) async {
    getPhonemesCallCount += 1;
    lastType = type;
    lastIsCommonError = isCommonError;
    final completer = phonemesCompleter;
    if (completer != null) {
      return completer.future;
    }
    if (_queuedResults.isNotEmpty) {
      return _queuedResults.removeAt(0);
    }
    return Result.success(phonemes);
  }
}
