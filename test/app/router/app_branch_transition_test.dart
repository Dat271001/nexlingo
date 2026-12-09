import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/router/app_branch_transition.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final (from, to) in [(3, 0), (2, 0), (0, 4)]) {
      testWidgets('direct slide $from -> $to, $direction', (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          var selected = from;
          late StateSetter update;
          final keys = List.generate(5, (_) => GlobalKey<_CounterState>());
          await tester.pumpWidget(
            MaterialApp(
              home: Directionality(
                textDirection: direction,
                child: StatefulBuilder(
                  builder: (context, setState) {
                    update = setState;
                    return AppBranchTransition(
                      currentIndex: selected,
                      children: [
                        for (var i = 0; i < 5; i++)
                          _Counter(key: keys[i], index: i),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
          await tester.tap(find.text('Branch $from: 0'));
          await tester.pump();
          final retained = keys[from].currentState;
          update(() => selected = to);
          await tester.pump();
          final sign =
              (to > from ? 1.0 : -1.0) *
              (direction == TextDirection.rtl ? -1 : 1);
          expect(_offset(tester, from), 0);
          expect(_offset(tester, to), sign);
          expect(
            tester.semantics.simulatedAccessibilityTraversal().map(
              (node) => node.label,
            ),
            isNot(contains('Branch $from: 1')),
          );
          expect(
            TickerMode.valuesOf(keys[from].currentContext!).enabled,
            isFalse,
          );
          expect(TickerMode.valuesOf(keys[to].currentContext!).enabled, isTrue);
          await tester.pump(const Duration(milliseconds: 80));
          expect(_offset(tester, to).abs(), inExclusiveRange(0, 1));
          expect(
            _offset(tester, from),
            closeTo(_offset(tester, to) - sign, .001),
          );
          for (var i = 0; i < 5; i++) {
            if (i != from && i != to) {
              expect(
                find.byKey(ValueKey('appShellBranchSlide-$i')),
                findsNothing,
              );
            }
          }
          await tester.pumpAndSettle();
          expect(_offset(tester, to), 0);
          expect(
            find.byKey(ValueKey('appShellBranchSlide-$from')),
            findsNothing,
          );
          update(() => selected = from);
          await tester.pumpAndSettle();
          expect(keys[from].currentState, same(retained));
          expect(find.text('Branch $from: 1'), findsOneWidget);
          expect(tester.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      });
    }
  }

  testWidgets('rapid jumps retarget from painted positions', (tester) async {
    var selected = 0;
    late StateSetter update;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return AppBranchTransition(
              currentIndex: selected,
              children: List.generate(
                5,
                (i) => _Counter(key: ValueKey(i), index: i),
              ),
            );
          },
        ),
      ),
    );
    for (final target in [3, 0, 2, 4, 1, 0]) {
      final before = List.generate(5, (i) => _offset(tester, i));
      update(() => selected = target);
      await tester.pump();
      for (var i = 0; i < before.length; i++) {
        if (before[i].abs() < 1) {
          expect(_offset(tester, i), closeTo(before[i], .0001));
        }
      }
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pumpAndSettle();
    expect(_offset(tester, 0), 0);
    expect(find.byType(_Counter), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion settles an in-flight slide immediately', (
    tester,
  ) async {
    var selected = 0;
    var reduced = false;
    late StateSetter update;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: AppBranchTransition(
                currentIndex: selected,
                children: List.generate(
                  5,
                  (i) => _Counter(key: ValueKey(i), index: i),
                ),
              ),
            );
          },
        ),
      ),
    );
    update(() => selected = 4);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(_offset(tester, 4), inExclusiveRange(0, 1));
    update(() => reduced = true);
    await tester.pump();
    expect(_offset(tester, 4), 0);
    update(() => selected = 0);
    await tester.pump();
    expect(_offset(tester, 0), 0);
    expect(find.byType(_Counter), findsOneWidget);
    await tester.pump(AppMetrics.navigationChange);
    expect(tester.takeException(), isNull);
  });
}

double _offset(WidgetTester tester, int index) => tester
    .widget<FractionalTranslation>(
      find.byKey(ValueKey('appShellBranchSlide-$index'), skipOffstage: false),
    )
    .translation
    .dx;

class _Counter extends StatefulWidget {
  const _Counter({required this.index, super.key});
  final int index;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  var count = 0;

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: TextButton(
        onPressed: () => setState(() => count++),
        child: Text('Branch ${widget.index}: $count'),
      ),
    ),
  );
}
