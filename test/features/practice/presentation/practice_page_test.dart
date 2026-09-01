import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/features/practice/presentation/practice_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('shows pronunciation practice entry and opens the flow', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/practice',
      routes: <RouteBase>[
        GoRoute(
          path: '/practice',
          builder: (context, state) => const PracticePage(),
          routes: <RouteBase>[
            GoRoute(
              path: 'pronunciation',
              builder: (context, state) =>
                  const Scaffold(body: Text('Pronunciation destination')),
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(PracticePage)));

    /*
    expect(find.text(l10n.practiceTitle), findsOneWidget);
    expect(find.text('Luyện theo câu'), findsOneWidget);
    expect(find.text('Luyện theo hội thoại'), findsOneWidget);

    await tester.tap(find.text('Luyện theo câu'));
    await tester.pumpAndSettle();
    */

    expect(find.text(l10n.practiceTitle), findsOneWidget);
    expect(find.text(l10n.practicePronunciationLearningTitle), findsOneWidget);
    expect(
      find.text(l10n.practicePronunciationLearningDescription),
      findsOneWidget,
    );
    expect(find.text(l10n.practicePronunciationLearningAction), findsOneWidget);
    expect(find.textContaining('Dialogue'), findsNothing);
    expect(find.textContaining('History'), findsNothing);

    await tester.tap(find.text(l10n.practicePronunciationLearningAction));
    await tester.pumpAndSettle();

    expect(find.text('Pronunciation destination'), findsOneWidget);
  });
}
