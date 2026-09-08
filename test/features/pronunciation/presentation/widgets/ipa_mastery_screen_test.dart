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
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_mastery_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/l10n/generated/app_localizations_en.dart';
import 'package:nexlingo/l10n/generated/app_localizations_vi.dart';

void main() {
  testWidgets('renders loading while mastery is being fetched', (tester) async {
    final completer = Completer<Result<IpaMasterySummary>>();
    final repository = FakePronunciationLearningRepository(
      masteryCompleter: completer,
    );

    await pumpIpaMastery(tester, repository: repository);
    await tester.pump();

    expect(find.byKey(const Key('ipaMasteryLoading')), findsOneWidget);

    completer.complete(Result<IpaMasterySummary>.success(_summary()));
    await tester.pumpAndSettle();
  });

  testWidgets('loaded mastery renders backend counts and percentage', (
    tester,
  ) async {
    final l10n = AppLocalizationsEn();

    await pumpIpaMastery(
      tester,
      repository: FakePronunciationLearningRepository(mastery: _summary()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaMasteryScreen')), findsOneWidget);
    expect(find.text(l10n.ipaMasteryTitle), findsWidgets);
    expect(find.text(l10n.ipaMasterySubtitle), findsOneWidget);
    expect(find.text(l10n.ipaMasteryTotalPhonemes), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text(l10n.ipaMasteryMastered), findsOneWidget);
    expect(find.text('3'), findsNWidgets(2));
    expect(find.text(l10n.ipaMasteryLearning), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text(l10n.ipaMasteryNeedsPractice), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text(l10n.ipaMasteryUnlearned), findsOneWidget);
    expect(find.text(l10n.ipaMasteryOverallPercent), findsOneWidget);
    expect(find.text('42.5%'), findsOneWidget);
  });

  testWidgets(
    'per-phoneme rows show localized known status and returned row fields',
    (tester) async {
      final l10n = AppLocalizationsEn();

      await pumpIpaMastery(
        tester,
        repository: FakePronunciationLearningRepository(
          mastery: _summary(
            phonemes: <IpaPhonemeMastery>[
              IpaPhonemeMastery(
                id: 7,
                symbol: '/i:/',
                status: IpaMasteryStatusValue.fromRaw('MASTERED'),
                name: const BackendLocalizedText(en: 'Long ee'),
                averageScore: 81.25,
                maxScore: 95,
                practiceCount: 6,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(
        find.byKey(const Key('ipaMasteryScreen')),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ipaMasteryRow-7')), findsOneWidget);
      expect(find.text('/i:/'), findsOneWidget);
      expect(find.text('Long ee'), findsOneWidget);
      expect(find.text(l10n.ipaMasteryMastered), findsWidgets);
      expect(find.text(l10n.ipaMasteryAverageScore('81.25')), findsOneWidget);
      expect(find.text(l10n.ipaMasteryMaxScore('95')), findsOneWidget);
      expect(find.text(l10n.ipaMasteryPracticeCount(6)), findsOneWidget);
      expect(find.text('Correct'), findsNothing);
      expect(find.text('Passed'), findsNothing);
    },
  );

  testWidgets('row metrics use Vietnamese localized labels', (tester) async {
    final l10n = AppLocalizationsVi();

    await pumpIpaMastery(
      tester,
      locale: const Locale('vi'),
      repository: FakePronunciationLearningRepository(
        mastery: _summary(
          phonemes: <IpaPhonemeMastery>[
            IpaPhonemeMastery(
              id: 10,
              symbol: '/a/',
              status: IpaMasteryStatusValue.fromRaw('LEARNING'),
              averageScore: 81.25,
              maxScore: 95,
              practiceCount: 6,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const Key('ipaMasteryScreen')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.ipaMasteryAverageScore('81.25')), findsOneWidget);
    expect(find.text(l10n.ipaMasteryMaxScore('95')), findsOneWidget);
    expect(find.text(l10n.ipaMasteryPracticeCount(6)), findsOneWidget);
    expect(
      find.text(AppLocalizationsEn().ipaMasteryAverageScore('81.25')),
      findsNothing,
    );
  });

  testWidgets('unknown status renders generic label without raw UI leakage', (
    tester,
  ) async {
    final l10n = AppLocalizationsEn();

    await pumpIpaMastery(
      tester,
      repository: FakePronunciationLearningRepository(
        mastery: _summary(
          phonemes: <IpaPhonemeMastery>[
            IpaPhonemeMastery(
              id: 8,
              symbol: '/future/',
              status: IpaMasteryStatusValue.fromRaw('EXPERIMENTAL'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const Key('ipaMasteryScreen')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaMasteryRow-8')), findsOneWidget);
    expect(find.text(l10n.ipaMasteryUnknownStatus), findsOneWidget);
    expect(find.text('EXPERIMENTAL'), findsNothing);
  });

  testWidgets('tapping a phoneme row routes to IPA detail', (tester) async {
    final repository = FakePronunciationLearningRepository(
      mastery: _summary(
        phonemes: <IpaPhonemeMastery>[
          IpaPhonemeMastery(
            id: 42,
            symbol: '/z/',
            status: IpaMasteryStatusValue.fromRaw('LEARNING'),
          ),
        ],
      ),
    );
    final router = GoRouter(
      initialLocation: AppRoutes.pronunciationMastery,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.pronunciationMastery,
          builder: (context, state) => IpaMasteryScreen(repository: repository),
        ),
        GoRoute(
          path: '/practice/pronunciation/ipa/:phonemeId',
          builder: (context, state) =>
              const Scaffold(body: SizedBox(key: Key('ipaDetailRouteTarget'))),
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

    await tester.tap(find.byKey(const Key('ipaMasteryRow-42')));
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.pronunciationIpaDetail(42),
    );
    expect(find.byKey(const Key('ipaDetailRouteTarget')), findsOneWidget);
  });

  testWidgets('empty phonemes list still renders summary counts', (
    tester,
  ) async {
    final l10n = AppLocalizationsEn();

    await pumpIpaMastery(
      tester,
      repository: FakePronunciationLearningRepository(
        mastery: _summary(phonemes: const <IpaPhonemeMastery>[]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaMasteryScreen')), findsOneWidget);
    expect(find.text(l10n.ipaMasteryTotalPhonemes), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.byKey(const Key('ipaMasteryRow-7')), findsNothing);
  });

  testWidgets('renders failure state and retries loading mastery', (
    tester,
  ) async {
    final l10n = AppLocalizationsEn();

    final repository = FakePronunciationLearningRepository(
      queuedResults: <Result<IpaMasterySummary>>[
        const Result<IpaMasterySummary>.failure(
          AppFailure(
            code: AppErrorCode.networkUnavailable,
            message: 'Network down',
          ),
        ),
        Result<IpaMasterySummary>.success(_summary()),
      ],
    );

    await pumpIpaMastery(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaMasteryFailure')), findsOneWidget);
    expect(find.text(l10n.ipaMasteryErrorTitle), findsOneWidget);
    expect(find.text('Network down'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ipaMasteryRetryButton')));
    await tester.pumpAndSettle();

    expect(repository.getMasteryCallCount, 2);
    expect(find.byKey(const Key('ipaMasteryScreen')), findsOneWidget);
  });
}

Future<void> pumpIpaMastery(
  WidgetTester tester, {
  required FakePronunciationLearningRepository repository,
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: IpaMasteryScreen(repository: repository),
    ),
  );
}

IpaMasterySummary _summary({List<IpaPhonemeMastery>? phonemes}) {
  return IpaMasterySummary(
    totalPhonemes: 12,
    masteredCount: 3,
    learningCount: 4,
    needsPracticeCount: 2,
    unlearnedCount: 3,
    overallMasteryPercent: 42.5,
    phonemes:
        phonemes ??
        <IpaPhonemeMastery>[
          IpaPhonemeMastery(
            id: 7,
            symbol: '/i:/',
            status: IpaMasteryStatusValue.fromRaw('MASTERED'),
          ),
        ],
  );
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    IpaMasterySummary? mastery,
    this.masteryCompleter,
    List<Result<IpaMasterySummary>>? queuedResults,
  }) : mastery = mastery ?? _summary(),
       _queuedResults = queuedResults ?? <Result<IpaMasterySummary>>[];

  final IpaMasterySummary mastery;
  final Completer<Result<IpaMasterySummary>>? masteryCompleter;
  final List<Result<IpaMasterySummary>> _queuedResults;
  int getMasteryCallCount = 0;

  @override
  Future<Result<IpaMasterySummary>> getMastery() async {
    getMasteryCallCount += 1;
    final completer = masteryCompleter;
    if (completer != null) {
      return completer.future;
    }
    if (_queuedResults.isNotEmpty) {
      return _queuedResults.removeAt(0);
    }
    return Result<IpaMasterySummary>.success(mastery);
  }
}
