import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

void main() {
  tearDown(AppNotification.removeCurrent);
  testWidgets(
    'skeleton custom layout shares pulse and pauses for reduced motion',
    (tester) async {
      var builds = 0;
      final layout = Builder(
        builder: (_) {
          builds++;
          return const SkeletonBox(width: 80, height: 24);
        },
      );
      Widget app(bool reduced) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Scaffold(
            body: NexLingoSkeleton(label: 'Loading history', child: layout),
          ),
        ),
      );
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(app(false));
      expect(find.byType(SkeletonBox), findsOneWidget);
      expect(find.bySemanticsLabel('Loading history'), findsOneWidget);
      semantics.dispose();
      final count = builds;
      Color? color() {
        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(SkeletonBox),
            matching: find.byType(DecoratedBox),
          ),
        );
        return (box.decoration as BoxDecoration).color;
      }

      final initial = color();
      await tester.pump(const Duration(milliseconds: 400));
      expect(color(), isNot(initial));
      expect(builds, count);
      await tester.pumpWidget(app(true));
      await tester.pumpAndSettle();
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(
        const MaterialApp(home: NexLingoSkeleton(rows: 2)),
      );
      expect(find.byType(SkeletonBox), findsNWidgets(8));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('AppEmptyState renders title, message, icon, and action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppEmptyState(
          icon: Icons.school_outlined,
          title: 'No lessons yet',
          message: 'Downloaded lessons will appear here.',
          action: FilledButton(onPressed: () {}, child: const Text('Browse')),
        ),
      ),
    );

    expect(find.byIcon(Icons.school_outlined), findsOneWidget);
    expect(find.text('No lessons yet'), findsOneWidget);
    expect(find.text('Downloaded lessons will appear here.'), findsOneWidget);
    expect(find.text('Browse'), findsOneWidget);
  });

  testWidgets('AppErrorState renders retry action when provided', (
    tester,
  ) async {
    var retryCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: AppErrorState(
          title: 'Could not load',
          message: 'Check your connection.',
          onRetry: () => retryCount += 1,
        ),
      ),
    );

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(retryCount, 1);
    expect(find.text('Could not load'), findsNothing);
    expect(find.text('Check your connection.'), findsNothing);
    expect(AppNotification.listenable.value?.message, 'Check your connection.');
  });

  testWidgets('AppLoadingIndicator renders accessible progress', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AppLoadingIndicator(label: 'Loading lessons')),
    );

    expect(find.byType(NexLingoLoader), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      tester.widget<NexLingoLoader>(find.byType(NexLingoLoader)).showBrand,
      isFalse,
    );
    expect(find.bySemanticsLabel('Loading lessons'), findsOneWidget);
    expect(find.text('Loading lessons'), findsOneWidget);
  });
}
