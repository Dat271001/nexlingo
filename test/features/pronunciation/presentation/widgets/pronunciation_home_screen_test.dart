import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_home_screen.dart';

import 'pronunciation_learning_widget_test_app.dart';

void main() {
  testWidgets(
    'shows IPA shortcuts and does not expose Dialogue or global history',
    (tester) async {
      await pumpPronunciationLearningWidget(
        tester,
        child: const PronunciationHomeScreen(),
      );

      expect(
        find.byKey(const Key('pronunciationHomeIpaLibraryAction')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('pronunciationHomeRulesAction')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('pronunciationHomeMinimalPairsAction')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('pronunciationHomeMasteryAction')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('pronunciationHomeBookmarksAction')),
        findsOneWidget,
      );
      expect(find.text('IPA Library'), findsOneWidget);
      expect(find.text('Explore English sounds and examples.'), findsOneWidget);
      expect(find.text('Pronunciation Rules'), findsOneWidget);
      expect(find.text('Review sound patterns and guidance.'), findsOneWidget);
      expect(find.text('Minimal Pairs'), findsOneWidget);
      expect(find.text('Compare sounds in similar words.'), findsOneWidget);
      expect(find.text('Mastery'), findsOneWidget);
      expect(
        find.text('Review your backend-reported pronunciation status.'),
        findsOneWidget,
      );
      expect(find.text('Bookmarks'), findsOneWidget);
      expect(find.text('Return to saved IPA sounds.'), findsOneWidget);
      expect(find.textContaining('Dialogue'), findsNothing);
      expect(find.textContaining('History'), findsNothing);
    },
  );

  testWidgets('renders without overflow at supported viewport extremes', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final errors = await captureFlutterErrors(tester, () async {
      for (final configuration in <(Size, TextScaler)>[
        (const Size(320, 568), TextScaler.noScaling),
        (const Size(390, 844), TextScaler.noScaling),
        (const Size(390, 844), const TextScaler.linear(1.6)),
        (const Size(1024, 768), TextScaler.noScaling),
      ]) {
        tester.view.physicalSize = configuration.$1;
        tester.view.devicePixelRatio = 1;
        await pumpPronunciationLearningWidget(
          tester,
          child: MediaQuery(
            data: MediaQueryData(
              size: configuration.$1,
              textScaler: configuration.$2,
            ),
            child: const PronunciationHomeScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('pronunciationHomeIpaLibraryAction')),
          findsOneWidget,
        );
        await tester.ensureVisible(
          find.byKey(const Key('pronunciationHomeBookmarksAction')),
        );
        expect(
          find.byKey(const Key('pronunciationHomeBookmarksAction')),
          findsOneWidget,
        );
      }
    });

    expect(errors, isEmpty);
  });
}
