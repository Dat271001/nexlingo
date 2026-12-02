import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

void main() {
  testWidgets('enabled follows loading state and stops its ticker on content', (
    tester,
  ) async {
    Future<void> pump(bool enabled, {bool reducedMotion = false}) =>
        tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reducedMotion),
              child: Scaffold(
                body: NexLingoSkeleton(
                  enabled: enabled,
                  label: 'Loading roadmap',
                  child: const Text('Roadmap'),
                ),
              ),
            ),
          ),
        );

    final semantics = tester.ensureSemantics();
    try {
      await pump(true);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      expect(find.bySemanticsLabel('Loading roadmap'), findsOneWidget);

      await pump(false);
      await tester.pumpAndSettle();
      expect(tester.binding.transientCallbackCount, 0);
      expect(find.bySemanticsLabel('Loading roadmap'), findsNothing);
      expect(find.bySemanticsLabel('Roadmap'), findsOneWidget);

      await pump(true, reducedMotion: true);
      await tester.pumpAndSettle();
      expect(tester.binding.transientCallbackCount, 0);
      expect(find.bySemanticsLabel('Loading roadmap'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}
