import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';

void main() {
  testWidgets(
    'iOS pull moves content a bounded distance and holds until completion',
    (tester) async {
      final result = Completer<void>();
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: Scaffold(
            body: NexLingoRefreshIndicator(
              onRefresh: () {
                calls++;
                return result.future;
              },
              child: ListView(children: const [Text('First item')]),
            ),
          ),
        ),
      );
      final first = find.text('First item');
      final top = tester.getTopLeft(first);
      final gesture = await tester.startGesture(top + const Offset(40, 10));
      await gesture.moveBy(const Offset(0, 24));
      await gesture.moveBy(const Offset(0, 48));
      await tester.pump();
      final shortPull = tester.getTopLeft(first).dy - top.dy;
      expect(shortPull, inExclusiveRange(0, 72));
      await gesture.moveBy(const Offset(0, 420));
      await tester.pump();
      expect(tester.getTopLeft(first).dy - top.dy, 72);
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(calls, 1);
      expect(find.byKey(const Key('nexlingoRefreshDots')), findsOneWidget);
      expect(tester.getTopLeft(first).dy - top.dy, closeTo(48, 1));
      result.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('nexlingoRefreshDots')), findsNothing);
      expect(tester.getTopLeft(first), top);
    },
  );
}
