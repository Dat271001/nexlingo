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
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_rules_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../../helpers/notification_test_support.dart';
import 'pronunciation_learning_widget_test_app.dart';

void main() {
  setUpNotificationTests();
  testWidgets('renders loading while rules are being fetched', (tester) async {
    final completer = Completer<Result<List<PronunciationRule>>>();
    final repository = FakePronunciationLearningRepository(
      rulesCompleter: completer,
    );

    await pumpRules(tester, repository: repository);
    await tester.pump();

    expect(find.byKey(const Key('pronunciationRulesLoading')), findsOneWidget);

    completer.complete(const Result.success(<PronunciationRule>[]));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'renders backend rules, known filters, and generic unknown category label',
    (tester) async {
      final repository = FakePronunciationLearningRepository(
        rules: <PronunciationRule>[
          rule(
            id: 7,
            category: PronunciationRuleCategoryValue.fromRaw('WORD_STRESS'),
            title: const BackendLocalizedText(en: 'Stress backend title'),
            summary: const BackendLocalizedText(en: 'Stress backend summary'),
          ),
          rule(
            id: 9,
            category: PronunciationRuleCategoryValue.fromRaw('FUTURE_CATEGORY'),
            title: const BackendLocalizedText(en: 'Future backend title'),
          ),
        ],
      );

      await pumpRules(tester, repository: repository);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pronunciationRulesScreen')), findsOneWidget);
      expect(find.text('Pronunciation Rules'), findsWidgets);
      expect(find.text('Browse pronunciation guidance.'), findsNothing);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Word stress'), findsWidgets);
      expect(find.text('Linking sounds'), findsOneWidget);
      expect(find.text('Ending sounds'), findsOneWidget);
      expect(find.text('Consonant clusters'), findsOneWidget);
      expect(find.text('Intonation'), findsOneWidget);
      expect(find.text('Other'), findsOneWidget);
      expect(find.text('FUTURE_CATEGORY'), findsNothing);
      expect(find.text('Stress backend title'), findsOneWidget);
      expect(find.text('Stress backend summary'), findsOneWidget);
      expect(find.text('Future backend title'), findsOneWidget);
    },
  );

  testWidgets('filter calls repository with known backend category', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      rules: <PronunciationRule>[rule(id: 1)],
    );

    await pumpRules(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('pronunciationRulesFilter-wordStress')),
    );
    await tester.pumpAndSettle();

    expect(repository.categoryCalls.last?.backendValue, 'WORD_STRESS');
  });

  testWidgets('renders empty state after an empty backend result', (
    tester,
  ) async {
    await pumpRules(tester, repository: FakePronunciationLearningRepository());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pronunciationRulesEmpty')), findsOneWidget);
    expect(find.text('No pronunciation rules yet'), findsOneWidget);
    expect(
      find.text('Try another category or refresh the rules list.'),
      findsOneWidget,
    );
  });

  testWidgets('renders error state and retries the same category', (
    tester,
  ) async {
    final repository = FakePronunciationLearningRepository(
      queuedResults: <Result<List<PronunciationRule>>>[
        const Result.failure(
          AppFailure(
            code: AppErrorCode.networkUnavailable,
            message: 'Network down',
          ),
        ),
        Result.success(<PronunciationRule>[rule(id: 4)]),
      ],
    );

    await pumpRules(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pronunciationRulesError')), findsOneWidget);
    expect(find.text('Could not load pronunciation rules'), findsOneWidget);
    expect(find.text('Network down'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pronunciationRulesRetryButton')));
    await tester.pumpAndSettle();

    expect(repository.getRulesCallCount, 2);
    expect(find.byKey(const Key('pronunciationRuleCard-4')), findsOneWidget);
  });

  testWidgets(
    'rendered rules states stay stable across viewports and text scale',
    (tester) async {
      final errors = await captureFlutterErrors(tester, () async {
        final completer = Completer<Result<List<PronunciationRule>>>();
        await pumpRules(
          tester,
          repository: FakePronunciationLearningRepository(
            rulesCompleter: completer,
          ),
        );
        await tester.pump();
        expect(
          find.byKey(const Key('pronunciationRulesLoading')),
          findsOneWidget,
        );
        completer.complete(const Result.success(<PronunciationRule>[]));
        await tester.pumpAndSettle();

        await resetPronunciationLearningWidgetTree(tester);
        await pumpRules(
          tester,
          repository: FakePronunciationLearningRepository(),
          size: const Size(320, 568),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('pronunciationRulesScreen')),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.byKey(const Key('pronunciationRulesEmpty')),
          80,
          scrollable: pronunciationContentScrollable(
            const Key('pronunciationRulesScreen'),
          ),
        );
        expect(
          find.byKey(const Key('pronunciationRulesEmpty')),
          findsOneWidget,
        );

        await resetPronunciationLearningWidgetTree(tester);
        await pumpRules(
          tester,
          repository: FakePronunciationLearningRepository(
            queuedResults: const <Result<List<PronunciationRule>>>[
              Result<List<PronunciationRule>>.failure(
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
        expect(
          find.byKey(const Key('pronunciationRulesError')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('pronunciationRulesRetryButton')),
          findsOneWidget,
        );

        for (final configuration in <(Size, TextScaler)>[
          (const Size(320, 568), TextScaler.noScaling),
          (const Size(390, 844), TextScaler.noScaling),
          (const Size(390, 844), const TextScaler.linear(1.6)),
          (const Size(1024, 768), TextScaler.noScaling),
        ]) {
          await resetPronunciationLearningWidgetTree(tester);
          await pumpRules(
            tester,
            repository: FakePronunciationLearningRepository(
              rules: <PronunciationRule>[
                rule(
                  id: 9,
                  category: PronunciationRuleCategoryValue.fromRaw(
                    'FUTURE_CATEGORY',
                  ),
                  title: const BackendLocalizedText(
                    en: 'Future backend pronunciation rule title',
                  ),
                  summary: const BackendLocalizedText(
                    en: 'Long backend rule summary that should wrap cleanly.',
                  ),
                ),
              ],
            ),
            size: configuration.$1,
            textScaler: configuration.$2,
          );
          await tester.pumpAndSettle();

          expect(
            find.byKey(const Key('pronunciationRulesScreen')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('pronunciationRulesFilter-all')),
            findsOneWidget,
          );
          await tester.scrollUntilVisible(
            find.byKey(const Key('pronunciationRuleCard-9')),
            120,
            scrollable: pronunciationContentScrollable(
              const Key('pronunciationRulesScreen'),
            ),
          );
          expect(
            find.byKey(const Key('pronunciationRuleCard-9')),
            findsOneWidget,
          );
          expect(find.text('Other'), findsOneWidget);
        }
      });

      expect(errors, isEmpty);
    },
  );

  testWidgets('tapping rule item routes to detail', (tester) async {
    final repository = FakePronunciationLearningRepository(
      rules: <PronunciationRule>[rule(id: 42)],
    );
    final router = GoRouter(
      initialLocation: AppRoutes.pronunciationRules,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.pronunciationRules,
          builder: (context, state) =>
              PronunciationRulesScreen(repository: repository),
          routes: <RouteBase>[
            GoRoute(
              path: ':ruleId',
              builder: (context, state) => const Scaffold(
                body: SizedBox(key: Key('ruleDetailRouteTarget')),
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

    await tester.tap(find.byKey(const Key('pronunciationRuleCard-42')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.pronunciationRuleDetail(42));
    expect(find.byKey(const Key('ruleDetailRouteTarget')), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pronunciationRuleCard-42')), findsOneWidget);
  });
}

Future<void> pumpRules(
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
        child: PronunciationRulesScreen(key: screenKey, repository: repository),
      ),
    ),
  );
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    this.rules = const <PronunciationRule>[],
    this.rulesCompleter,
    List<Result<List<PronunciationRule>>>? queuedResults,
  }) : _queuedResults = List<Result<List<PronunciationRule>>>.of(
         queuedResults ?? <Result<List<PronunciationRule>>>[],
       );

  final List<PronunciationRule> rules;
  final Completer<Result<List<PronunciationRule>>>? rulesCompleter;
  final List<Result<List<PronunciationRule>>> _queuedResults;
  final List<PronunciationRuleCategoryValue?> categoryCalls =
      <PronunciationRuleCategoryValue?>[];
  int getRulesCallCount = 0;

  @override
  Future<Result<List<PronunciationRule>>> getRules({
    PronunciationRuleCategoryValue? category,
  }) async {
    getRulesCallCount += 1;
    categoryCalls.add(category);
    final completer = rulesCompleter;
    if (completer != null) {
      return completer.future;
    }
    if (_queuedResults.isNotEmpty) {
      return _queuedResults.removeAt(0);
    }
    return Result<List<PronunciationRule>>.success(rules);
  }
}

PronunciationRule rule({
  required int id,
  PronunciationRuleCategoryValue? category,
  BackendLocalizedText? title,
  BackendLocalizedText? summary,
  int? orderIndex,
}) {
  return PronunciationRule(
    id: id,
    category: category ?? PronunciationRuleCategoryValue.fromRaw('WORD_STRESS'),
    title: title ?? BackendLocalizedText(en: 'Rule $id'),
    summary: summary,
    orderIndex: orderIndex,
  );
}
