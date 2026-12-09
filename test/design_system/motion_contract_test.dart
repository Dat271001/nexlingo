import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/motion/motion_widgets.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';

void main() {
  test('both themes keep gesture-aware mobile routes', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final routes = theme.pageTransitionsTheme.builders;
      expect(
        routes[TargetPlatform.android],
        isA<PredictiveBackPageTransitionsBuilder>(),
      );
      expect(
        routes[TargetPlatform.iOS],
        isA<CupertinoPageTransitionsBuilder>(),
      );
    }
  });

  testWidgets('draws authoritative progress immediately; retargets in flight', (
    tester,
  ) async {
    var painted = -1.0;
    Widget view(double target, {bool reduced = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: MotionProgress(
        value: target,
        builder: (_, value) {
          painted = value;
          return const SizedBox();
        },
      ),
    );
    await tester.pumpWidget(view(.4));
    expect(painted, .4);
    await tester.pumpWidget(view(.8));
    await tester.pump(const Duration(milliseconds: 60));
    expect(painted, inExclusiveRange(.4, .8));
    await tester.pumpWidget(view(.2));
    await tester.pumpAndSettle();
    expect(painted, .2);
    await tester.pumpWidget(view(.95, reduced: true));
    expect(painted, .95);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets(
    'reveal does not replay after content refresh; reduced motion skips effects',
    (tester) async {
      Widget view(int version, {bool reduced = false}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: MotionReveal(child: SizedBox(key: ValueKey(version))),
      );
      await tester.pumpWidget(view(1));
      await tester.pumpAndSettle();
      final original = tester.state(find.byType(Animate));
      await tester.pumpWidget(view(2));
      expect(tester.state(find.byType(Animate)), same(original));
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(view(3, reduced: true));
      expect(find.byType(Animate), findsNothing);
      expect(find.byKey(const ValueKey(3)), findsOneWidget);
    },
  );
}
