import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/mascot/src/mascot_controller.dart';
import 'package:rive/rive.dart' as rive;

class _Bundle extends CachingAssetBundle {
  _Bundle(this.loadMascot);
  final Future<ByteData> Function() loadMascot;
  int loads = 0;
  @override
  Future<ByteData> load(String key) {
    if (key.endsWith('.riv')) {
      loads++;
      return loadMascot();
    }
    return rootBundle.load(key);
  }
}

class _PaintCounter extends CustomPainter {
  int paints = 0;
  @override
  void paint(Canvas canvas, Size size) => paints++;
  @override
  bool shouldRepaint(_PaintCounter oldDelegate) => false;
}

Widget _host({
  NexLingoMascotState state = NexLingoMascotState.idle,
  bool animate = true,
  bool reduced = false,
  bool ticker = true,
  VoidCallback? ready,
  AssetBundle? bundle,
  GlobalKey? boundary,
  String? label,
  int? reactionId,
}) => MaterialApp(
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: TickerMode(
        enabled: ticker,
        child: DefaultAssetBundle(
          bundle: bundle ?? rootBundle,
          child: Center(
            child: RepaintBoundary(
              key: boundary,
              child: NexLingoMascot(
                state: state,
                size: 240,
                animate: animate,
                semanticLabel: label,
                onReady: ready,
                reactionId: reactionId,
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<void> _loaded(WidgetTester tester) async {
  for (
    var i = 0;
    i < 100 && find.byType(rive.RiveArtboardWidget).evaluate().isEmpty;
    i++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  expect(
    find.byType(rive.RiveArtboardWidget),
    findsOneWidget,
    reason:
        'The real vector runtime must load, not silently pass on PNG fallback.',
  );
}

MascotController _controller(WidgetTester t) =>
    t
            .widget<rive.RiveArtboardWidget>(
              find.byType(rive.RiveArtboardWidget),
            )
            .painter
        as MascotController;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('facial expressions differ and interrupted poses reset', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await _loaded(tester);
    final c = _controller(tester);
    final leftEye = c.artboard.component('LeftEye')!;
    final rightEye = c.artboard.component('RightEye')!;
    final brow = c.artboard.component('LeftBrow')!;
    final mouth = c.artboard.component('Mouth')!;
    final hand = c.artboard.component('RightHand')!;
    final faces = <String>{};
    for (final mode in [
      NexLingoMascotState.greeting,
      NexLingoMascotState.success,
      NexLingoMascotState.celebrating,
      NexLingoMascotState.encouraging,
    ]) {
      c.show(mode);
      for (var i = 0; i < 25; i++) {
        c.advance(1 / 60);
      }
      expect(brow.y, lessThan(-71));
      expect(mouth.scaleX, greaterThan(1.04));
      if (mode == NexLingoMascotState.success) {
        expect(rightEye.scaleY, lessThan(leftEye.scaleY - .3));
      }
      faces.add(
        '${leftEye.scaleY.toStringAsFixed(2)}:${mouth.scaleY.toStringAsFixed(2)}',
      );
      c.show(NexLingoMascotState.idle);
      for (var i = 0; i < 20; i++) {
        c.advance(1 / 60);
      }
      expect(brow.y, closeTo(-70, .001));
      expect(mouth.scaleX, closeTo(1, .001));
      expect(hand.rotation, closeTo(0, .001));
    }
    expect(faces.length, 4);
    leftEye.dispose();
    rightEye.dispose();
    brow.dispose();
    mouth.dispose();
    hand.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'new reaction replays expression without reloading or replay on rebuild',
    (tester) async {
      final bundle = _Bundle(
        () => rootBundle.load('assets/rive/nexlingo_mascot.riv'),
      );
      Widget host(int id, {bool ticker = true}) => _host(
        state: NexLingoMascotState.celebrating,
        reactionId: id,
        bundle: bundle,
        ticker: ticker,
      );
      await tester.pumpWidget(host(1));
      await _loaded(tester);
      final c = _controller(tester);
      final arm = c.artboard.component('RightArm')!;
      for (var i = 0; i < 150; i++) {
        c.advance(1 / 60);
      }
      expect(arm.rotation, closeTo(0, .001));
      await tester.pumpWidget(host(1));
      for (var i = 0; i < 20; i++) {
        c.advance(1 / 60);
      }
      expect(arm.rotation, closeTo(0, .001));
      await tester.pumpWidget(host(2));
      for (var i = 0; i < 20; i++) {
        c.advance(1 / 60);
      }
      expect(arm.rotation.abs(), greaterThan(.02));
      expect(_controller(tester), same(c));
      expect(bundle.loads, 1);
      for (var i = 0; i < 150; i++) {
        c.advance(1 / 60);
      }
      expect(arm.rotation, closeTo(0, .001));
      await tester.pumpWidget(host(3, ticker: false));
      expect(c.active, false);
      await tester.pumpWidget(host(3));
      for (var i = 0; i < 20; i++) {
        c.advance(1 / 60);
      }
      expect(arm.rotation, closeTo(0, .001));
      expect(bundle.loads, 1);
      arm.dispose();
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final missing in ['NexLingoMascot', 'MascotStateMachine', 'mode']) {
    testWidgets('missing $missing falls back after valid file import', (
      tester,
    ) async {
      final bundle = _Bundle(() async {
        final original = await rootBundle.load(
          'assets/rive/nexlingo_mascot.riv',
        );
        final bytes = original.buffer.asUint8List().toList();
        final needle = missing.codeUnits;
        final index = List.generate(bytes.length - needle.length, (i) => i)
            .firstWhere(
              (i) => List.generate(
                needle.length,
                (j) => bytes[i + j] == needle[j],
              ).every((b) => b),
            );
        bytes[index] = 88;
        final data = ByteData(bytes.length);
        for (var i = 0; i < bytes.length; i++) {
          data.setUint8(i, bytes[i]);
        }
        return data;
      });
      await tester.pumpWidget(_host(bundle: bundle));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(rive.RiveArtboardWidget), findsNothing);
      expect(find.byType(Image), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'each state moves its intended vector part and rapid changes remain valid',
    (tester) async {
      await tester.pumpWidget(_host());
      await _loaded(tester);
      final c = _controller(tester);
      final eye = c.artboard.component('LeftEye')!;
      final mouth = c.artboard.component('Mouth')!;
      final core = c.artboard.component('ChestCore')!;
      final head = c.artboard.component('Head')!;
      c.show(NexLingoMascotState.thinking);
      for (var i = 0; i < 40; i++) {
        c.advance(1 / 60);
      }
      expect(eye.x, greaterThan(-64));
      c.show(NexLingoMascotState.listening);
      for (var i = 0; i < 25; i++) {
        c.advance(1 / 60);
      }
      expect(core.scaleX, greaterThan(1.02));
      c.show(NexLingoMascotState.speaking);
      for (var i = 0; i < 35; i++) {
        c.advance(1 / 60);
      }
      expect(mouth.scaleY, lessThan(.9));
      c.show(NexLingoMascotState.encouraging);
      for (var i = 0; i < 40; i++) {
        c.advance(1 / 60);
      }
      expect(head.rotation.abs(), greaterThan(.02));
      for (var i = 0; i < 100; i++) {
        c.show(NexLingoMascotState.values[i % 8]);
        c.advance(1 / 60);
      }
      expect(head.rotation.isFinite, isTrue);
      expect(tester.takeException(), isNull);
      eye.dispose();
      mouth.dispose();
      core.dispose();
      head.dispose();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'repaint isolation prevents static parent repaint each animation frame',
    (tester) async {
      final counts = <int>[];
      for (final isolated in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        final counter = _PaintCounter();
        final raw = await tester.runAsync(
          () => MascotController.load(rootBundle),
        );
        raw!.active = true;
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: CustomPaint(
                painter: counter,
                child: isolated
                    ? const NexLingoMascot()
                    : SizedBox.square(
                        dimension: 180,
                        child: rive.RiveArtboardWidget(
                          artboard: raw.artboard,
                          painter: raw,
                        ),
                      ),
              ),
            ),
          ),
        );
        await _loaded(tester);
        final before = counter.paints;
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        counts.add(counter.paints - before);
        await tester.pumpWidget(const SizedBox());
        raw.dispose();
      }
      // Keep the result explicit: this is paint work, not physical frame timing.
      expect(counts[0], greaterThan(20));
      expect(counts[1], lessThan(2));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('one-shot timelines settle and unchanged mode cannot retrigger', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await _loaded(tester);
    final c = _controller(tester);
    final arm = c.artboard.component('RightArm')!;
    final root = c.artboard.component('Root')!;
    for (final state in [
      NexLingoMascotState.greeting,
      NexLingoMascotState.success,
      NexLingoMascotState.celebrating,
    ]) {
      c.show(NexLingoMascotState.idle);
      for (var i = 0; i < 20; i++) {
        c.advance(1 / 60);
      }
      c.show(state);
      for (var i = 0; i < 20; i++) {
        c.advance(1 / 60);
      }
      expect(root.y, lessThan(279));
      if (state != NexLingoMascotState.success) {
        expect(arm.rotation.abs(), greaterThan(.01));
      }
      for (var i = 0; i < 400; i++) {
        c.advance(1 / 60);
      }
      expect(arm.rotation.abs(), lessThan(.001));
      c.show(state);
      for (var i = 0; i < 100; i++) {
        c.advance(1 / 60);
      }
      expect(arm.rotation.abs(), lessThan(.001));
      expect(root.y, inInclusiveRange(275.9, 279.1));
    }
    arm.dispose();
    root.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'real binary loads, every enum executes, unrelated rebuild retains artboard',
    (tester) async {
      var ready = 0;
      final bundle = _Bundle(
        () => rootBundle.load('assets/rive/nexlingo_mascot.riv'),
      );
      final boundary = GlobalKey();
      await tester.pumpWidget(
        _host(bundle: bundle, ready: () => ready++, boundary: boundary),
      );
      await _loaded(tester);
      final controller = _controller(tester);
      expect(controller.artboard.name, 'NexLingoMascot');
      final machine = controller.artboard.stateMachine('MascotStateMachine')!;
      // ignore: deprecated_member_use
      final input = machine.number('mode')!;
      expect(input.name, 'mode');
      input.dispose();
      machine.dispose();
      for (final state in NexLingoMascotState.values) {
        await tester.pumpWidget(
          _host(
            state: state,
            bundle: bundle,
            ready: () => ready++,
            boundary: boundary,
          ),
        );
        for (var frame = 0; frame < 20; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(_controller(tester), same(controller));
        expect(tester.takeException(), isNull);
        await tester.runAsync(() async {
          final image =
              await (boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage(pixelRatio: 2);
          final rgba = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          for (var x = 0; x < image.width; x++) {
            expect(
              rgba.getUint8(x * 4 + 3),
              0,
              reason: '${state.name}: top edge clips animation',
            );
            expect(
              rgba.getUint8(((image.height - 1) * image.width + x) * 4 + 3),
              0,
              reason: '${state.name}: bottom edge clips animation',
            );
          }
          if (const bool.fromEnvironment('MASCOT_CAPTURE')) {
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final dir = Directory('artifacts/ui-review/rive-mascot/rendered')
              ..createSync(recursive: true);
            File(
              '${dir.path}/${state.name}.png',
            ).writeAsBytesSync(bytes!.buffer.asUint8List());
          }
          image.dispose();
        });
      }
      expect(bundle.loads, 1);
      expect(ready, 1);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'pause for TickerMode, background, hidden route; resume same instance',
    (tester) async {
      await tester.pumpWidget(_host());
      await _loaded(tester);
      final c = _controller(tester);
      expect(c.active, isTrue);
      await tester.pumpWidget(_host(ticker: false));
      expect(c.active, isFalse);
      expect(c.advance(10), isFalse);
      await tester.pumpWidget(_host());
      expect(c.active, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(c.active, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(c.active, isTrue);
      final nav = Navigator.of(tester.element(find.byType(NexLingoMascot)));
      unawaited(
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Other')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(c.active, isFalse);
      nav.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(c.active, isTrue);
      expect(_controller(tester), same(c));
      await tester.pumpWidget(const SizedBox());
      expect(c.active, isFalse);
    },
  );

  for (final disabled in ['animate', 'accessibility']) {
    testWidgets('$disabled uses stable exact PNG without initializing Rive', (
      tester,
    ) async {
      final bundle = _Bundle(() => throw StateError('Must not load'));
      await tester.pumpWidget(
        _host(
          bundle: bundle,
          animate: disabled != 'animate',
          reduced: disabled == 'accessibility',
          label: 'NexLingo',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(rive.RiveArtboardWidget), findsNothing);
      final image = tester.widget<Image>(find.byType(Image));
      expect(
        ((image.image as ResizeImage).imageProvider as AssetImage).assetName,
        'assets/rive/image.png',
      );
      expect(tester.getSize(find.byType(NexLingoMascot)), const Size(240, 240));
      expect(bundle.loads, 0);
      expect(find.bySemanticsLabel('NexLingo'), findsOneWidget);
    });
  }

  testWidgets(
    'invalid asset keeps fallback dimensions and never signals readiness',
    (tester) async {
      var ready = 0;
      final bundle = _Bundle(() async => ByteData(5));
      await tester.pumpWidget(_host(bundle: bundle, ready: () => ready++));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);
      expect(tester.getSize(find.byType(NexLingoMascot)), const Size(240, 240));
      expect(ready, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'late native load after dispose does not signal ready or leak ticker',
    (tester) async {
      final pending = Completer<ByteData>();
      var ready = 0;
      await tester.pumpWidget(
        _host(bundle: _Bundle(() => pending.future), ready: () => ready++),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        pending.complete(
          await rootBundle.load('assets/rive/nexlingo_mascot.riv'),
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(ready, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
