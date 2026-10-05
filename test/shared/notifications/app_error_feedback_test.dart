import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

void main() {
  tearDown(AppNotification.removeCurrent);

  testWidgets('overlays once, expires, and never moves page content', (
    tester,
  ) async {
    final state = ValueNotifier<String?>(null);
    addTearDown(state.dispose);
    await _pump(
      tester,
      ValueListenableBuilder<String?>(
        valueListenable: state,
        builder: (_, message, _) => AppErrorFeedback(
          message: message,
          child: const Center(child: Text('Page content')),
        ),
      ),
    );
    final position = tester.getRect(find.text('Page content'));
    state.value = 'Could not load';
    await tester.pumpAndSettle();
    expect(find.byType(AppNotificationBanner), findsOneWidget);
    expect(find.text('Could not load'), findsOneWidget);
    expect(tester.getRect(find.text('Page content')), position);

    await tester.pump(const Duration(milliseconds: 4500));
    await tester.pumpAndSettle();
    expect(find.byType(AppNotificationBanner), findsNothing);
    tester.element(find.byType(AppErrorFeedback)).markNeedsBuild();
    await tester.pumpAndSettle();
    expect(AppNotification.listenable.value, isNull);
    expect(tester.getRect(find.text('Page content')), position);

    state.value = null;
    await tester.pumpAndSettle();
    state.value = 'Could not load';
    await tester.pumpAndSettle();
    expect(find.byType(AppNotificationBanner), findsOneWidget);
  });

  testWidgets('retry runs once and a new attempt can report the same error', (
    tester,
  ) async {
    var retries = 0;
    final attempt = ValueNotifier<int>(1);
    addTearDown(attempt.dispose);
    await _pump(
      tester,
      ValueListenableBuilder<int>(
        valueListenable: attempt,
        builder: (_, value, _) => AppErrorFeedback(
          message: 'Offline',
          errorIdentity: value,
          retryLabel: 'Try again',
          onRetry: () => retries++,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('appNotificationActionButton')));
    await tester.pumpAndSettle();
    expect(retries, 1);
    expect(AppNotification.listenable.value, isNull);
    attempt.value++;
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
  });

  testWidgets('hidden tab waits until visible and dismisses on hiding', (
    tester,
  ) async {
    final visible = ValueNotifier<bool>(false);
    addTearDown(visible.dispose);
    await _pump(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: visible,
        builder: (_, enabled, _) => TickerMode(
          enabled: enabled,
          child: const AppErrorFeedback(message: 'Hidden failure'),
        ),
      ),
    );
    expect(AppNotification.listenable.value, isNull);
    visible.value = true;
    await tester.pumpAndSettle();
    expect(find.text('Hidden failure'), findsOneWidget);
    visible.value = false;
    await tester.pumpAndSettle();
    expect(AppNotification.listenable.value, isNull);
    visible.value = true;
    await tester.pumpAndSettle();
    expect(AppNotification.listenable.value, isNull);
  });

  testWidgets('leaving route removes its banner and disables stale retry', (
    tester,
  ) async {
    var retries = 0;
    await _pump(
      tester,
      AppErrorFeedback(
        message: 'Route failure',
        retryLabel: 'Retry',
        onRetry: () => retries++,
      ),
    );
    final staleAction = AppNotification.listenable.value!.onAction!;
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    final route = MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('Next page')),
    );
    final popped = navigator.push<void>(route);
    await tester.pumpAndSettle();
    expect(AppNotification.listenable.value, isNull);
    staleAction();
    expect(retries, 0);
    navigator.pop();
    await tester.pumpAndSettle();
    await popped;
    expect(AppNotification.listenable.value, isNull);
  });

  testWidgets('disposal never dismisses a newer notification', (tester) async {
    var retries = 0;
    final visible = ValueNotifier<bool>(true);
    addTearDown(visible.dispose);
    await _pump(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: visible,
        builder: (_, show, _) => show
            ? AppErrorFeedback(
                message: 'Old failure',
                retryLabel: 'Retry',
                onRetry: () => retries++,
              )
            : const SizedBox.shrink(),
      ),
    );
    final staleAction = AppNotification.listenable.value!.onAction!;
    AppNotification.showSuccess(message: 'New notification');
    visible.value = false;
    await tester.pumpAndSettle();
    staleAction();
    expect(retries, 0);
    expect(find.text('New notification'), findsOneWidget);
    expect(find.byType(AppNotificationBanner), findsOneWidget);
  });
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, child) => AppNotificationHost(child: child!),
      home: Scaffold(body: child),
    ),
  );
  await tester.pumpAndSettle();
}
