import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/home/presentation/seasonal/seasonal_ambience.dart';

SeasonalAmbiencePainter? _painter(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(SeasonalAmbience),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter
        as SeasonalAmbiencePainter?;

void main() {
  testWidgets('no visible glass keeps the ticker stopped', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            height: 320,
            child: SeasonalAmbience(
              season: HomeSeason.winter,
              region: Rect.fromLTWH(0, 0, 20, 20),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final phase = _painter(tester)!.phase as AnimationController;
    expect(phase.isAnimating, isFalse);
    expect(tester.binding.transientCallbackCount, 0);
    expect(
      tester.getSize(
        find.descendant(
          of: find.byType(SeasonalAmbience),
          matching: find.byType(CustomPaint),
        ),
      ),
      Size.zero,
    );
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'ambience ticks only while visible, current, active and enabled',
    (tester) async {
      final scroll = ScrollController();
      final navigator = GlobalKey<NavigatorState>();
      final enabled = ValueNotifier(true);
      final reduced = ValueNotifier(false);
      addTearDown(scroll.dispose);
      addTearDown(enabled.dispose);
      addTearDown(reduced.dispose);
      var builds = 0;
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          home: Scaffold(
            body: ValueListenableBuilder(
              valueListenable: reduced,
              builder: (context, reduce, _) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: reduce),
                child: ValueListenableBuilder(
                  valueListenable: enabled,
                  builder: (_, active, _) {
                    builds++;
                    return TickerMode(
                      enabled: active,
                      child: SingleChildScrollView(
                        controller: scroll,
                        child: const Column(
                          children: [
                            SizedBox(
                              width: 390,
                              height: 320,
                              child: SeasonalAmbience(
                                season: HomeSeason.winter,
                                region: Rect.fromLTRB(0, 64, 390, 180),
                              ),
                            ),
                            SizedBox(height: 1200),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final phase = _painter(tester)!.phase;
      final buildCount = builds;
      final initial = phase.value;
      await tester.pump(const Duration(milliseconds: 500));
      expect(phase.value, greaterThan(initial));
      expect(
        builds,
        buildCount,
        reason: 'ticks only repaint the isolated painter',
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      var stopped = phase.value;
      await tester.pump(const Duration(seconds: 2));
      expect(phase.value, stopped);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(phase.value, greaterThan(stopped));

      scroll.jumpTo(600);
      stopped = phase.value;
      await tester.pump(const Duration(seconds: 2));
      expect(phase.value, stopped);
      scroll.jumpTo(0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(phase.value, greaterThan(stopped));

      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Other route')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      stopped = phase.value;
      await tester.pump(const Duration(seconds: 2));
      expect(phase.value, stopped);
      navigator.currentState!.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 500));
      expect(phase.value, greaterThan(stopped));

      enabled.value = false;
      await tester.pump();
      expect(_painter(tester), isNull);
      stopped = phase.value;
      await tester.pump(const Duration(seconds: 2));
      expect(phase.value, stopped);
      enabled.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(phase.value, greaterThan(stopped));

      reduced.value = true;
      await tester.pump();
      expect(_painter(tester), isNull);
      stopped = phase.value;
      await tester.pump(const Duration(seconds: 2));
      expect(phase.value, stopped);
      reduced.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      tester.binding.handleMemoryPressure();
      await tester.pump();
      expect(_painter(tester), isNull);
      stopped = phase.value;
      await tester.pump(const Duration(seconds: 2));
      expect(phase.value, stopped);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  for (final season in HomeSeason.values) {
    for (final size in [
      const Size(390, 320),
      const Size(720, 360),
      const Size(320, 500),
      const Size(1024, 320),
    ]) {
      testWidgets('${season.name} moves only inside outdoor glass at $size', (
        tester,
      ) async {
        final region = size.width == 1024
            ? Rect.fromLTRB(0, 68, size.width, 164)
            : Rect.fromLTRB(
                0,
                size.height * .23,
                size.width,
                size.height * .65,
              );
        final scale = math.max(size.width / 1536, size.height / 1024);
        final dx = size.width - 1536 * scale;
        final phases = <List<int>>[];
        for (final phase in [.1, .4]) {
          final recorder = ui.PictureRecorder();
          SeasonalAmbiencePainter(
            season: season,
            region: region,
            phase: AlwaysStoppedAnimation(phase),
          ).paint(Canvas(recorder), size);
          final picture = recorder.endRecording();
          final pixels = await tester.runAsync(() async {
            final image = await picture.toImage(
              size.width.toInt(),
              size.height.toInt(),
            );
            final data = await image.toByteData();
            image.dispose();
            return data!.buffer.asUint8List();
          });
          picture.dispose();
          final painted = <int>[];
          for (var y = 0; y < size.height.toInt(); y++) {
            for (var x = 0; x < size.width.toInt(); x++) {
              if (pixels![(y * size.width.toInt() + x) * 4 + 3] == 0) continue;
              painted.add(y * size.width.toInt() + x);
              final point = Offset(x + .5, y + .5);
              final source = Offset((point.dx - dx) / scale, point.dy / scale);
              expect(region.inflate(1).contains(point), isTrue);
              expect(
                SeasonalAmbiencePainter.glass.any(
                  (pane) => pane.inflate(1 / scale).contains(source),
                ),
                isTrue,
                reason:
                    'No ambience on frames, desk, controls or interior at $point',
              );
            }
          }
          expect(painted, isNotEmpty);
          phases.add(painted);
        }
        expect(phases[0], isNot(equals(phases[1])));
      });
    }
  }
}
