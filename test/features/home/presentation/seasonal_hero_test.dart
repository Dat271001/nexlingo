import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/home/presentation/seasonal/seasonal_ambience.dart';
import 'package:nexlingo/features/home/presentation/seasonal/seasonal_home_header.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../app/router/navigation_capture.dart';

const _summer = 'assets/images/seasons/summer.jpg';
const _winter = 'assets/images/seasons/winter.jpg';
const _spring = 'assets/images/seasons/spring.jpg';

final class _DeferredScenes extends CachingAssetBundle {
  final pending = <String, Completer<ByteData>>{};

  @override
  Future<ByteData> load(String key) => key.startsWith('assets/images/seasons/')
      ? pending.putIfAbsent(key, Completer<ByteData>.new).future
      : rootBundle.load(key);
}

Future<void> _decode(
  WidgetTester tester,
  _DeferredScenes bundle,
  String path,
) async {
  final image = tester.widget<Image>(find.byType(Image).first);
  final width = (image.image as ResizeImage).width;
  final context = tester.element(find.byType(SeasonalHomeHeader));
  await tester.runAsync(() async {
    final bytes = await rootBundle.load(path);
    bundle.pending.putIfAbsent(path, Completer<ByteData>.new).complete(bytes);
    await precacheImage(
      ResizeImage(AssetImage(path, bundle: bundle), width: width),
      context,
    );
  });
}

