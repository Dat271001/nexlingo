import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

void main() {
  for (final tonal in [false, true]) {
    testWidgets(
      'navigation row tonal=$tonal preserves label, target and callback',
      (tester) async {
        tester.view.physicalSize = const Size(320, 780);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var taps = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
              child: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: NexLingoNavigationRow(
                    icon: Icons.settings_outlined,
                    title: 'Account settings',
                    subtitle: 'Language and appearance',
                    tonalIcon: tonal,
                    onTap: () => taps++,
                  ),
                ),
              ),
            ),
          ),
        );
        final tile = tester.widget<ListTile>(find.byType(ListTile));
        final leading = tile.leading! as ExcludeSemantics;
        expect(leading.child, tonal ? isA<Container>() : isA<Icon>());
        expect(
          tester.getSize(find.byType(ListTile)).height,
          greaterThanOrEqualTo(56),
        );
        expect(find.text('Language and appearance'), findsOneWidget);
        await tester.tap(find.byType(ListTile));
        expect(taps, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
