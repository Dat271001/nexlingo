import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

void main() {
  testWidgets(
    'feature surface has named tap feedback and optional real metric',
    (tester) async {
      var taps = 0;
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: NexLingoFeatureCard(
                key: const Key('feature'),
                icon: Icons.menu_book,
                title: 'Vocabulary',
                subtitle: 'Words in context',
                metric: '0 words',
                onTap: () => taps++,
              ),
            ),
          ),
        );
        expect(find.text('0 words'), findsOneWidget);
        expect(find.byType(InkWell), findsOneWidget);
        expect(
          tester.getSemantics(find.byKey(const Key('feature'))),
          matchesSemantics(
            label: 'Vocabulary\nWords in context\n0 words',
            isButton: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        await tester.tap(find.text('Vocabulary'));
        expect(taps, 1);
        final material = tester.widget<Material>(
          find.descendant(
            of: find.byKey(const Key('feature')),
            matching: find.byType(Material),
          ),
        );
        expect(material.elevation, 1);
        expect(material.clipBehavior, Clip.none);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('large text grows naturally on narrow dark surfaces', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              NexLingoFeatureCard(
                icon: Icons.mic,
                title: 'Pronunciation',
                subtitle: 'Listen to sounds and practice at your own pace.',
                onTap: () => taps++,
              ),
              NexLingoNavigationRow(
                key: const Key('row'),
                icon: Icons.settings,
                title: 'Application settings',
                subtitle: 'Language and appearance',
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('row')));
    await tester.tap(find.byKey(const Key('row')));
    expect(taps, 1);
    expect(
      tester.getSize(find.byKey(const Key('row'))).height,
      greaterThanOrEqualTo(48),
    );
    expect(tester.takeException(), isNull);
  });
}
