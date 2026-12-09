import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/practice/presentation/practice_page.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../app/router/navigation_capture.dart';

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));

  for (final (width, scale, language, dark) in [
    (320.0, 1.0, 'vi', false),
    (320.0, 1.0, 'en', false),
    (360.0, 1.0, 'vi', false),
    (390.0, 1.0, 'vi', false),
    (390.0, 1.0, 'en', false),
    (390.0, 1.6, 'en', false),
    (320.0, 2.0, 'vi', false),
    (430.0, 1.0, 'vi', true),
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
            force: true,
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
      final header = tester.getRect(
        find.byKey(const Key('practicePinnedTitle')),
      );
      expect(
        tester.widget<Text>(find.text(l.practiceTitle)).style!.fontSize,
        24,
      );
      expect(
        tester.getRect(find.text(l.practiceSubtitle)).top -
            tester.getRect(find.text(l.practiceTitle)).bottom,
        closeTo(4, .1),
      );
      expect(find.byType(Divider), findsNothing);
      expect(find.byKey(const Key('practiceGames')), findsNothing);
      expect(find.text(l.practiceGamesCardTitle), findsNothing);
      expect(find.text(l.practiceCommunicationSection), findsOneWidget);
      final cta = tester.getRect(find.byKey(const Key('practiceSpeakingCta')));
      expect(cta.height, greaterThanOrEqualTo(48));
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('practiceSpeakingCta')),
      );
      expect(button.style!.minimumSize!.resolve({})!.height, 36);
      expect(
        tester
            .getRect(find.byKey(const Key('practiceSpeaking')))
            .contains(cta.bottomRight),
        isTrue,
      );
      final featureBottom = tester
          .getRect(find.byKey(const Key('practiceSpeaking')))
          .bottom;
      final feature = tester.getSize(find.byKey(const Key('practiceSpeaking')));
      final speakingTitle = tester.getRect(
        find.byKey(const Key('practiceSpeakingTitle')),
      );
      final speakingDescription = tester.getRect(
        find.byKey(const Key('practiceSpeakingDescription')),
      );
      expect(speakingTitle.left, speakingDescription.left);
      expect(cta.left, speakingTitle.left);
      expect(cta.right, lessThanOrEqualTo(speakingTitle.right));
      expect(
        speakingDescription.right,
        lessThanOrEqualTo(
          tester.getRect(find.byKey(const Key('practiceSpeakingArtwork'))).left,
        ),
      );
      if (scale == 1) {
        expect(feature.height, lessThanOrEqualTo(200));
        expect(speakingTitle.height, lessThanOrEqualTo(24));
      }
      await tester.scrollUntilVisible(
        find.byKey(const Key('practiceVocabulary')),
        200,
      );
      await tester.pumpAndSettle();
      final offset = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      await tester.runAsync(() async {
        for (final name in [
          'speaking',
          'vocabulary_wide',
          'pronunciation_wide',
          'reading_wide',
          'listening_wide',
          'grammar_wide',
        ]) {
          await precacheImage(
            AssetImage('assets/images/practice_$name.png'),
            tester.element(find.byType(PracticePage)),
            onError: (error, _) => fail('Missing practice artwork: $error'),
          );
        }
      });
      for (final image in tester.widgetList<Image>(find.byType(Image))) {
        expect(image.excludeFromSemantics, isTrue);
      }
      expect(
        featureBottom,
        lessThan(
          tester.getRect(find.byKey(const Key('practiceVocabulary'))).top +
              offset,
        ),
      );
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
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await tester.pumpAndSettle();
      await captureNavigation(
        tester,
        boundary,
        'practice-grid-$width-$scale-$language-$dark',
      );
      await tester.scrollUntilVisible(find.text(l.practiceSkillsSection), 200);
      await tester.pumpAndSettle();
      expect(find.text(l.practiceSkillsSection), findsOneWidget);
      await captureNavigation(
        tester,
        boundary,
        'practice-skills-$width-$scale-$language-$dark',
      );
      if (scale == 1) {
        final reading = tester.getRect(
          find.byKey(const Key('practice-reading')),
        );
        final listening = tester.getRect(
          find.byKey(const Key('practice-listening')),
        );
        final grammar = tester.getRect(
          find.byKey(const Key('practice-grammar')),
        );
        expect(reading.top, listening.top);
        expect(reading.size, listening.size);
        expect(grammar.top, greaterThan(reading.bottom));
        expect(grammar.height, lessThan(reading.height));
        expect(
          grammar.width,
          closeTo(reading.width + listening.width + 12, .1),
        );
        expect(reading.width, greaterThan(reading.height));
      }
      await tester.scrollUntilVisible(
        find.text(l.practiceOtherActivities),
        200,
      );
      await tester.pumpAndSettle();
      expect(find.text(l.practiceOtherActivities), findsOneWidget);
      expect(find.byKey(const Key('practiceAssignments')), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(const Key('practiceClassrooms'))).dy,
        greaterThan(
          tester.getBottomLeft(find.text(l.practiceOtherActivities)).dy,
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('practiceFlashcards')),
        300,
      );
      // Apply the final ensureVisible scroll offset before hit testing.
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('practiceFlashcards')).hitTestable(),
        findsOneWidget,
      );
      expect(find.byKey(const Key('practiceTopics')), findsNothing);
      expect(find.byKey(const Key('practiceReview')), findsNothing);
      for (final id in [
        'practiceClassrooms',
        'practiceWords',
        'practiceFlashcards',
      ]) {
        final tile = tester.widget<ListTile>(
          find.descendant(
            of: find.byKey(Key(id)),
            matching: find.byType(ListTile),
          ),
        );
        expect((tile.leading! as ExcludeSemantics).child, isA<Icon>());
        final icon = (tile.leading! as ExcludeSemantics).child as Icon;
        expect(
          icon.color,
          Theme.of(
            tester.element(find.byType(PracticePage)),
          ).colorScheme.primary,
        );
      }
      expect(
        tester.getRect(find.byKey(const Key('practicePinnedTitle'))),
        header,
      );
      await captureNavigation(
        tester,
        boundary,
        'practice-tools-$width-$scale-$language-$dark',
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final (key, route) in [
    ('practiceVocabulary', AppRoutes.learning),
    ('practiceWords', AppRoutes.vocabularyWords),
    ('practiceFlashcards', AppRoutes.vocabularyFlashcards),
    ('practicePronunciation', AppRoutes.pronunciationList),
    ('practiceSpeaking', AppRoutes.speaking),
    ('practiceSpeakingCta', AppRoutes.speaking),
    ('practiceClassrooms', ClassroomLocations.classes),
    for (final skill in ExerciseSkill.values)
      ('practice-${skill.name}', ExerciseLocations.catalog(skill)),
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
      await tester.pumpAndSettle();
      expect(find.byKey(Key(key)).hitTestable(), findsOneWidget);
      final scrollOffset = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, route);
      expect(find.text('Existing destination'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .pixels,
        closeTo(scrollOffset, .1),
      );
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

    addTearDown(router.dispose);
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
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('practicePronunciation')).hitTestable(),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('practicePronunciation')));
    await tester.pumpAndSettle();

    expect(find.text('Pronunciation destination'), findsOneWidget);
  });

  testWidgets('artwork failure keeps speaking readable and actionable', (
    tester,
  ) async {
    final bundle = _UnavailableArtworkBundle();
    final router = GoRouter(
      initialLocation: '/practice',
      routes: [
        GoRoute(
          path: '/practice',
          builder: (_, _) =>
              DefaultAssetBundle(bundle: bundle, child: const PracticePage()),
        ),
        GoRoute(
          path: AppRoutes.speaking,
          builder: (_, _) => const Scaffold(body: Text('Speaking destination')),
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
    expect(bundle.attempts, greaterThan(0));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('practiceSpeakingCta')));
    await tester.pumpAndSettle();
    expect(find.text('Speaking destination'), findsOneWidget);
  });
}

class _UnavailableArtworkBundle extends CachingAssetBundle {
  int attempts = 0;

  @override
  Future<ByteData> load(String key) {
    if (key.startsWith('assets/images/practice_')) {
      attempts++;
      return Future.error(StateError('Artwork unavailable'));
    }
    return rootBundle.load(key);
  }
}
