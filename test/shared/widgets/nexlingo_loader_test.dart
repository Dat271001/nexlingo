import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';

import '../../app/router/navigation_capture.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);

  testWidgets('default loader has a centered ring above a two-color wordmark', (
    tester,
  ) async {
    await _pump(tester, reducedMotion: true);
    final ring = _ring;
    final brand = find.byType(NexLingoWordmark);
    expect(tester.getSize(ring), const Size.square(46));
    expect(tester.getCenter(ring).dx, tester.getCenter(brand).dx);
    expect(tester.getRect(ring).bottom, lessThan(tester.getRect(brand).top));
    final text = tester.widget<Text>(
      find.descendant(of: brand, matching: find.byType(Text)),
    );
    final spans = (text.textSpan! as TextSpan).children!.cast<TextSpan>();
    expect(spans.map((span) => span.text), ['Nex', 'Lingo']);
    expect(spans.map((span) => span.style!.color), [
      AppColors.blue100,
      AppColors.blue70,
    ]);
    expect(text.maxLines, 1);
    expect(text.softWrap, isFalse);
    expect(text.style!.fontWeight, FontWeight.w700);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.bySemanticsLabel('NexLingo, Loading'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(NexLingoLoader)),
      matchesSemantics(label: 'NexLingo, Loading', isLiveRegion: true),
    );
  });

  testWidgets('compact variant respects size and has no brand', (tester) async {
    await _pump(
      tester,
      child: const NexLingoLoader(
        size: 28,
        showBrand: false,
        semanticLabel: 'Loading words',
      ),
    );
    expect(tester.getSize(_ring), const Size.square(28));
    expect(find.byType(NexLingoWordmark), findsNothing);
    expect(find.bySemanticsLabel('Loading words'), findsOneWidget);
  });

  testWidgets('animation repaints pixels without rebuilding parent or text', (
    tester,
  ) async {
    var builds = 0;
    await _pump(
      tester,
      child: Builder(
        builder: (context) {
          builds++;
          return const NexLingoLoader();
        },
      ),
    );
    await tester.pump();
    final count = builds;
    final brand = tester.widget(find.byType(NexLingoWordmark));
    final painter = tester.widget<CustomPaint>(_ring).painter!;
    final first = await _pixels(tester);
    expect(
      [
        for (var i = 3; i < first.length; i += 4) first[i],
      ].any((alpha) => alpha > 0),
      isTrue,
    );
    await tester.pump(const Duration(milliseconds: 275));
    final next = await _pixels(tester);
    expect(next, isNot(orderedEquals(first)));
    expect(builds, count);
    expect(tester.widget(find.byType(NexLingoWordmark)), same(brand));
    expect(tester.widget<CustomPaint>(_ring).painter, same(painter));
    await tester.pump(const Duration(milliseconds: 825));
    expect(await _pixels(tester), orderedEquals(first));
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion and TickerMode stop, then resume painting', (
    tester,
  ) async {
    await _pump(tester, reducedMotion: true);
    final first = await _pixels(tester);
    await tester.pump(AppMetrics.loaderCycle);
    expect(await _pixels(tester), orderedEquals(first));
    expect(tester.binding.transientCallbackCount, 0);
    await _pump(tester, tickerEnabled: false);
    await tester.pump(AppMetrics.loaderCycle);
    expect(await _pixels(tester), orderedEquals(first));
    expect(tester.binding.transientCallbackCount, 0);
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 275));
    expect(await _pixels(tester), isNot(orderedEquals(first)));
  });

  testWidgets('background lifecycle stops the loop and foreground resumes', (
    tester,
  ) async {
    await _pump(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    final first = await _pixels(tester);
    await tester.pump(AppMetrics.loaderCycle);
    expect(await _pixels(tester), orderedEquals(first));
    expect(tester.binding.transientCallbackCount, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 275));
    expect(await _pixels(tester), isNot(orderedEquals(first)));
  });

  testWidgets('covered route pauses without discarding the loader', (
    tester,
  ) async {
    await _pump(tester);
    final context = tester.element(find.byType(NexLingoLoader));
    final route = MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('Next')),
    );
    Navigator.of(context).push(route);
    await tester.pumpAndSettle();
    expect(find.byType(NexLingoLoader, skipOffstage: false), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
    Navigator.of(context).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(NexLingoLoader), findsOneWidget);
    expect(tester.binding.transientCallbackCount, greaterThan(0));
  });

  for (final dark in [false, true]) {
    for (final scale in [1.0, 1.6, 2.0]) {
      testWidgets('rendered loader dark=$dark scale=$scale', (tester) async {
        final capture = GlobalKey();
        await _pump(
          tester,
          dark: dark,
          scale: scale,
          locale: const Locale('vi'),
          reducedMotion: true,
          captureKey: capture,
        );
        expect(find.bySemanticsLabel('NexLingo, Đang tải'), findsOneWidget);
        for (final paragraph in tester.renderObjectList<RenderParagraph>(
          find.byType(RichText),
        )) {
          expect(paragraph.didExceedMaxLines, isFalse);
          final paintedBounds = MatrixUtils.transformRect(
            paragraph.getTransformTo(null),
            paragraph.paintBounds,
          );
          expect(paintedBounds.left, greaterThanOrEqualTo(0));
          expect(paintedBounds.right, lessThanOrEqualTo(320));
        }
        await captureNavigation(tester, capture, 'loader-$dark-$scale');
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('painter only invalidates when visual inputs change', (
    tester,
  ) async {
    await _pump(tester, reducedMotion: true);
    final original = tester.widget<CustomPaint>(_ring).painter!;
    await _pump(tester, reducedMotion: true);
    expect(
      tester.widget<CustomPaint>(_ring).painter!.shouldRepaint(original),
      isFalse,
    );
    await _pump(tester, dark: true, reducedMotion: true);
    await tester.pumpAndSettle();
    expect(
      tester.widget<CustomPaint>(_ring).painter!.shouldRepaint(original),
      isTrue,
    );
  });
}

Finder get _ring => find.descendant(
  of: find.byType(NexLingoLoader),
  matching: find.byType(CustomPaint),
);

Future<Uint8List> _pixels(WidgetTester tester) async {
  final boundary = find
      .ancestor(of: _ring, matching: find.byType(RepaintBoundary))
      .first;
  return (await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(boundary)
        .toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }))!;
}

Future<void> _pump(
  WidgetTester tester, {
  Widget child = const NexLingoLoader(),
  bool dark = false,
  bool reducedMotion = false,
  bool tickerEnabled = true,
  double scale = 1,
  Locale locale = const Locale('en'),
  GlobalKey? captureKey,
}) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reducedMotion,
          textScaler: TextScaler.linear(scale),
        ),
        child: TickerMode(enabled: tickerEnabled, child: child!),
      ),
      home: RepaintBoundary(
        key: captureKey,
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
  await tester.pump();
}
