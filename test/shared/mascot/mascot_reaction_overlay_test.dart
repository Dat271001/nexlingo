import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/l10n/generated/app_localizations_en.dart';
import 'package:nexlingo/l10n/generated/app_localizations_vi.dart';
import 'package:nexlingo/shared/mascot/mascot_reaction_overlay.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/mascot/src/mascot_reaction_motion.dart';

const _hello = MascotReaction(
  state: NexLingoMascotState.greeting,
  message: 'Ready',
  duration: Duration(milliseconds: 1600),
);
const _win = MascotReaction(
  state: NexLingoMascotState.celebrating,
  message: 'Well done',
  subtitle: 'Keep going',
);

void main() {
  for (final l in [AppLocalizationsEn(), AppLocalizationsVi()]) {
    testWidgets(
      'localized encouragement titles are compact and accessible ${l.localeName}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final semantics = tester.ensureSemantics();
        try {
          final controller = MascotReactionController();
          addTearDown(controller.dispose);
          await tester.pumpWidget(_host(controller, scale: 1.6));
          for (final title in [
            l.setupCoachReady,
            l.setupCoachStreak(3),
            l.setupCoachEncourage,
            l.mascotComplete,
            l.miniGameReady,
            l.miniGameWinStreak(3),
            l.miniGameKeepGoing,
          ]) {
            controller.show(
              MascotReaction(
                state: NexLingoMascotState.encouraging,
                message: title,
                subtitle: l.setupCoachSupport,
              ),
            );
            await tester.pump();
            final text = tester.widget<Text>(
              find.byKey(const Key('mascotReactionText')),
            );
            expect(text.maxLines, 1);
            expect(text.data, title);
            expect(title.length, lessThanOrEqualTo(18));
            expect(
              find.bySemanticsLabel('$title ${l.setupCoachSupport}'),
              findsOneWidget,
            );
            expect(
              find.byKey(const Key('mascotDismissReaction')).hitTestable(),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
          }
          await tester.pumpWidget(const SizedBox());
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  testWidgets(
    'rebuild does not restart timer; replacement gets its own bounded lifetime',
    (tester) async {
      final controller = MascotReactionController(_hello);
      addTearDown(controller.dispose);
      await tester.pumpWidget(_host(controller));
      await tester.pump(const Duration(milliseconds: 800));
      final mascot = tester.element(find.byType(NexLingoMascot));
      await tester.pumpWidget(_host(controller));
      await tester.pump(const Duration(milliseconds: 799));
      expect(find.text('Ready'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('Ready'), findsNothing);
      controller.show(_win);
      await tester.pump();
      expect(tester.element(find.byType(NexLingoMascot)), same(mascot));
      await tester.pump(const Duration(milliseconds: 1799));
      expect(find.text('Well done'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('Well done'), findsNothing);
      controller.show(_win);
      await tester.pump();
      expect(find.text('Well done'), findsOneWidget);
      controller.dismiss();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'replacement controller detaches old events and cancels old deadline',
    (tester) async {
      final first = MascotReactionController(_hello);
      final next = MascotReactionController(_win);
      addTearDown(first.dispose);
      addTearDown(next.dispose);
      await tester.pumpWidget(_host(first));
      await tester.pump(const Duration(milliseconds: 1400));
      await tester.pumpWidget(_host(next));
      first.dismiss();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Well done'), findsOneWidget);
      next.dismiss();
      await tester.pump();
      expect(find.text('Well done'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      next.show(_hello);
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('background and hidden ticker cancel without replay on return', (
    tester,
  ) async {
    final controller = MascotReactionController(_hello);
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(find.text('Ready'), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Ready'), findsNothing);
    controller.show(_win);
    await tester.pump();
    expect(find.text('Well done'), findsOneWidget);
    await tester.pumpWidget(_host(controller, ticker: false));
    await tester.pumpWidget(_host(controller));
    expect(find.text('Well done'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('modal semantics and taps cannot reach the underlying answer', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = MascotReactionController(_hello);
    addTearDown(controller.dispose);
    var answers = 0;
    await tester.pumpWidget(_host(controller, onAnswer: () => answers++));
    expect(find.bySemanticsLabel('Ready'), findsOneWidget);
    expect(find.bySemanticsLabel('Answer'), findsNothing);
    await tester.tapAt(tester.getCenter(find.text('Answer')));
    await tester.pump();
    expect(answers, 0);
    expect(find.text('Ready'), findsNothing);
    await tester.tap(find.text('Answer'));
    expect(answers, 1);
    await tester.pumpWidget(const SizedBox());
    semantics.dispose();
  });

  testWidgets(
    'short landscape large text scrolls while Close stays reachable',
    (tester) async {
      tester.view.physicalSize = const Size(568, 250);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = MascotReactionController(
        const MascotReaction(
          state: NexLingoMascotState.encouraging,
          message: 'Take your time and keep learning at your own pace',
          subtitle: 'Every attempt is a step forward. You can do this.',
        ),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(_host(controller, scale: 2));
      final close = find.byKey(const Key('mascotDismissReaction'));
      expect(close.hitTestable(), findsOneWidget);
      await tester.ensureVisible(
        find.text('Every attempt is a step forward. You can do this.'),
      );
      expect(tester.takeException(), isNull);
      expect(close.hitTestable(), findsOneWidget);
      await tester.tap(close);
      await tester.pump();
      expect(find.byKey(const Key('mascotReactionVisible')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final reduced in [false, true]) {
    testWidgets(
      'gesture varies by expression, settles and honors reduced motion $reduced',
      (tester) async {
        final transforms = <List<double>>[];
        for (final mode in [
          NexLingoMascotState.greeting,
          NexLingoMascotState.encouraging,
          NexLingoMascotState.success,
          NexLingoMascotState.celebrating,
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(disableAnimations: reduced),
                child: Center(
                  child: MascotReactionMotion(
                    key: ValueKey(mode),
                    state: mode,
                    reactionId: 1,
                    active: true,
                    child: const SizedBox.square(dimension: 180),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 250));
          final transform = tester.widget<Transform>(
            find
                .descendant(
                  of: find.byType(MascotReactionMotion),
                  matching: find.byType(Transform),
                )
                .first,
          );
          transforms.add(transform.transform.storage.toList());
          await tester.pump(const Duration(milliseconds: 750));
          // AnimationController completes on the first tick past its endpoint.
          await tester.pump(const Duration(microseconds: 1));
          final motion =
              tester
                      .widget<AnimatedBuilder>(
                        find.descendant(
                          of: find.byType(MascotReactionMotion),
                          matching: find.byType(AnimatedBuilder),
                        ),
                      )
                      .animation
                  as AnimationController;
          expect(motion.isAnimating, false);
          expect(motion.value, 1);
          final settled = tester.widget<Transform>(
            find
                .descendant(
                  of: find.byType(MascotReactionMotion),
                  matching: find.byType(Transform),
                )
                .first,
          );
          expect(settled.transform.storage[13], closeTo(0, .0001));
        }
        if (reduced) {
          for (final t in transforms) {
            expect(t[13], 0);
          }
        } else {
          expect(transforms.map((t) => t[13]).toSet().length, greaterThan(2));
        }
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}

Widget _host(
  MascotReactionController controller, {
  bool ticker = true,
  double scale = 1,
  VoidCallback? onAnswer,
}) => MaterialApp(
  theme: AppTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(
      textScaler: TextScaler.linear(scale),
      disableAnimations: true,
    ),
    child: TickerMode(
      enabled: ticker,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Scaffold(
            body: Center(
              child: TextButton(
                onPressed: onAnswer ?? () {},
                child: const Text('Answer'),
              ),
            ),
          ),
          Positioned.fill(child: MascotReactionOverlay(controller: controller)),
        ],
      ),
    ),
  ),
);
