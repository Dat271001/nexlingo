import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/home/presentation/widgets/home_quick_actions.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

final _slider = find.byKey(const Key('homeSuggestions'));

PageController _controller(WidgetTester tester) =>
    tester.widget<PageView>(_slider).controller!;

Future<void> _pump(
  WidgetTester tester, {
  bool reducedMotion = false,
  bool tickers = true,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: reducedMotion,
        ),
        child: TickerMode(
          enabled: tickers,
          child: const Scaffold(
            body: SingleChildScrollView(child: HomeQuickActions(due: 3)),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _advance(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('leading edge aligns with heading and only next banner peeks', (
    tester,
  ) async {
    await _pump(tester);
    expect(tester.widget<PageView>(_slider).padEnds, isFalse);
    final viewport = tester.getRect(_slider);
    final active = tester.getRect(find.byKey(const Key('homeQuick-speaking')));
    final next = tester.getRect(
      find.byKey(const Key('homeQuick-pronunciation')),
    );
    expect(active.left, closeTo(viewport.left, .1));
    expect(
      active.left,
      closeTo(
        tester.getTopLeft(find.byIcon(Icons.lightbulb_outline_rounded)).dx,
        .1,
      ),
    );
    expect(active.left, greaterThan(0));
    expect(next.left, greaterThan(active.right));
    expect(next.left, lessThan(viewport.right));
    expect(next.right, greaterThan(viewport.right));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'auto advance waits five seconds and loops without layout drift',
    (tester) async {
      await _pump(tester);
      final height = tester.getSize(_slider).height;
      expect(_controller(tester).page!.round() % 3, 1);
      await tester.pump(const Duration(seconds: 4));
      expect(_controller(tester).page!.round() % 3, 1);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(_controller(tester).page!.round() % 3, 2);
      await _advance(tester);
      expect(_controller(tester).page!.round() % 3, 0);
      await _advance(tester);
      expect(_controller(tester).page!.round() % 3, 1);
      expect(tester.getSize(_slider).height, height);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('holding a banner pauses and release restarts idle time', (
    tester,
  ) async {
    await _pump(tester);
    final gesture = await tester.startGesture(tester.getCenter(_slider));
    await tester.pump(const Duration(seconds: 7));
    expect(_controller(tester).page!.round() % 3, 1);
    await gesture.cancel();
    await _advance(tester);
    expect(_controller(tester).page!.round() % 3, 2);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('background pauses auto advance until resumed', (tester) async {
    await _pump(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 7));
    expect(_controller(tester).page!.round() % 3, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _advance(tester);
    expect(_controller(tester).page!.round() % 3, 2);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final reducedMotion in [true, false]) {
    testWidgets('autoplay pauses for accessibility/hidden tab $reducedMotion', (
      tester,
    ) async {
      await _pump(tester, reducedMotion: reducedMotion, tickers: reducedMotion);
      await tester.pump(const Duration(seconds: 10));
      expect(_controller(tester).page!.round() % 3, 1);
      await tester.drag(_slider, const Offset(-230, 0));
      await tester.pumpAndSettle();
      expect(_controller(tester).page!.round() % 3, 2);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
