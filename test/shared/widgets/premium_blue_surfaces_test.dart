import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../app/router/navigation_capture.dart';

void main() {
  testWidgets('opaque card levels and explicit branded header follow theme', (
    tester,
  ) async {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      for (final branded in [false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: NexLingoLayeredContent(
                brandedHeader: branded,
                header: const Text('Header'),
                child: Column(
                  children: [
                    for (final level in NexLingoCardLevel.values)
                      NexLingoCard(level: level, child: Text(level.name)),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final header = tester.widget<ColoredBox>(
          find
              .descendant(
                of: find.byType(NexLingoLayeredContent),
                matching: find.byType(ColoredBox),
              )
              .first,
        );
        expect(
          header.color,
          branded
              ? theme.extension<AppColorScheme>()!.primarySubtle
              : theme.colorScheme.surface,
        );
        for (final level in NexLingoCardLevel.values) {
          final card = find.byWidgetPredicate(
            (w) => w is NexLingoCard && w.level == level,
          );
          final material = tester.widget<Material>(
            find.descendant(of: card, matching: find.byType(Material)),
          );
          expect(material.color, theme.colorScheme.surface);
          expect(material.color!.a, 1);
          expect(material.elevation, level.index.toDouble());
          final shape = material.shape! as RoundedRectangleBorder;
          expect(shape.side.color, theme.colorScheme.outlineVariant);
          expect(shape.side.width, 1);
          expect(
            shape.borderRadius,
            BorderRadius.circular(
              level == NexLingoCardLevel.featured ? 20 : 16,
            ),
          );
        }
      }
    }
  });

  testWidgets('skeleton pauses below another route and resumes on return', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    final captureKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        navigatorKey: navigator,
        home: RepaintBoundary(
          key: captureKey,
          child: const Scaffold(
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: NexLingoSkeleton(label: 'Loading vocabulary'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await captureNavigation(tester, captureKey, 'skeleton-initial');
    unawaited(
      navigator.currentState!.push<void>(
        MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Detail'))),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    navigator.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 360.0, 390.0, 430.0, 720.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('layered surface grows at $width/$scale without hiding actions', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var taps = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: scale == 1 ? AppTheme.light() : AppTheme.dark(),
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: Scaffold(
                body: SafeArea(
                  child: SingleChildScrollView(
                    child: NexLingoLayeredContent(
                      header: const Text(
                        'Learning progress with a long localized heading and summary',
                        key: Key('header'),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ListTile(
                            title: const Text('Existing list action'),
                            onTap: () => taps++,
                          ),
                          for (var i = 0; i < 12; i++)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Text(
                                'Existing learning content remains readable and can wrap.',
                              ),
                            ),
                          FilledButton(
                            onPressed: () => taps++,
                            child: const Text('Continue learning'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byType(FilledButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(FilledButton));
        expect(taps, 1);
        expect(
          tester.getSize(find.byType(FilledButton)).height,
          greaterThanOrEqualTo(48),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets(
    'one skeleton region pauses for reduced motion, hidden and background',
    (tester) async {
      Future<void> mount({bool reduced = false, bool visible = true}) =>
          tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              home: MediaQuery(
                data: MediaQueryData(disableAnimations: reduced),
                child: TickerMode(
                  enabled: visible,
                  child: const Scaffold(
                    body: NexLingoSkeleton(label: 'Loading vocabulary'),
                  ),
                ),
              ),
            ),
          );
      Color sample() =>
          (tester
                      .widget<DecoratedBox>(
                        find.descendant(
                          of: find.byType(SkeletonBox).first,
                          matching: find.byType(DecoratedBox),
                        ),
                      )
                      .decoration
                  as BoxDecoration)
              .color!;
      await mount();
      await tester.pump();
      final initial = sample();
      await tester.pump(const Duration(milliseconds: 600));
      expect(sample(), isNot(initial));
      await mount(reduced: true);
      final reduced = sample();
      await tester.pump(const Duration(seconds: 2));
      expect(sample(), reduced);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await mount(visible: false);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await mount();
      await tester.pump(const Duration(milliseconds: 100));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      final paused = sample();
      await tester.pump(const Duration(seconds: 2));
      expect(sample(), paused);
      expect(tester.binding.hasScheduledFrame, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(sample(), isNot(paused));
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    },
  );
}
