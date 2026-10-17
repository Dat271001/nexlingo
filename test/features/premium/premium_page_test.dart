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

  final checkout = find.byKey(const Key('billingCheckout'));
  for (final (width, scale, dark, language) in [
    (320.0, 1.6, false, 'vi'),
    (390.0, 1.0, false, 'vi'),
    (390.0, 1.0, true, 'en'),
    (840.0, 1.3, false, 'en'),
  ]) {
    testWidgets('comparison and bottom checkout fit $width/$scale/$language', (
      tester,
    ) async {
      var closes = 0;
      final boundary = GlobalKey();
      await pump(
        tester,
        width: width,
        scale: scale,
        dark: dark,
        language: language,
        boundary: boundary,
        onClose: () => closes++,
      );
      expect(find.text('99.000 ₫'), findsOneWidget);
      expect(find.text('199.000 ₫'), findsOneWidget);
      expect(find.text('129.000'), findsNothing);
      expect(find.byKey(const ValueKey('billingPlan-basic')), findsOneWidget);
      expect(find.byKey(const ValueKey('billingPlan-premium')), findsOneWidget);
      expect(find.byKey(const ValueKey('billingPlan-proMax')), findsOneWidget);
      expect(find.text(premiumProduct.description), findsOneWidget);
      expect(find.text(proProduct.description), findsOneWidget);
      if (width == 390 && scale == 1) {
        final table = find.byType(Table);
        expect(tester.getSize(table).width, lessThanOrEqualTo(width - 32));
      }
      expect(find.byKey(const Key('billingReload')), findsNothing);
      expect(find.byKey(const Key('billingRestore')), findsNothing);
      expect(find.byKey(const Key('billingActions')), findsNothing);
      expect(tester.getBottomRight(checkout).dy, lessThanOrEqualTo(780));
      expect(checkout.hitTestable(), findsOneWidget);
      await captureNavigation(tester, boundary, 'plans-$width-$language-$dark');
      await tester.tap(checkout);
      await tester.pump();
      expect(store.buyCount, 1);
      expect(
        find.descendant(
          of: checkout,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(checkout).onPressed, isNull);
      await tester.tap(find.byKey(const Key('billingClose')));
      expect(closes, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
    'selection is separate from purchase and Basic cannot downgrade',
    (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('billingPlan-basic')));
      await tester.pumpAndSettle();
      expect(checkout, findsNothing);
      expect(store.buyCount, 0);
      final pro = find.byKey(const ValueKey('billingPlan-proMax'));
      await tester.ensureVisible(pro);
      await tester.tap(pro);
      await tester.pumpAndSettle();
      expect(store.buyCount, 0);
      await tester.tap(checkout);
      await tester.pump();
      expect(store.buyCount, 1);
      expect(cubit.state.productId, 'pro_max');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('loading skeleton is replaced by real plans', (tester) async {
    repository.catalogGate = Completer();
    await pump(tester);
    expect(find.byType(NexLingoSkeleton), findsOneWidget);
    expect(checkout, findsNothing);
    repository.catalogGate!.complete(Result.success(billingCatalog));
    await tester.pumpAndSettle();
    expect(find.byType(NexLingoSkeleton), findsNothing);
    expect(find.text('99.000 ₫'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'missing production prices allow recheck but never fake checkout',
    (tester) async {
      store.offers = [];
      await pump(tester);
      expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
      expect(find.text('Giá chưa khả dụng'), findsNWidgets(2));
      await tester.tap(checkout);
      await tester.pumpAndSettle();
      expect(store.buyCount, 0);
      expect(AppNotification.listenable.value!.type, AppNotificationType.error);
      expect(cubit.state.preparing, false);
      expect(find.byKey(const Key('billingRestore')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'checkout recovers store failure with inline progress and no retry buttons',
    (tester) async {
      await cubit.setAccount('1');
      store.isAvailable = false;
      await pump(tester);
      expect(find.text(premiumProduct.description), findsOneWidget);
      await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
      await tester.pumpAndSettle();
      store.isAvailable = true;
      store.queryGate = Completer();
      await tester.tap(checkout);
      await tester.pump();
      expect(
        find.descendant(
          of: checkout,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(store.buyCount, 0);
      store.queryGate!.complete(billingOffers);
      await tester.pump();
      expect(store.buyCount, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  for (final plan in [BillingPlan.premium, BillingPlan.proMax]) {
    testWidgets('$plan only allows higher plan checkout', (tester) async {
      repository.plan = plan;
      await pump(tester);
      expect(
        checkout,
        plan == BillingPlan.premium ? findsOneWidget : findsNothing,
      );
      if (plan == BillingPlan.premium) {
        await tester.tap(checkout);
        await tester.pump();
        expect(cubit.state.productId, 'pro_max');
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
  testWidgets('dev displays real comparison without enabling payments', (
    tester,
  ) async {
    store.installedPackage = 'app.nexlingo.dev';
    final boundary = GlobalKey();
    await pump(tester, boundary: boundary);
    expect(find.text(premiumProduct.description), findsOneWidget);
    expect(find.text('Giá chưa khả dụng'), findsNWidgets(2));
    expect(tester.widget<FilledButton>(checkout).onPressed, isNull);
    expect(AppNotification.listenable.value, isNull);
    expect(store.restoreCount, 0);
    expect(find.textContaining('Google'), findsNothing);
    expect(find.textContaining('Apple'), findsNothing);
    await captureNavigation(tester, boundary, 'plans-dev');
    expect(tester.takeException(), isNull);
  });
  testWidgets('unsupported store keeps plan without Google operations', (
    tester,
  ) async {
    store.supported = false;
    repository.plan = BillingPlan.premium;
    await pump(tester, width: 320, scale: 1.6);
    expect(find.text('Chưa thể đăng ký gói'), findsOneWidget);
    expect(checkout, findsNothing);
    expect(store.events, ['plan']);
    expect(store.packageCount, 0);
    expect(AppNotification.listenable.value, isNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('catalog error is transient, pull refresh still recovers', (
    tester,
  ) async {
    repository.catalogResult = billingFailure(BillingProblem.network);
    await pump(tester);
    expect(find.text('Gói hiện chưa khả dụng'), findsOneWidget);
    expect(find.byKey(const Key('billingReload')), findsNothing);
    expect(AppNotification.listenable.value!.type, AppNotificationType.error);
    await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
    await tester.pumpAndSettle();
    repository.catalogResult = null;
    await tester.drag(
      find.byKey(const Key('premiumScroll')),
      const Offset(0, 350),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('billingPlan-premium')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('verified subscription still has actual management and dates', (
    tester,
  ) async {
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
    await tester.tap(find.byKey(const Key('billingManage')));
    await tester.pumpAndSettle();
    expect(opened!.queryParameters, {
      'sku': 'premium',
      'package': 'app.nexlingo',
    });
    expect(AppNotification.listenable.value!.type, AppNotificationType.error);
    expect(tester.takeException(), isNull);
  });
}