Future<void> _pumpHero(
  WidgetTester tester,
  _DeferredScenes bundle,
  ValueNotifier<String> scene, {
  bool reduceMotion = false,
  bool ambientEnabled = false,
  GlobalKey? capture,
  double width = 350,
  double scale = 1,
  bool dark = false,
  EdgeInsets insets = EdgeInsets.zero,
}) => tester.pumpWidget(
  MaterialApp(
    theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: DefaultAssetBundle(
      bundle: bundle,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduceMotion,
            textScaler: TextScaler.linear(scale),
            viewPadding: insets,
          ),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: ValueListenableBuilder<String>(
                  valueListenable: scene,
                  builder: (_, artwork, _) => RepaintBoundary(
                    key: capture,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SeasonalHomeHeader(
                          onPersonalize: () {},
                          onUpgrade: () {},
                          onNotifications: () {},
                          artwork: artwork,
                          ambientEnabled: ambientEnabled,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadNavigationCaptureFonts);
  for (final season in HomeSeason.values) {
    for (final (width, scale, inset) in [
      (390.0, 1.0, 24.0),
      (320.0, 2.0, 59.0),
      (720.0, 1.3, 0.0),
    ]) {
      testWidgets(
        '${season.name} is visible over decoded scrim at $width/$scale',
        (tester) async {
          final bundle = _DeferredScenes();
          final scene = ValueNotifier(
            'assets/images/seasons/${season.name}.jpg',
          );
          final capture = GlobalKey();
          addTearDown(scene.dispose);
          await _pumpHero(
            tester,
            bundle,
            scene,
            ambientEnabled: true,
            capture: capture,
            width: width,
            scale: scale,
            insets: EdgeInsets.only(top: inset),
          );
          await _decode(tester, bundle, scene.value);
          await tester.pump();
          await tester.pump();
          final painterFinder = find.descendant(
            of: find.byType(SeasonalAmbience),
            matching: find.byType(CustomPaint),
          );
          final painter =
              tester.widget<CustomPaint>(painterFinder).painter!
                  as SeasonalAmbiencePainter;
          final controller = painter.phase as AnimationController;
          expect(controller.isAnimating, isTrue);
          final bounds = tester.getRect(painterFinder);
          final header = tester.getRect(find.byType(SeasonalHomeHeader));
          expect(bounds.height, lessThanOrEqualTo(104));
          expect(bounds.height, greaterThan(0));
          expect(bounds.width, greaterThan(0));
          expect(bounds.width, lessThan(header.width));
          final frames = <Uint8List>[];
          for (final phase in [.15, .18125]) {
            controller.value = phase;
            await tester.pump();
            final boundary =
                capture.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final bytes = await tester.runAsync(() async {
              final image = await boundary.toImage();
              final data = await image.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              );
              if (const bool.fromEnvironment('HOME_CAPTURE')) {
                final png = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                const directory = String.fromEnvironment(
                  'HOME_CAPTURE_DIR',
                  defaultValue: 'artifacts/ui-review/home-final-polish',
                );
                await Directory(directory).create(recursive: true);
                await File(
                  '$directory/ambient-${season.name}-$width-$scale-$phase.png',
                ).writeAsBytes(png!.buffer.asUint8List());
              }
              image.dispose();
              return data!.buffer.asUint8List();
            });
            frames.add(bytes!);
          }
          var visibleChanges = 0;
          for (var i = 0; i < frames[0].length; i += 4) {
            final contrast = [
              for (var c = 0; c < 3; c++)
                (frames[0][i + c] - frames[1][i + c]).abs(),
            ].reduce((a, b) => a > b ? a : b);
            if (contrast < 12) continue;
            visibleChanges++;
            final pixel = i ~/ 4;
            final point =
                header.topLeft +
                Offset(
                  (pixel % width.ceil()).toDouble(),
                  (pixel ~/ width.ceil()).toDouble(),
                );
            expect(
              bounds.inflate(1).contains(point),
              isTrue,
              reason: 'No moving pixels on identity, palette or interior',
            );
            final cover = math.max(header.width / 1536, header.height / 1024);
            final local = point - header.topLeft;
            final source = Offset(
              (local.dx - header.width + 1536 * cover) / cover,
              local.dy / cover,
            );
            expect(
              SeasonalAmbiencePainter.glass.any(
                (pane) => pane.inflate(1 / cover).contains(source),
              ),
              isTrue,
              reason: 'The small repaint layer remains aligned with glass',
            );
          }
          expect(
            visibleChanges,
            greaterThan(20),
            reason:
                'Clearly measurable movement after one second, including scrim',
          );
          await _pumpHero(
            tester,
            bundle,
            scene,
            ambientEnabled: true,
            capture: capture,
            width: width,
            scale: scale,
            dark: true,
            insets: EdgeInsets.only(top: inset),
          );
          await tester.pump();
          expect(
            tester.widget<CustomPaint>(painterFinder).painter,
            isA<SeasonalAmbiencePainter>(),
          );
          await tester.pumpWidget(const SizedBox());
          await tester.pump();
          expect(tester.binding.transientCallbackCount, 0);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets('ambience follows decoded scene, never a pending replacement', (
    tester,
  ) async {
    final bundle = _DeferredScenes();
    final scene = ValueNotifier(_summer);
    addTearDown(scene.dispose);
    await _pumpHero(tester, bundle, scene, ambientEnabled: true);
    SeasonalAmbience ambience() => tester.widget(find.byType(SeasonalAmbience));
    expect(ambience().enabled, isFalse);
    await _decode(tester, bundle, _summer);
    await tester.pump();
    await tester.pump();
    expect(ambience().enabled, isTrue);
    expect(ambience().season, HomeSeason.summer);
    scene.value = _winter;
    await tester.pump();
    expect(ambience().enabled, isTrue);
    expect(ambience().season, HomeSeason.summer);
    await _decode(tester, bundle, _winter);
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(ambience().enabled, isTrue);
    expect(ambience().season, HomeSeason.winter);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'scene decode retains old image; latest request alone crossfades',
    (tester) async {
      final bundle = _DeferredScenes();
      final scene = ValueNotifier(_summer);
      addTearDown(scene.dispose);
      await _pumpHero(tester, bundle, scene);
      await _decode(tester, bundle, _summer);
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(SeasonalHomeHeader));
      final name = tester
          .widget<Text>(find.byKey(const Key('homeUserName')))
          .data;
      scene.value = _winter;
      await tester.pump();
      expect(find.byKey(const ValueKey(_summer)), findsOneWidget);
      expect(find.byKey(const ValueKey(_winter)), findsNothing);
      scene.value = _spring;
      await tester.pump();
      await _decode(tester, bundle, _winter);
      await tester.pump();
      expect(find.byKey(const ValueKey(_summer)), findsOneWidget);
      expect(find.byKey(const ValueKey(_winter)), findsNothing);
      await _decode(tester, bundle, _spring);
      await tester.pump();
      // Flush the decode completion, then build the newly selected frame.
      await tester.pump();
      expect(find.byKey(const ValueKey(_summer)), findsOneWidget);
      expect(find.byKey(const ValueKey(_spring)), findsOneWidget);
      expect(
        tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
        const Duration(milliseconds: 240),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(_summer)), findsNothing);
      expect(find.byKey(const ValueKey(_spring)), findsOneWidget);
      expect(tester.getSize(find.byType(SeasonalHomeHeader)), size);
      expect(
        tester.widget<Text>(find.byKey(const Key('homeUserName'))).data,
        name,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('disposing while a scene decodes has no late state updates', (
    tester,
  ) async {
    final bundle = _DeferredScenes();
    final scene = ValueNotifier(_summer);
    addTearDown(scene.dispose);
    await _pumpHero(tester, bundle, scene);
    await _decode(tester, bundle, _summer);
    await tester.pumpAndSettle();
    scene.value = _winter;
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      final data = await rootBundle.load(_winter);
      bundle.pending[_winter]!.complete(data);
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion and inactive lifecycle disable scene fades', (
    tester,
  ) async {
    final bundle = _DeferredScenes();
    final scene = ValueNotifier(_summer);
    addTearDown(scene.dispose);
    await _pumpHero(tester, bundle, scene, reduceMotion: true);
    await _decode(tester, bundle, _summer);
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      Duration.zero,
    );
    scene.value = _winter;
    await tester.pump();
    await _decode(tester, bundle, _winter);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey(_summer)), findsNothing);
    expect(find.byKey(const ValueKey(_winter)), findsOneWidget);
    await _pumpHero(tester, bundle, scene);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      Duration.zero,
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      const Duration(milliseconds: 240),
    );
    expect(tester.takeException(), isNull);
  });
}
