import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/flashcard_view.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import '../../../../app/router/navigation_capture.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets('reveal is explicit and preserves the word and audio action', (
    tester,
  ) async {
    var revealed = false;
    var replays = 0;
    var reveals = 0;
    var builds = 0;
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) {
              builds++;
              return FlashcardView(
                word: 'resilient',
                showImage: false,
                definition: 'Able to recover after difficulty',
                revealed: revealed,
                onReveal: () => setState(() {
                  revealed = true;
                  reveals++;
                }),
                contextContent: const [Text('A contextual example.')],
                audioActions: <Widget>[
                  IconButton(
                    tooltip: context.l10n.playReference,
                    onPressed: () => replays++,
                    icon: const Icon(Icons.volume_up_outlined),
                  ),
                ],
              );
            },
          ),
        ),
      );
      expect(find.text('resilient'), findsOneWidget);
      expect(find.text('Able to recover after difficulty'), findsNothing);
      await tester.tap(find.byIcon(Icons.volume_up_outlined));
      expect(replays, 1);
      expect(revealed, isFalse);
      expect(find.text('A contextual example.'), findsNothing);
      expect(
        find.bySemanticsLabel('Vocabulary card. Tap to reveal the meaning'),
        findsOneWidget,
      );
      final state = tester.state(find.byType(FlashcardView));
      final size = tester.getSize(find.byType(FlashcardView));
      await tester.tap(find.text('Tap to flip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Able to recover after difficulty'), findsNothing);
      expect(
        tester
            .widget<Transform>(find.byKey(const Key('vocabFlipTransform')))
            .transform
            .entry(0, 0),
        greaterThan(0),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Able to recover after difficulty'), findsOneWidget);
      expect(
        tester
            .widget<Transform>(find.byKey(const Key('vocabFlipTransform')))
            .transform
            .entry(0, 0),
        greaterThan(0),
      );
      await tester.pumpAndSettle();
      expect(revealed, isTrue);
      expect(find.text('Able to recover after difficulty'), findsOneWidget);
      expect(find.text('resilient'), findsOneWidget);
      expect(find.text('A contextual example.'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Word meaning. Tap to return to the front'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.volume_up_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.volume_up_outlined));
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Tap to flip'));
        await tester.pumpAndSettle();
        expect(find.text('Able to recover after difficulty'), findsNothing);
        expect(
          find.bySemanticsLabel('Able to recover after difficulty'),
          findsNothing,
        );
        await tester.tap(find.text('Tap to flip'));
        await tester.pumpAndSettle();
        expect(find.text('Able to recover after difficulty'), findsOneWidget);
        expect(tester.getSize(find.byType(FlashcardView)), size);
      }
      expect(tester.state(find.byType(FlashcardView)), same(state));
      expect(reveals, 1);
      expect(builds, 2);
      expect(replays, 2);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('long revealed content fits 320px at large text without motion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FlashcardView(
            word: 'uncharacteristically',
            definition: List.filled(
              12,
              'A longer contextual definition.',
            ).join(' '),
            revealed: true,
            onReveal: null,
          ),
        ),
        largeText: true,
      ),
    );
    expect(find.text('uncharacteristically'), findsOneWidget);
    expect(find.byKey(const Key('vocabRevealedMeaning')), findsNothing);
    await tester.tap(find.byKey(const Key('vocabReveal')));
    await tester.pump();
    expect(find.byKey(const Key('vocabRevealedMeaning')), findsOneWidget);
    final back = find.byKey(const PageStorageKey('vocabFlashcardBack'));
    final scroll = find.descendant(of: back, matching: find.byType(Scrollable));
    expect(
      tester.state<ScrollableState>(scroll).position.maxScrollExtent,
      greaterThan(0),
    );
    expect(find.text('Tap to flip').hitTestable(), findsOneWidget);
    await tester.drag(scroll, const Offset(0, -200));
    await tester.pump();
    expect(find.text('Tap to flip').hitTestable(), findsOneWidget);
    final animation =
        tester
                .widget<AnimatedBuilder>(
                  find
                      .descendant(
                        of: find.byType(FlashcardView),
                        matching: find.byType(AnimatedBuilder),
                      )
                      .first,
                )
                .animation
            as AnimationController;
    expect(animation.isAnimating, isFalse);
    expect(animation.value, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('card identity changes reset an unfinished flip to front', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        FlashcardView(
          key: const ValueKey((1, 0)),
          word: 'first',
          definition: 'old meaning',
          revealed: false,
          onReveal: () {},
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('vocabReveal')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    expect(find.text('old meaning'), findsOneWidget);
    await tester.pumpWidget(
      _app(
        FlashcardView(
          key: const ValueKey((1, 1)),
          word: 'first',
          definition: 'new meaning',
          revealed: false,
          onReveal: () {},
        ),
      ),
    );
    expect(find.text('old meaning'), findsNothing);
    expect(find.text('new meaning'), findsNothing);
    expect(
      tester
          .widget<Transform>(find.byKey(const Key('vocabFlipTransform')))
          .transform
          .isIdentity(),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('rapid reverse and reduced motion settle the requested side', (
    tester,
  ) async {
    var reveals = 0;
    Widget card() => FlashcardView(
      word: 'Routine',
      definition: 'meaning',
      revealed: false,
      onReveal: () => reveals++,
    );
    await tester.pumpWidget(_app(card()));
    await tester.tap(find.byKey(const Key('vocabReveal')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    await tester.tap(find.byKey(const Key('vocabReveal')));
    await tester.pumpAndSettle();
    expect(find.text('meaning'), findsNothing);
    await tester.tap(find.byKey(const Key('vocabReveal')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    await tester.pumpWidget(_app(card(), reducedMotion: true));
    expect(find.text('meaning'), findsOneWidget);
    expect(
      tester
          .widget<Transform>(find.byKey(const Key('vocabFlipTransform')))
          .transform
          .isIdentity(),
      isTrue,
    );
    await tester.tap(find.byKey(const Key('vocabReveal')));
    await tester.pump();
    expect(find.text('meaning'), findsNothing);
    expect(reveals, 1);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 360.0, 390.0, 430.0]) {
    testWidgets('flip layout $width at large text fits both faces', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        _app(
          RepaintBoundary(
            key: boundary,
            child: FlashcardView(
              word: 'Routine',
              showImage: false,
              ipa: '/ru:ti:n/',
              definition: 'A regular pattern of daily activities.',
              revealed: false,
              onReveal: () {},
              audioActions: [
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.volume_up_outlined),
                  label: const Text('US'),
                ),
              ],
              contextContent: const [
                Text('My morning routine includes coffee and reading.'),
                SizedBox(height: 12),
                Text('daily routine'),
                Text('morning routine'),
              ],
            ),
          ),
          largeText: true,
          reducedMotion: false,
          dark: width == 430,
        ),
      );
      await tester.pumpAndSettle();
      await captureNavigation(tester, boundary, '${width.toInt()}-front');
      final bounds = tester.getRect(find.byType(FlashcardView));
      await tester.tap(find.byKey(const Key('vocabReveal')));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(FlashcardView)), bounds);
      await captureNavigation(tester, boundary, '${width.toInt()}-back');
      for (final element
          in find
              .descendant(
                of: find.byType(FlashcardView),
                matching: find.byType(RichText),
              )
              .evaluate()) {
        final paragraph = element.renderObject! as RenderParagraph;
        expect(paragraph.didExceedMaxLines, isFalse);
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(rect.left, greaterThanOrEqualTo(bounds.left));
        expect(rect.right, lessThanOrEqualTo(bounds.right));
      }
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _app(
  Widget child, {
  bool largeText = false,
  bool? reducedMotion,
  bool dark = false,
}) => MaterialApp(
  theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(largeText ? 1.6 : 1),
          disableAnimations: reducedMotion ?? largeText,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: child,
        ),
      ),
    ),
  ),
);
