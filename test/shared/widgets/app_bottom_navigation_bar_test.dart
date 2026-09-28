import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('held tab has no grey ink or selected capsule, dark=$dark', (
      tester,
    ) async {
      final key = GlobalKey();
      final taps = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          home: Scaffold(
            bottomNavigationBar: RepaintBoundary(
              key: key,
              child: AppBottomNavigationBar(
                items: const [
                  AppBottomNavigationItem(
                    label: 'Home',
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home,
                  ),
                  AppBottomNavigationItem(
                    label: 'Learn',
                    icon: Icons.menu_book_outlined,
                  ),
                ],
                selectedIndex: 0,
                onSelected: taps.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBottomNavigationBar),
          matching: find.byType(AnimatedContainer),
        ),
        findsNothing,
      );
      for (final element
          in find
              .descendant(
                of: find.byKey(const Key('appShellNavItem-0')),
                matching: find.byType(DecoratedBox),
              )
              .evaluate()) {
        final decoration = (element.widget as DecoratedBox).decoration;
        if (decoration is BoxDecoration) {
          expect(decoration.color, anyOf(isNull, Colors.transparent));
        }
      }
      final before = await _pixels(tester, key);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('appShellNavItem-1'))),
      );
      await tester.pump(const Duration(milliseconds: 700));
      expect(await _pixels(tester, key), orderedEquals(before));
      expect(taps, isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, [1]);
      final ink = tester.widgetList<InkWell>(find.byType(InkWell));
      expect(ink.every((w) => w.canRequestFocus), true);
    });
  }
}

Future<Uint8List> _pixels(WidgetTester tester, GlobalKey key) async =>
    (await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        return data!.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    }))!;
