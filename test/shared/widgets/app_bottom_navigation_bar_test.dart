import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';

import '../../app/router/navigation_capture.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets(
    'iOS tabs center within a compact pill and preserve its bottom position',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: MediaQuery(
            data: const MediaQueryData(padding: EdgeInsets.only(bottom: 34)),
            child: Scaffold(
              bottomNavigationBar: AppBottomNavigationBar(
                items: const [
                  AppBottomNavigationItem(label: 'Home', icon: Icons.home),
                  AppBottomNavigationItem(label: 'Profile', icon: Icons.person),
                ],
                selectedIndex: 0,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      final bottom = tester.getRect(find.byType(Scaffold)).bottom;
      final surface = tester.getRect(
        find.byKey(const Key('appShellNavSurface')),
      );
      expect(surface.bottom, bottom - 26);
      expect(surface.height, 56);
      for (var index = 0; index < 2; index++) {
        final item = tester.getRect(find.byKey(Key('appShellNavItem-$index')));
        expect(item.height, greaterThanOrEqualTo(48));
        expect(item.center.dy, closeTo(surface.center.dy, .01));
      }
      expect(
        tester.getCenter(find.byKey(const Key('appShellNavIndicator'))).dy,
        closeTo(surface.center.dy, .01),
      );
      expect(
        tester.getBottomLeft(find.text('Home')).dy,
        lessThanOrEqualTo(bottom - 34),
      );
    },
  );
  for (final direction in TextDirection.values) {
    testWidgets('one indicator glides and retargets, $direction', (
      tester,
    ) async {
      late StateSetter update;
      var selected = 3;
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: navigationCaptureTheme(AppTheme.light()),
          home: Directionality(
            textDirection: direction,
            child: RepaintBoundary(
              key: boundary,
              child: StatefulBuilder(
                builder: (context, setState) {
                  update = setState;
                  return Scaffold(
                    bottomNavigationBar: AppBottomNavigationBar(
                      selectedIndex: selected,
                      onSelected: (index) => setState(() => selected = index),
                      items: const [
                        AppBottomNavigationItem(
                          label: 'Home',
                          icon: Icons.home_outlined,
                          selectedIcon: Icons.home_rounded,
                        ),
                        AppBottomNavigationItem(
                          label: 'Roadmap',
                          icon: Icons.explore_outlined,
                          selectedIcon: Icons.explore_rounded,
                        ),
                        AppBottomNavigationItem(
                          label: 'Practice',
                          icon: Icons.school_outlined,
                          selectedIcon: Icons.school_rounded,
                        ),
                        AppBottomNavigationItem(
                          label: 'Progress',
                          icon: Icons.insert_chart_outlined_rounded,
                          selectedIcon: Icons.insert_chart_rounded,
                        ),
                        AppBottomNavigationItem(
                          label: 'Profile',
                          icon: Icons.person_outline,
                          selectedIcon: Icons.person_rounded,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final indicator = find.byKey(const Key('appShellNavIndicator'));
      double position() => tester.getCenter(indicator).dx;
      final origin = position();
      final home = tester
          .getCenter(find.byKey(const Key('appShellNavItem-0')))
          .dx;
      update(() => selected = 0);
      await tester.pump();
      expect(position(), closeTo(origin, .01));
      await tester.pump(const Duration(milliseconds: 80));
      final midway = position();
      expect((midway - home).abs(), lessThan((origin - home).abs()));
      expect(midway, isNot(closeTo(home, .01)));
      await captureNavigation(
        tester,
        boundary,
        'indicator-mid-slide-${direction.name}',
      );
      update(() => selected = 4);
      await tester.pump();
      expect(position(), closeTo(midway, .01));
      await tester.pump(const Duration(milliseconds: 60));
      final interrupted = position();
      update(() => selected = 2);
      await tester.pump();
      expect(position(), closeTo(interrupted, .01));
      await tester.pumpAndSettle();
      expect(indicator, findsOneWidget);
      expect(
        position(),
        closeTo(
          tester.getCenter(find.byKey(const Key('appShellNavItem-2'))).dx,
          .01,
        ),
      );
      expect(tester.widget<Icon>(find.byIcon(Icons.school_rounded)).size, 20);
      expect(tester.takeException(), isNull);
    });
  }
  for (final dark in [false, true]) {
    testWidgets(
      'held tab preserves selected capsule without grey ink, dark=$dark',
      (tester) async {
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
            matching: find.byType(AnimatedAlign),
          ),
          findsOneWidget,
        );
        final capsule = tester.widget<DecoratedBox>(
          find.byKey(const Key('appShellNavIndicator')),
        );
        expect(
          (capsule.decoration as BoxDecoration).color,
          (dark ? AppTheme.dark() : AppTheme.light())
              .colorScheme
              .primaryContainer,
        );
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
      },
    );
  }

  for (final (width, scale, dark, language) in [
    (320.0, 1.0, false, 'vi'),
    (320.0, 2.0, false, 'vi'),
    (390.0, 1.0, false, 'vi'),
    (390.0, 1.0, true, 'en'),
    (844.0, 2.0, true, 'en'),
  ]) {
    testWidgets(
      'floating tabs fit and leave transparent margins $width/$scale/$dark',
      (tester) async {
        tester.view.physicalSize = Size(width, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        var selected = 0;
        const background = Color(0xffd8e9df);
        final theme = dark ? AppTheme.dark() : AppTheme.light();
        await tester.pumpWidget(
          MaterialApp(
            theme: navigationCaptureTheme(theme),
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 568),
                textScaler: TextScaler.linear(scale),
                padding: const EdgeInsets.only(bottom: 34),
                disableAnimations: true,
              ),
              child: RepaintBoundary(
                key: boundary,
                child: StatefulBuilder(
                  builder: (context, setState) {
                    final l = AppLocalizations.of(context);
                    return Scaffold(
                      extendBody: true,
                      body: const ColoredBox(
                        color: background,
                        child: SizedBox.expand(),
                      ),
                      bottomNavigationBar: AppBottomNavigationBar(
                        items: [
                          AppBottomNavigationItem(
                            label: l.homeTab,
                            icon: Icons.home_outlined,
                            selectedIcon: Icons.home_rounded,
                          ),
                          AppBottomNavigationItem(
                            label: l.roadmapTab,
                            icon: Icons.explore_outlined,
                            selectedIcon: Icons.explore_rounded,
                          ),
                          AppBottomNavigationItem(
                            label: l.practiceTab,
                            icon: Icons.school_outlined,
                            selectedIcon: Icons.school_rounded,
                          ),
                          AppBottomNavigationItem(
                            label: l.progressTab,
                            icon: Icons.insert_chart_outlined_rounded,
                            selectedIcon: Icons.insert_chart_rounded,
                          ),
                          AppBottomNavigationItem(
                            label: l.profileNavigationTab,
                            icon: Icons.person_outline,
                            selectedIcon: Icons.person_rounded,
                          ),
                        ],
                        selectedIndex: selected,
                        onSelected: (index) => setState(() => selected = index),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final rect = tester.getRect(
          find.byKey(const Key('appShellNavSurface')),
        );
        expect(rect.left, greaterThanOrEqualTo(12));
        expect(rect.right, lessThanOrEqualTo(width - 12));
        expect(rect.bottom, lessThanOrEqualTo(568 - 34));
        final surface = tester.widget<Material>(
          find.byKey(const Key('appShellNavSurface')),
        );
        final shape = surface.shape! as RoundedRectangleBorder;
        expect(surface.elevation, 9);
        expect(
          shape.borderRadius.resolve(TextDirection.ltr).topLeft.x,
          greaterThanOrEqualTo(rect.height / 2),
        );
        for (var index = 0; index < 5; index++) {
          final item = find.byKey(Key('appShellNavItem-$index'));
          final bounds = tester.getRect(item);
          expect(bounds.width, greaterThanOrEqualTo(48));
          expect(bounds.height, greaterThanOrEqualTo(48));
          final icon = tester.getRect(
            find.descendant(of: item, matching: find.byType(Icon)),
          );
          final label = tester.getRect(
            find.descendant(of: item, matching: find.byType(Text)),
          );
          expect(label.left, greaterThanOrEqualTo(bounds.left));
          expect(label.right, lessThanOrEqualTo(bounds.right));
          expect(label.bottom, lessThanOrEqualTo(bounds.bottom));
          expect(label.top - icon.bottom, closeTo(2, .01));
        }
        final pixels = await _pixels(tester, boundary);
        final bottomCorner = ((568 - 1) * width.toInt()) * 4;
        expect(pixels.sublist(bottomCorner, bottomCorner + 4), [
          216,
          233,
          223,
          255,
        ]);
        await tester.tap(find.byKey(const Key('appShellNavItem-2')));
        await tester.pumpAndSettle();
        expect(selected, 2);
        expect(find.byIcon(Icons.school_rounded), findsOneWidget);
        expect(find.byIcon(Icons.home_outlined), findsOneWidget);
        final active = tester.widget<AnimatedAlign>(
          find.byKey(const Key('appShellNavIndicatorMotion')),
        );
        expect(active.duration, Duration.zero);
        expect(
          (tester
                      .widget<DecoratedBox>(
                        find.byKey(const Key('appShellNavIndicator')),
                      )
                      .decoration
                  as BoxDecoration)
              .color,
          theme.colorScheme.primaryContainer,
        );
        expect(
          tester.getRect(find.byKey(const Key('appShellNavSurface'))),
          rect,
        );
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'floating-nav-$width-$scale-$language-$dark',
        );
      },
    );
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
