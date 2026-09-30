import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';

void main() {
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
