import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/flashcard_view.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('reveal is explicit and preserves the word and audio action', (
    tester,
  ) async {
    var revealed = false;
    var replays = 0;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => FlashcardView(
            word: 'resilient',
            definition: 'Able to recover after difficulty',
            revealed: revealed,
            onReveal: () => setState(() => revealed = true),
            audioActions: <Widget>[
              IconButton(
                tooltip: context.l10n.playReference,
                onPressed: () => replays++,
                icon: const Icon(Icons.volume_up_outlined),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('resilient'), findsOneWidget);
    expect(find.text('Able to recover after difficulty'), findsNothing);
    await tester.tap(find.byIcon(Icons.volume_up_outlined));
    expect(replays, 1);
    expect(revealed, isFalse);
    await tester.tap(find.byKey(const Key('vocabReveal')));
    await tester.pumpAndSettle();
    expect(revealed, isTrue);
    expect(find.text('Able to recover after difficulty'), findsOneWidget);
    expect(find.text('resilient'), findsOneWidget);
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
    expect(tester.takeException(), isNull);
  });
}

Widget _app(Widget child, {bool largeText = false}) => MaterialApp(
  theme: AppTheme.light(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(largeText ? 1.6 : 1),
          disableAnimations: largeText,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: child,
        ),
      ),
    ),
  ),
);
