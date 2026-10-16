import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/premium/domain/billing_models.dart';
import 'package:nexlingo/features/premium/presentation/billing_copy.dart';
import 'package:nexlingo/features/premium/presentation/billing_cubit.dart';
import 'package:nexlingo/features/premium/presentation/premium_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../app/router/navigation_capture.dart';
import 'billing_fakes.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  late FakeBillingRepository repository;
  late FakeBillingStore store;
  late BillingCubit cubit;
  setUp(() {
    final events = <String>[];
    repository = FakeBillingRepository(events);
    store = FakeBillingStore(events);
    cubit = BillingCubit(repository: repository, store: store);
  });
  tearDown(() async {
    AppNotification.removeCurrent();
    await cubit.close();
    await store.controller.close();
  });
  Future<void> pump(
    WidgetTester tester, {
    double width = 390,
    double scale = 1,
    bool dark = false,
    String language = 'vi',
    GlobalKey? boundary,
    VoidCallback? onClose,
    Future<bool> Function(Uri)? openLink,
  }) async {
    tester.view.physicalSize = Size(width, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await cubit.setAccount('1');
    await tester.pumpWidget(
      MaterialApp(
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
        ),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RepaintBoundary(
          key: boundary,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: AppNotificationHost(
              child: BillingFeedback(cubit: cubit, child: child!),
            ),
          ),
        ),
        home: PremiumPage(
          cubit: cubit,
          onClose: onClose,
          openLink: openLink ?? (_) async => true,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (width, scale, dark, language) in [
    (320.0, 1.6, false, 'vi'),
    (390.0, 1.0, false, 'vi'),
    (390.0, 1.0, true, 'en'),
    (640.0, 1.3, false, 'en'),
  ]) {
    testWidgets('real plan prices and actions fit $width/$scale/$language', (
      tester,
    ) async {
      var close = 0;
      final boundary = GlobalKey();
      await pump(
        tester,
        width: width,
        scale: scale,
        dark: dark,
        language: language,
        boundary: boundary,
        onClose: () => close++,
      );
      expect(find.text('99.000 ₫'), findsOneWidget);
      expect(find.text('199.000 ₫'), findsOneWidget);
      expect(find.textContaining('690.000'), findsNothing);
      expect(find.textContaining('VNPay'), findsNothing);
      await captureNavigation(
        tester,
        boundary,
        'billing-$width-$language-$dark',
      );
      final action = find.byKey(const ValueKey('billingBuy-premium'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pump();
      expect(store.buyCount, 1);
      expect(
        find.descendant(
          of: action,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('billingBuy-proMax')),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      expect(close, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets('loading uses shared skeleton then displays real prices', (
    tester,
  ) async {
    repository.catalogGate = Completer();
    await pump(tester);
    expect(find.byType(NexLingoSkeleton), findsOneWidget);
    expect(find.text('99.000 ₫'), findsNothing);
    repository.catalogGate!.complete(Result.success(billingCatalog));
    await tester.pumpAndSettle();
    expect(find.byType(NexLingoSkeleton), findsNothing);
    expect(find.text('99.000 ₫'), findsOneWidget);
  });
  for (final plan in [BillingPlan.premium, BillingPlan.proMax]) {
    testWidgets('$plan only offers a higher plan', (tester) async {
      repository.plan = plan;
      await pump(tester);
      expect(find.byKey(const ValueKey('billingBuy-premium')), findsNothing);
      expect(
        find.byKey(const ValueKey('billingBuy-proMax')),
        plan == BillingPlan.premium ? findsOneWidget : findsNothing,
      );
    });
  }
  testWidgets('missing Google products disable checkout and keep restore', (
    tester,
  ) async {
    store.offers = [];
    await pump(tester);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('billingBuy-premium')),
          )
          .onPressed,
      isNull,
    );
    expect(find.text('99.000 ₫'), findsNothing);
    final action = find.byKey(const Key('billingRestore'));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(store.restoreCount, 2);
    expect(
      AppNotification.listenable.value!.message,
      contains('Không có giao dịch'),
    );
  });
  testWidgets(
    'verified subscription manages actual package and dates; no extra error widget',
    (tester) async {
      store.restored = [restoredPremium];
      repository.verification = Result.success(
        BillingEntitlement(
          productId: 'premium',
          plan: BillingPlan.premium,
          state: 'CANCELED',
          entitled: true,
          autoRenewing: false,
          expiresAt: DateTime(2026, 11, 14),
        ),
      );
      Uri? opened;
      await pump(
        tester,
        openLink: (uri) async {
          opened = uri;
          return false;
        },
      );
      expect(find.text('Đã tắt gia hạn'), findsOneWidget);
      final action = find.byKey(const Key('billingManage'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(opened!.queryParameters, {
        'sku': 'premium',
        'package': 'app.nexlingo',
      });
      expect(AppNotification.listenable.value!.type, AppNotificationType.error);
      expect(tester.takeException(), isNull);
    },
  );
}
