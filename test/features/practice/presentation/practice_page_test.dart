import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/practice/presentation/practice_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../app/router/navigation_capture.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);

  for (final (width, scale, language, dark) in [
    (390.0, 1.0, 'vi', false),
    (390.0, 1.0, 'en', false),
    (320.0, 2.0, 'vi', false),
    (768.0, 1.0, 'en', true),
  ]) {
    testWidgets('practice cards fit $width/$scale/$language/$dark', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: navigationCaptureTheme(
            dark ? AppTheme.dark() : AppTheme.light(),
          ),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => RepaintBoundary(
            key: boundary,
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
          ),
          home: const PracticePage(),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(PracticePage)));
      expect(
        DefaultTextStyle.of(
          tester.element(find.text(l.practiceTitle)),
        ).style.fontSize,
        18,
      );
      expect(
        tester.getRect(find.text(l.practiceSubtitle)).top -
            tester.getRect(find.text(l.practiceTitle)).bottom,
        closeTo(4, .1),
      );
      expect(find.byType(Divider), findsNothing);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsNothing);
      final vocabulary = tester.getRect(
        find.byKey(const Key('practiceVocabulary')),
      );
      final pronunciation = tester.getRect(
        find.byKey(const Key('practicePronunciation')),
      );
      if (scale == 1) {
        expect(vocabulary.top, pronunciation.top);
        expect(vocabulary.size, pronunciation.size);
        expect(vocabulary.right, lessThan(pronunciation.left));
      } else {
        expect(pronunciation.top, greaterThan(vocabulary.bottom));
      }
      await captureNavigation(
        tester,
        boundary,
        'practice-grid-$width-$scale-$language-$dark',
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('practiceTopics')),
        300,
      );
      // Apply the final ensureVisible scroll offset before hit testing.
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('practiceTopics')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final (key, route) in [
    ('practiceVocabulary', AppRoutes.learning),
    ('practiceWords', AppRoutes.vocabularyWords),
    ('practiceTopics', AppRoutes.vocabularyTopics),
    ('practiceFlashcards', AppRoutes.vocabularyFlashcards),
    ('practiceReview', AppRoutes.vocabularyReview),
    ('practiceGames', AppRoutes.vocabularyGames),
    ('practicePronunciation', AppRoutes.pronunciationList),
    ('practiceSpeaking', AppRoutes.speaking),
  ]) {
    testWidgets('practice hub preserves $key destination', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = GoRouter(
        initialLocation: '/practice',
        routes: [
          GoRoute(path: '/practice', builder: (_, _) => const PracticePage()),
          GoRoute(
            path: route,
            builder: (_, _) =>
                const Scaffold(body: Text('Existing destination')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byKey(Key(key)), 250);
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, route);
      expect(find.text('Existing destination'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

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
    await tester.scrollUntilVisible(
      find.byKey(const Key('practicePronunciation')),
      250,
    );
    expect(find.text(l10n.pronunciationTitle), findsOneWidget);
    expect(
      find.text(l10n.practicePronunciationCardDescription),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('practiceSpeaking')),
      250,
    );
    expect(find.byKey(const Key('practiceSpeaking')), findsOneWidget);
    expect(find.textContaining('Dialogue'), findsNothing);
    expect(find.textContaining('History'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('practicePronunciation')));
    await tester.tap(find.byKey(const Key('practicePronunciation')));
    await tester.pumpAndSettle();

    expect(find.text('Pronunciation destination'), findsOneWidget);
  });
}
