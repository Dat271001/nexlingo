import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

void main() {
  tearDown(AppNotification.removeCurrent);
  for (final top in [0.0, 24.0, 48.0]) {
    testWidgets('banner applies top inset once with compact gap $top', (
      tester,
    ) async {
      tester.view.padding = FakeViewPadding(top: top, left: 20, right: 20);
      addTearDown(tester.view.resetPadding);
      await _pumpNotificationHost(tester, viewSize: const Size(390, 844));
      final contentRect = tester.getRect(find.byType(Scaffold));
      AppNotification.showError(message: 'Please choose an option.');
      await _pumpBannerAnimation(tester);
      final surface = tester.getRect(
        find.byKey(const Key('appNotificationSurface')),
      );
      expect(surface.top, top + AppSpacing.space1);
      expect(surface.left, 20 + AppSpacing.space4);
      expect(surface.right, 390 - 20 - AppSpacing.space4);
      expect(tester.getRect(find.byType(Scaffold)), contentRect);
      expect(tester.takeException(), isNull);
    });
  }

  group('AppNotification', () {
    testWidgets(
      'information uses a semantic icon, surface and dismiss action',
      (tester) async {
        await _pumpNotificationHost(tester, themeMode: ThemeMode.dark);
        AppNotification.show(
          const AppNotificationData(
            type: AppNotificationType.information,
            message: 'Your current work is still available.',
            duration: Duration.zero,
          ),
        );
        await _pumpBannerAnimation(tester);
        final semantics = tester.ensureSemantics();
        expect(find.byIcon(Icons.info_outline), findsOneWidget);
        expect(find.bySemanticsLabel('Information'), findsOneWidget);
        expect(
          tester
              .widget<Material>(find.byKey(const Key('appNotificationSurface')))
              .color,
          AppColorScheme.dark().infoSurface,
        );
        await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
        semantics.dispose();
      },
    );

    testWidgets('renders error notification with semantic styling and icon', (
      tester,
    ) async {
      await _pumpNotificationHost(tester);

      AppNotification.showError(
        title: 'Could not log in',
        message: 'Login failed. Check your credentials and try again.',
        duration: Duration.zero,
      );
      await _pumpBannerAnimation(tester);

      final semantics = tester.ensureSemantics();
      try {
        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        expect(find.text('Could not log in'), findsOneWidget);
        expect(
          find.text('Login failed. Check your credentials and try again.'),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
        expect(find.bySemanticsLabel('Error'), findsOneWidget);
        expect(find.bySemanticsLabel('Close'), findsOneWidget);
        expect(
          tester
              .widget<Material>(find.byKey(const Key('appNotificationSurface')))
              .color,
          AppColors.errorBackground,
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('renders success notification with semantic styling and icon', (
      tester,
    ) async {
      await _pumpNotificationHost(tester);

      AppNotification.showSuccess(
        message: 'Settings updated.',
        duration: Duration.zero,
      );
      await _pumpBannerAnimation(tester);

      final semantics = tester.ensureSemantics();
      try {
        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        expect(find.text('Settings updated.'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
        expect(find.bySemanticsLabel('Success'), findsOneWidget);
        expect(
          tester
              .widget<Material>(find.byKey(const Key('appNotificationSurface')))
              .color,
          AppColorScheme.light().successSurface,
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('renders warning notification with semantic styling and icon', (
      tester,
    ) async {
      await _pumpNotificationHost(tester);

      AppNotification.showWarning(
        message: 'Connection is unstable.',
        duration: Duration.zero,
      );
      await _pumpBannerAnimation(tester);

      final semantics = tester.ensureSemantics();
      try {
        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        expect(find.text('Connection is unstable.'), findsOneWidget);
        expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
        expect(find.bySemanticsLabel('Warning'), findsOneWidget);
        expect(
          tester
              .widget<Material>(find.byKey(const Key('appNotificationSurface')))
              .color,
          AppColorScheme.light().warningSurface,
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('close action dismisses the current notification', (
      tester,
    ) async {
      await _pumpNotificationHost(tester);

      AppNotification.showError(
        message: 'Network request failed.',
        duration: Duration.zero,
      );
      await _pumpBannerAnimation(tester);

      await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
    });

    testWidgets('auto dismisses after the configured duration', (tester) async {
      await _pumpNotificationHost(tester);

      AppNotification.showSuccess(
        message: 'Saved.',
        duration: const Duration(seconds: 1),
      );
      await _pumpBannerAnimation(tester);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
    });

    testWidgets('new notification replaces the current banner', (tester) async {
      await _pumpNotificationHost(tester);

      AppNotification.showWarning(
        message: 'First message.',
        duration: Duration.zero,
      );
      await _pumpBannerAnimation(tester);
      AppNotification.showError(
        message: 'Second message.',
        duration: Duration.zero,
      );
      await _pumpBannerAnimation(tester);

      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(find.text('First message.'), findsNothing);
      expect(find.text('Second message.'), findsOneWidget);
    });

    testWidgets('optional action invokes once and dismisses', (tester) async {
      await _pumpNotificationHost(tester);
      var actionCount = 0;

      AppNotification.showWarning(
        message: 'Connection is unavailable.',
        actionLabel: 'Try again',
        onAction: () => actionCount += 1,
        duration: Duration.zero,
      );
      await _pumpBannerAnimation(tester);

      final actionFinder = find.byKey(const Key('appNotificationActionButton'));
      await tester.tap(actionFinder);
      await tester.tap(actionFinder, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(actionCount, 1);
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
    });

    testWidgets(
      'long localized message remains stable on small phone and large text',
      (tester) async {
        final errors = <FlutterErrorDetails>[];
        final previousOnError = FlutterError.onError;
        FlutterError.onError = errors.add;
        try {
          await _pumpNotificationHost(
            tester,
            viewSize: const Size(320, 568),
            textScaler: const TextScaler.linear(1.6),
          );

          AppNotification.showWarning(
            title: 'Attention',
            message:
                'This localized notification is intentionally long so it can '
                'wrap across several lines on a narrow phone without clipping.',
            actionLabel: 'Review details',
            onAction: () {},
            duration: Duration.zero,
          );
          await _pumpBannerAnimation(tester);
        } finally {
          FlutterError.onError = previousOnError;
        }

        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        expect(find.text('Attention'), findsOneWidget);
        expect(find.textContaining('intentionally long'), findsOneWidget);
        expect(
          errors.where(
            (error) => error.exceptionAsString().contains('overflow'),
          ),
          isEmpty,
        );
      },
    );

    testWidgets('dark theme keeps notification text readable', (tester) async {
      await _pumpNotificationHost(tester, themeMode: ThemeMode.dark);

      AppNotification.showSuccess(
        message: 'Password changed.',
        duration: Duration.zero,
      );
      await _pumpBannerAnimation(tester);

      final messageText = tester.widget<Text>(find.text('Password changed.'));
      final surface = tester.widget<Material>(
        find.byKey(const Key('appNotificationSurface')),
      );
      expect(messageText.style?.color, isNot(surface.color));
    });
  });
}

Future<void> _pumpNotificationHost(
  WidgetTester tester, {
  ThemeMode themeMode = ThemeMode.light,
  Size? viewSize,
  TextScaler? textScaler,
}) async {
  if (viewSize != null) {
    tester.view.physicalSize = viewSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  await tester.pumpWidget(
    MaterialApp(
      scaffoldMessengerKey: AppNotification.scaffoldMessengerKey,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      builder: (context, child) =>
          AppNotificationHost(child: child ?? const SizedBox()),
      home: MediaQuery(
        data: MediaQueryData(textScaler: textScaler ?? TextScaler.noScaling),
        child: const Scaffold(body: SizedBox.shrink()),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pumpBannerAnimation(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 260));
}
