import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_gradient_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_secondary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_button_action.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';

void main() {
  testWidgets(
    'primary feedback fires once per accepted action and respects reduced motion',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      var pulses = 0;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') pulses++;
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final pending = Completer<void>();
      Widget view(bool reduced) => _app(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: NexLingoPrimaryButton(
            label: 'Save',
            onPressed: () => pending.future,
          ),
        ),
      );
      await tester.pumpWidget(view(false));
      final action = tester
          .widget<FilledButton>(find.byType(FilledButton))
          .onPressed!;
      action();
      action();
      await tester.pump();
      expect(pulses, 1);
      pending.complete();
      await tester.pumpAndSettle();
      await tester.pumpWidget(view(true));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(pulses, 1);
    },
  );
  final variants = <String, Widget Function(VoidCallback)>{
    'primary': (action) =>
        NexLingoPrimaryButton(label: 'Save', onPressed: action),
    'auth': (action) => AuthGradientButton(label: 'Save', onPressed: action),
    'secondary': (action) =>
        AuthSecondaryButton(label: 'Save', onPressed: action),
  };
  for (final variant in variants.entries) {
    testWidgets('${variant.key} tracks async work and blocks repeat taps', (
      tester,
    ) async {
      var calls = 0;
      final pending = Completer<void>();
      await tester.pumpWidget(
        _app(
          variant.value(() async {
            calls++;
            await pending.future;
          }),
        ),
      );
      final button = find.byWidgetPredicate((w) => w is ButtonStyleButton);
      final bounds = tester.getRect(button);
      final originalAction = tester
          .widget<ButtonStyleButton>(button)
          .onPressed!;
      originalAction();
      originalAction();
      await tester.pump();
      expect(calls, 1);
      expect(tester.widget<ButtonStyleButton>(button).onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.getRect(button), bounds);
      pending.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.widget<ButtonStyleButton>(button).onPressed, isNotNull);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(calls, 2);
    });

    testWidgets('${variant.key} invokes synchronous navigation immediately', (
      tester,
    ) async {
      var navigated = false;
      await tester.pumpWidget(
        _app(
          variant.value(() {
            navigated = true;
          }),
        ),
      );
      await tester.tap(find.byWidgetPredicate((w) => w is ButtonStyleButton));
      expect(navigated, isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  }

  testWidgets('caller loading remains authoritative after callback returns', (
    tester,
  ) async {
    var loading = false;
    late StateSetter update;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return NexLingoPrimaryButton(
              label: 'Save',
              loading: loading,
              onPressed: () => setState(() => loading = true),
            );
          },
        ),
      ),
    );
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    update(() => loading = false);
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets(
    'failed callback unlocks and disposed callback does not set state',
    (tester) async {
      late VoidCallback action;
      var pending = Completer<void>();
      var busy = false;
      await tester.pumpWidget(
        _app(
          NexLingoButtonAction(
            onPressed: () => pending.future,
            builder: (context, callback, loading) {
              if (callback != null) action = callback;
              busy = loading;
              return const SizedBox();
            },
          ),
        ),
      );
      final failed = (action as dynamic)() as Future<void>;
      final failureCheck = expectLater(failed, throwsStateError);
      await tester.pump();
      expect(busy, isTrue);
      pending.completeError(StateError('operation failed'));
      await failureCheck;
      await tester.pump();
      expect(busy, isFalse);
      pending = Completer<void>();
      final disposed = (action as dynamic)() as Future<void>;
      await tester.pumpWidget(const SizedBox());
      pending.complete();
      await disposed;
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.light(),
  home: Scaffold(
    body: Center(child: SizedBox(width: 300, child: child)),
  ),
);
