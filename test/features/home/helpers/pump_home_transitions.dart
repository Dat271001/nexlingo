import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/home/presentation/seasonal/seasonal_ambience.dart';

/// Settle finite transitions, excluding only the explicitly repeating ambience.
/// Still fails on an unrelated ticker leak; never waits on wall-clock time.
Future<void> pumpHomeTransitions(WidgetTester tester) async {
  var quietFrames = 0;
  for (var frame = 0; frame < 100; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
    final ambient = <AnimationController>{};
    for (final element
        in find.byType(CustomPaint, skipOffstage: false).evaluate()) {
      final painter = (element.widget as CustomPaint).painter;
      if (painter is SeasonalAmbiencePainter &&
          painter.phase is AnimationController) {
        final controller = painter.phase as AnimationController;
        if (controller.isAnimating) ambient.add(controller);
      }
    }
    if (tester.binding.transientCallbackCount == ambient.length) {
      if (++quietFrames == 2) return;
    } else {
      quietFrames = 0;
    }
  }
  fail('Home finite transitions did not settle within 100 frames');
}
