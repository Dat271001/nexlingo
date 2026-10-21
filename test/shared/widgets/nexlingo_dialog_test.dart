import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';

import '../../app/router/navigation_capture.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets(
    'async confirmation keeps actions stable and locks dismissal until settled',
    (tester) async {
      var calls = 0;
      var pending = Completer<bool>();
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showNexLingoDialog(
                  context: context,
                  title: 'Confirm',
                  primaryLabel: 'Delete',
                  secondaryLabel: 'Cancel',
                  onPrimary: () {
                    calls++;
                    return pending.future;
                  },
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final primary = find.byType(FilledButton);
      final bounds = tester.getRect(primary);
      final cancel = tester
          .widget<OutlinedButton>(find.byType(OutlinedButton))
          .onPressed!;
      await tester.tap(primary);
      await tester.tap(primary);
      cancel();
      expect(calls, 0);
      await tester.pump();
      expect(calls, 1);
      expect(tester.getRect(primary), bounds);
      expect(tester.widget<FilledButton>(primary).onPressed, isNull);
      expect(
        tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
        isNull,
      );
      expect(
        find.descendant(
          of: primary,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.tapAt(const Offset(5, 5));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(NexLingoDialog), findsOneWidget);
      pending.complete(false);
      await tester.pumpAndSettle();
      expect(find.byType(NexLingoDialog), findsOneWidget);
      expect(tester.widget<FilledButton>(primary).onPressed, isNotNull);
      pending = Completer<bool>();
      await tester.tap(primary);
      await tester.pump();
      expect(calls, 2);
      pending.complete(true);
      await tester.pumpAndSettle();
      expect(find.byType(NexLingoDialog), findsNothing);
    },
  );

  testWidgets('disposed confirmation cannot pop a replacement route', (
    tester,
  ) async {
    final pending = Completer<bool>();
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showNexLingoDialog(
                context: context,
                title: 'Confirm',
                primaryLabel: 'Delete',
                onPrimary: () => pending.future,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    navigator.currentState!.pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Login'))),
      (_) => false,
    );
    await tester.pumpAndSettle();
    pending.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (width, scale, dark) in [
    (320.0, 1.0, false),
    (360.0, 1.3, false),
    (390.0, 1.0, false),
    (430.0, 1.6, true),
    (320.0, 2.0, false),
    (800.0, 1.0, false),
  ]) {
    testWidgets('dialog aligned actions $width/$scale dark=$dark', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: navigationCaptureTheme(
            dark ? AppTheme.dark() : AppTheme.light(),
          ),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => RepaintBoundary(
            key: boundary,
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () {
                  final l = AppLocalizations.of(context);
                  showNexLingoDialog(
                    context: context,
                    title: l.placementExitTitle,
                    message: l.placementExitMessage,
                    primaryLabel: l.placementExitAction,
                    primaryKey: const Key('confirm'),
                    secondaryLabel: l.placementLogoutCancel,
                    secondaryKey: const Key('cancel'),
                    destructive: true,
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final dialog = find.byType(NexLingoDialog);
      final surface = tester.getRect(
        find.descendant(of: dialog, matching: find.byType(Material)).first,
      );
      final primary = find.byKey(const Key('confirm'));
      final secondary = find.byKey(const Key('cancel'));
      final p = tester.getRect(primary);
      final s = tester.getRect(secondary);
      expect(surface.width, lessThanOrEqualTo(460));
      expect(surface.left, greaterThanOrEqualTo(16));
      expect(surface.right, lessThanOrEqualTo(width - 16));
      expect(p.width, closeTo(s.width, .01));
      expect(p.height, greaterThanOrEqualTo(48));
      expect(s.height, greaterThanOrEqualTo(48));
      expect(p.overlaps(s), isFalse);
      if ((p.center.dy - s.center.dy).abs() < .01) {
        expect(p.left - s.right, closeTo(12, .01));
        expect(p.right, closeTo(surface.right - 24, .01));
      } else {
        expect(p.left, closeTo(s.left, .01));
        expect(s.top - p.bottom, closeTo(12, .01));
      }
      for (final node
          in find
              .descendant(of: dialog, matching: find.byType(RichText))
              .evaluate()) {
        expect(
          (node.renderObject! as RenderParagraph).didExceedMaxLines,
          isFalse,
        );
        final rect = tester.getRect(find.byWidget(node.widget));
        expect(rect.left, greaterThanOrEqualTo(surface.left));
        expect(rect.right, lessThanOrEqualTo(surface.right));
      }
      final theme = Theme.of(tester.element(dialog));
      final primaryButton = tester.widget(primary);
      if (primaryButton is OutlinedButton) {
        expect(
          primaryButton.style!.foregroundColor!.resolve({}),
          theme.colorScheme.error,
        );
        expect(
          primaryButton.style!.side!.resolve({})!.color,
          theme.colorScheme.error,
        );
      } else {
        expect(primaryButton, isA<FilledButton>());
        expect(
          (primaryButton as FilledButton).style!.backgroundColor!.resolve({}),
          theme.colorScheme.error,
        );
      }
      await tester.ensureVisible(secondary);
      await tester.pumpAndSettle();
      expect(secondary.hitTestable(), findsOneWidget);
      await captureNavigation(tester, boundary, 'dialog-$width-$scale');
      expect(tester.takeException(), isNull);
    });
  }

  for (final (width, scale) in [(320.0, 2.0), (390.0, 1.0), (800.0, 1.0)]) {
    testWidgets(
      'long action labels preserve the previous layout $width/$scale',
      (tester) async {
        tester.view.physicalSize = Size(width, 780);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: navigationCaptureTheme(AppTheme.light()),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: const Scaffold(
              body: NexLingoDialog(
                title: 'Leave this practice session?',
                message: 'Your unsent recording will be discarded.',
                primaryLabel: 'Discard recording and leave practice',
                secondaryLabel: 'Keep recording and continue practising',
                primaryKey: Key('confirm'),
                secondaryKey: Key('cancel'),
                destructive: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final primary = find.byKey(const Key('confirm'));
        final secondary = find.byKey(const Key('cancel'));
        expect(tester.widget(primary), isA<FilledButton>());
        final p = tester.getRect(primary), s = tester.getRect(secondary);
        expect(p.width, closeTo(s.width, .01));
        if (width == 800) {
          expect(p.center.dy, closeTo(s.center.dy, .01));
          expect(s.left - p.right, closeTo(12, .01));
        } else {
          expect(p.left, closeTo(s.left, .01));
          expect(s.top - p.bottom, closeTo(12, .01));
        }
        expect(p.overlaps(s), isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('short ordinary confirmation is blue and follows Cancel', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: NexLingoDialog(
            title: 'Continue?',
            message: 'Continue with your selection.',
            primaryLabel: 'Continue',
            secondaryLabel: 'Cancel',
            primaryKey: Key('confirm'),
            secondaryKey: Key('cancel'),
          ),
        ),
      ),
    );
    final primary = find.byKey(const Key('confirm'));
    final secondary = find.byKey(const Key('cancel'));
    expect(tester.widget(primary), isA<FilledButton>());
    expect(
      tester.getRect(primary).left,
      greaterThan(tester.getRect(secondary).right),
    );
    expect(tester.getCenter(primary).dy, tester.getCenter(secondary).dy);
    expect(find.text('Continue with your selection.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'dialog returns typed actions and preserves dismissal keyboard and Back',
    (tester) async {
      NexLingoDialogResult? result;
      var completed = 0;
      var dismissible = true;
      var secondary = true;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showNexLingoDialog(
                    context: context,
                    title: 'Confirm',
                    body: const Text('Dialog body'),
                    icon: Icons.info_outline,
                    primaryLabel: 'Proceed',
                    secondaryLabel: secondary ? 'Cancel' : null,
                    barrierDismissible: dismissible,
                  );
                  completed++;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      Future<void> open() async {
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
      }

      await open();
      await tester.tap(find.text('Proceed'));
      await tester.pumpAndSettle();
      expect(result, NexLingoDialogResult.primary);
      await open();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, NexLingoDialogResult.secondary);
      await open();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(result, isNull);
      await open();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(NexLingoDialog), findsNothing);
      expect(result, isNull);
      dismissible = false;
      await open();
      await tester.tapAt(const Offset(5, 5));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(NexLingoDialog), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(result, isNull);
      secondary = false;
      await open();
      expect(find.byType(OutlinedButton), findsNothing);
      Focus.of(tester.element(find.text('Proceed'))).requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(result, NexLingoDialogResult.primary);
      expect(completed, 6);
    },
  );
}
