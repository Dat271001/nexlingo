import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';

void main() {
  testWidgets(
    'focused learning releases the shell on hide, finish and dispose',
    (tester) async {
      final controller = LearningFocusController();
      addTearDown(controller.dispose);
      Widget frame({bool visible = true, bool active = true}) =>
          LearningFocusScope(
            controller: controller,
            child: TickerMode(
              enabled: visible,
              child: FocusedLearningSurface(
                active: active,
                child: const SizedBox(),
              ),
            ),
          );
      await tester.pumpWidget(frame());
      expect(controller.focused, isTrue);
      await tester.pumpWidget(frame(visible: false));
      expect(controller.focused, isFalse);
      await tester.pumpWidget(frame());
      expect(controller.focused, isTrue);
      await tester.pumpWidget(frame(active: false));
      expect(controller.focused, isFalse);
      await tester.pumpWidget(frame());
      await tester.pumpWidget(const SizedBox());
      expect(controller.focused, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  test('independent owners cannot release another active learning surface', () {
    final controller = LearningFocusController();
    final first = Object(), second = Object();
    controller.update(first, true);
    controller.update(second, true);
    controller.update(first, false);
    expect(controller.focused, isTrue);
    controller.update(second, false);
    expect(controller.focused, isFalse);
    controller.dispose();
    controller.update(first, false);
  });
}
