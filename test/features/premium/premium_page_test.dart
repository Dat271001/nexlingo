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
  void expectErrorBanner() {
    expect(find.byType(AppNotificationBanner), findsOneWidget);
    expect(AppNotification.listenable.value?.type, AppNotificationType.error);
    expect(AppNotification.listenable.value?.onAction, isNull);
    expect(find.byKey(const Key('appNotificationActionButton')), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(find.byKey(const Key('billingStoreProblem')), findsNothing);
  }

  Future<void> closeBanner(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
    await tester.pumpAndSettle();
  }

  void expectNoAppError() {
    expect(AppNotification.listenable.value, isNull);
    expect(find.byType(AppNotificationBanner), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byKey(const Key('billingStoreProblem')), findsNothing);
  }

  const mobile = TargetPlatformVariant(<TargetPlatform>{
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  testWidgets(
    'late ownership conflicts stay silent after login until explicit restore',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppNotificationHost(
            child: BillingFeedback(cubit: cubit, child: const Text('Home')),
          ),
        ),
      );
      repository.verification = billingFailure(BillingProblem.otherAccount);
      await cubit.setAccount('1');
      for (final event in [restoredPremium, purchasedPremium]) {
        store.controller.add([event]);
        await tester.pumpAndSettle();
        expectNoAppError();
        expect(cubit.state.recoveryRequired, isTrue);
      }
      expect(repository.verified, hasLength(1));
      expect(store.completed, isEmpty);
      expect(cubit.state.plan, isNull);

      store.restored = [restoredPremium];
      await cubit.restore();
      await tester.pumpAndSettle();
      expectErrorBanner();
      expect(cubit.state.problem, BillingProblem.otherAccount);
    },
    variant: mobile,
  );

  for (final locale in ['en', 'vi']) {
    testWidgets(
      'iOS $locale plan outage keeps prices, benefits, legal links and retry',
      (tester) async {
        repository.planResult = billingFailure(BillingProblem.network);
        final opened = <Uri>[];
        await pump(
          tester,
          language: locale,
          width: locale == 'en' ? 820 : 390,
          openLink: (uri) async {
            opened.add(uri);
            return true;
          },
        );
        expect(cubit.state.plan, isNull);
        expect(cubit.state.planUnavailable, isTrue);
        expect(
          find.byKey(const ValueKey('billingCurrentBadge-basic')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('billingPlanDescriptions')),
          findsOneWidget,
        );
        expect(find.text(billingOffers.first.price), findsOneWidget);
        expect(
          find.text(locale == 'en' ? '/ month' : '/ tháng'),
          findsNWidgets(2),
        );
        expect(cubit.state.canBuy(premiumProduct), isFalse);
        await closeBanner(tester);
        repository.planResult = null;
        for (final key in [
          'billingReload',
          'billingTerms',
          'billingPrivacy',
          'billingManage',
          'billingRestore',
        ]) {
          final button = find.byKey(Key(key));
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          await tester.tap(button);
          await tester.pumpAndSettle();
        }
        expect(opened.map((link) => link.path), [
          '/legal/terms-of-service.html',
          '/legal/privacy-policy.html',
          '/account/subscriptions',
        ]);
        expect(store.restoreCount, 1);
        expect(cubit.state.canBuy(premiumProduct), isTrue);
        expect(tester.takeException(), isNull);
      },
      variant: const TargetPlatformVariant({TargetPlatform.iOS}),
    );
  }

  testWidgets('ownership conflicts still explain a rejected user checkout', (
    tester,
  ) async {
    await pump(tester);
    repository.verification = billingFailure(BillingProblem.otherAccount);
    await cubit.buy(premiumProduct);
    store.controller.add([purchasedPremium]);
    await tester.pumpAndSettle();
    expectErrorBanner();
    expect(cubit.state.problem, BillingProblem.otherAccount);
    expect(store.completed, isEmpty);
  }, variant: mobile);

  testWidgets(
    'checkout paints loading before querying and blocks duplicate taps',
    (tester) async {
      final boundary = GlobalKey();
      await pump(tester, boundary: boundary);
      store.events.clear();
      store.queryGate = Completer<List<StoreOffer>>();
      await tester.tap(checkout);
      expect(store.events, isEmpty);
      await tester.pump();
      expect(tester.widget<FilledButton>(checkout).onPressed, isNull);
      expect(
        find.descendant(
          of: checkout,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('billingReload')), findsNothing);
      expect(find.byKey(const Key('billingRestore')), findsNothing);
      await tester.tap(checkout);
      await tester.pump();
      expect(store.buyCount, 0);
      await captureNavigation(tester, boundary, 'billing-checkout-loading');
      store.queryGate!.complete(billingOffers);
      await tester.pump();
      expect(store.buyCount, 1);
      store.controller.add([
        const StorePurchase(
          productId: '',
          token: '',
          status: StorePurchaseStatus.canceled,
        ),
      ]);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
    },
  );

  for (final (width, scale, dark, language) in [
    (390.0, 1.0, false, 'vi'),
    (320.0, 2.0, false, 'vi'),
    (390.0, 1.0, true, 'en'),
  ]) {
    testWidgets(
      'preflight failure has one banner and pull refresh never purchases $width/$scale/$language',
      (tester) async {
        final boundary = GlobalKey();
        await pump(
          tester,
          width: width,
          scale: scale,
          dark: dark,
          language: language,
          boundary: boundary,
        );
        store.offers = [];
        await tester.tap(checkout);
        await tester.pumpAndSettle();
        expectErrorBanner();
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'billing-error-$width-$scale-$language',
        );
        await closeBanner(tester);
        store.offers = billingOffers;
        await tester.drag(
          find.byKey(const Key('premiumScroll')),
          const Offset(0, 350),
        );
        await tester.pumpAndSettle();
        expect(store.buyCount, 0);
        expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets(
      'Play error does not add app feedback $width/$scale/$language',
      (tester) async {
        final boundary = GlobalKey();
        await pump(
          tester,
          width: width,
          scale: scale,
          dark: dark,
          language: language,
          boundary: boundary,
        );
        await tester.tap(checkout);
        await tester.pump();
        const error = StorePurchase(
          productId: '',
          token: '',
          status: StorePurchaseStatus.error,
          problem: BillingProblem.unavailable,
        );
        store.controller.add([error]);
        await tester.pumpAndSettle();
        expectNoAppError();
        store.controller.add([error]);
        await tester.pumpAndSettle();
        expectNoAppError();
        expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'billing-store-error-$width-$scale-$language',
        );
        await tester.drag(
          find.byKey(const Key('premiumScroll')),
          const Offset(0, 350),
        );
        await tester.pumpAndSettle();
        expect(store.buyCount, 1);
        expect(tester.takeException(), isNull);
        store.offers = [];
        await tester.tap(checkout);
        await tester.pumpAndSettle();
        expectErrorBanner();
      },
    );
  }

  testWidgets('account reset dismisses owned error without another purchase', (
    tester,
  ) async {
    await pump(tester);
    store.offers = [];
    await tester.tap(checkout);
    await tester.pumpAndSettle();
    expectErrorBanner();
    await tester.runAsync(() => cubit.setAccount(null));
    await tester.pumpAndSettle();
    expect(AppNotification.listenable.value, isNull);
    expect(store.buyCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('account reset preserves a newer unrelated notification', (
    tester,
  ) async {
    await pump(tester);
    store.offers = [];
    await tester.tap(checkout);
    await tester.pumpAndSettle();
    expectErrorBanner();
    AppNotification.showSuccess(message: 'Unrelated update');
    await tester.runAsync(() => cubit.setAccount(null));
    await tester.pumpAndSettle();
    expect(AppNotification.listenable.value?.message, 'Unrelated update');
  });

  testWidgets('account-owned restore remains available without page buttons', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(checkout);
    await tester.pump();
    store.controller.add([
      const StorePurchase(
        productId: '',
        token: '',
        status: StorePurchaseStatus.error,
        problem: BillingProblem.alreadyOwned,
      ),
    ]);
    await tester.pumpAndSettle();
    expectNoAppError();
    final previous = store.restoreCount;
    expect(find.byKey(const Key('billingRestore')), findsNothing);
    await cubit.restore();
    await tester.pumpAndSettle();
    expect(store.restoreCount, previous + 1);
    expect(store.buyCount, 1);
  });

  for (final throwsError in [false, true]) {
    testWidgets(
      'native launch failure does not add app feedback, throws=$throwsError',
      (tester) async {
        await pump(tester);
        store.launched = false;
        if (throwsError) {
          store.buyError = const BillingException(
            BillingProblem.storeUnavailable,
          );
        }
        await tester.tap(checkout);
        await tester.pumpAndSettle();
        expectNoAppError();
        expect(store.buyCount, 1);
        expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
      },
    );
  }

  testWidgets('store failure does not dismiss unrelated feedback', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(checkout);
    await tester.pump();
    AppNotification.showSuccess(message: 'Unrelated update');
    store.controller.add([
      const StorePurchase(
        productId: '',
        token: '',
        status: StorePurchaseStatus.error,
        problem: BillingProblem.unavailable,
      ),
    ]);
    await tester.pumpAndSettle();
    expect(AppNotification.listenable.value?.message, 'Unrelated update');
    expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
  });

  testWidgets('verification failure can restore without a new purchase', (
    tester,
  ) async {
    await pump(tester);
    repository.verification = billingFailure(BillingProblem.network);
    await tester.tap(checkout);
    await tester.pump();
    store.controller.add([purchasedPremium]);
    await tester.pumpAndSettle();
    expectErrorBanner();
    expect(repository.verified, hasLength(1));
    await closeBanner(tester);
    final previous = store.restoreCount;
    expect(find.byKey(const Key('billingRestore')), findsNothing);
    await cubit.restore();
    await tester.pumpAndSettle();
    expect(store.restoreCount, previous + 1);
    expect(store.buyCount, 1);
    expect(store.completed, isEmpty);
  });

  testWidgets('canceled payment is not a purchase error', (tester) async {
    await pump(tester);
    await tester.tap(checkout);
    await tester.pump();
    store.controller.add([
      const StorePurchase(
        productId: '',
        token: '',
        status: StorePurchaseStatus.canceled,
      ),
    ]);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(
      AppNotification.listenable.value?.type,
      AppNotificationType.information,
    );
    expect(store.buyCount, 1);
    expect(repository.verified, isEmpty);
    expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
  });
  void expectBenefits(WidgetTester tester) {
    final l = AppLocalizations.of(tester.element(find.byType(PremiumPage)));
    for (final label in [
      l.billingBenefitAiDaily,
      l.billingBenefitScenariosShort,
      l.billingBenefitTurnsShort,
      l.billingBenefitConversations,
      l.billingBenefitRoadmap,
      l.billingBenefitBasicContent,
      l.billingBenefitCourses,
      l.billingBenefitTeacherCourse,
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  }

  for (final (width, scale, dark, language) in [
    (320.0, 1.0, false, 'vi'),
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
      expectBenefits(tester);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is SingleChildScrollView &&
              w.scrollDirection == Axis.horizontal,
        ),
        findsNothing,
      );
      if (scale == 1) {
        final descriptions = find.byKey(const Key('billingPlanDescriptions'));
        expect(
          tester.getSize(descriptions).width,
          lessThanOrEqualTo(width - 32),
        );
        final first = tester.getRect(
          find.byKey(const ValueKey('billingPlan-basic')),
        );
        final last = tester.getRect(
          find.byKey(const ValueKey('billingPlan-proMax')),
        );
        expect(first.top, last.top);
        expect(last.right, lessThanOrEqualTo(width - 16));
      } else {
        expect(
          find.byKey(const Key('billingPlanDescriptions')),
          findsOneWidget,
        );
      }
      expect(find.byKey(const Key('billingReload')), findsNothing);
      expect(find.byKey(const Key('billingRestore')), findsNothing);
      expect(store.restoreCount, 1);
      expect(find.byKey(const Key('billingActions')), findsNothing);
      expect(tester.getBottomRight(checkout).dy, lessThanOrEqualTo(780));
      expect(checkout.hitTestable(), findsOneWidget);
      await captureNavigation(tester, boundary, 'plans-$width-$language-$dark');
      expect(find.byKey(const Key('billingCatalogDetails')), findsNothing);
      expect(find.byKey(const Key('billingDifference')), findsNothing);
      final l = AppLocalizations.of(tester.element(find.byType(PremiumPage)));
      expect(find.text(l.billingIntro), findsOneWidget);
      expect(find.text(l.billingCompare), findsOneWidget);
      expect(find.textContaining('${l.billingCurrentPlan}:'), findsNothing);
      expect(find.text(l.billingCurrent), findsNothing);
      expect(find.text(l.billingSelected), findsNothing);
      expect(find.text(l.billingYourPlan), findsOneWidget);
      final currentBadge = find.byKey(
        const ValueKey('billingCurrentBadge-basic'),
      );
      expect(currentBadge, findsOneWidget);
      final selectedSurface = tester.widget<Material>(
        find.byKey(const ValueKey('billingPlan-premium')),
      );
      final basicSurface = tester.widget<Material>(
        find.byKey(const ValueKey('billingPlan-basic')),
      );
      expect((selectedSurface.shape! as RoundedRectangleBorder).side.width, 2);
      expect((basicSurface.shape! as RoundedRectangleBorder).side.width, 1);
      expect(
        selectedSurface.color,
        Theme.of(
          tester.element(find.byKey(const ValueKey('billingPlan-premium'))),
        ).colorScheme.primaryContainer.withValues(alpha: .55),
      );
      expect(checkout.hitTestable(), findsOneWidget);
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
      final l = AppLocalizations.of(tester.element(find.byType(PremiumPage)));
      expect(find.text(l.billingBenefits), findsOneWidget);
      expect(find.text(l.billingBasicDescription), findsNothing);
      final pro = find.byKey(const ValueKey('billingPlan-proMax'));
      await tester.ensureVisible(pro);
      await tester.tap(pro);
      await tester.pumpAndSettle();
      expect(store.buyCount, 0);
      expect(find.text(l.billingProDifference), findsNothing);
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
    expect(find.byKey(const Key('billingCatalogLoading')), findsOneWidget);
    expect(find.byKey(const Key('billingCheckoutLoading')), findsOneWidget);
    expect(find.byKey(const ValueKey('billingPlanLoading-2')), findsOneWidget);
    expect(checkout, findsNothing);
    repository.catalogGate!.complete(Result.success(billingCatalog));
    await tester.pumpAndSettle();
    expect(find.byType(NexLingoSkeleton), findsNothing);
    expect(find.text('99.000 ₫'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final (plan, width, scale, dark) in [
    (BillingPlan.basic, 320.0, 2.0, false),
    (BillingPlan.premium, 390.0, 1.0, true),
    (BillingPlan.proMax, 840.0, 1.0, false),
  ]) {
    testWidgets('catalog shimmer fits $plan/$width/$scale', (tester) async {
      repository.plan = plan;
      repository.catalogGate = Completer();
      var closes = 0;
      await pump(
        tester,
        width: width,
        scale: scale,
        dark: dark,
        onClose: () => closes++,
      );
      final count = BillingPlan.values.length;
      for (var i = 0; i < count; i++) {
        final card = find.byKey(ValueKey('billingPlanLoading-$i'));
        expect(card, findsOneWidget);
        final rect = tester.getRect(card);
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(width));
      }
      expect(find.byKey(ValueKey('billingPlanLoading-$count')), findsNothing);
      expect(checkout, findsNothing);
      final footer = tester.getRect(
        find.byKey(const Key('billingCheckoutLoading')),
      );
      expect(footer.bottom, lessThanOrEqualTo(780));
      await tester.tap(find.byKey(const Key('billingClose')));
      expect(closes, 1);
      expect(tester.takeException(), isNull);
      repository.catalogGate!.complete(Result.success(billingCatalog));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('billingCatalogLoading')), findsNothing);
      expect(find.byKey(const Key('billingCheckoutLoading')), findsNothing);
    });
  }
  testWidgets('warm refresh retains plan options and known prices', (
    tester,
  ) async {
    await pump(tester);
    final option = find.byKey(const ValueKey('billingPlan-premium'));
    final before = tester.getRect(option);
    repository.catalogGate = Completer();
    final refresh = cubit.load();
    await tester.pump();
    expect(find.byKey(const Key('billingCatalogLoading')), findsNothing);
    expect(find.byKey(const Key('billingCheckoutLoading')), findsNothing);
    expect(tester.getRect(option), before);
    expect(find.byType(NexLingoSkeleton), findsNothing);
    expect(cubit.state.load, BillingLoad.backend);
    await tester.pump();
    expect(tester.widget<FilledButton>(checkout).onPressed, isNull);
    repository.catalogGate!.complete(Result.success(billingCatalog));
    await refresh;
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
  });
  testWidgets(
    'missing prices show dashes and disable checkout until refresh resolves',
    (tester) async {
      store.offers = [];
      await pump(tester);
      expect(tester.widget<FilledButton>(checkout).onPressed, isNull);
      expect(find.text('--'), findsNWidgets(2));
      await tester.tap(checkout);
      await tester.pumpAndSettle();
      expect(store.buyCount, 0);
      expect(AppNotification.listenable.value, isNull);
      expect(cubit.state.preparing, false);
      expect(find.byKey(const Key('billingRestore')), findsNothing);
      store.offers = billingOffers;
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
      expect(find.text('--'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('store failure requires refreshed prices before checkout', (
    tester,
  ) async {
    await cubit.setAccount('1');
    store.isAvailable = false;
    await pump(tester);
    expectBenefits(tester);
    await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
    await tester.pumpAndSettle();
    store.isAvailable = true;
    store.queryGate = Completer();
    final reload = cubit.load();
    await tester.pump();
    expect(tester.widget<FilledButton>(checkout).onPressed, isNull);
    expect(store.buyCount, 0);
    store.queryGate!.complete(billingOffers);
    await reload;
    await tester.pumpAndSettle();
    await tester.tap(checkout);
    await tester.pump();
    expect(store.buyCount, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('checkout follows the price of the focused plan only', (
    tester,
  ) async {
    store.offers = [billingOffers.first];
    await pump(tester);
    expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('billingPlan-proMax')));
    await tester.pumpAndSettle();
    expect(find.text('--'), findsOneWidget);
    expect(tester.widget<FilledButton>(checkout).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('billingPlan-premium')));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
    expect(store.buyCount, 0);
  });
  for (final plan in [BillingPlan.premium, BillingPlan.proMax]) {
    testWidgets('$plan only allows higher plan checkout', (tester) async {
      repository.plan = plan;
      await pump(tester);
      expect(checkout, findsOneWidget);
      expect(find.byKey(const ValueKey('billingPlan-basic')), findsOneWidget);
      expect(find.byKey(const ValueKey('billingPlan-premium')), findsOneWidget);
      expect(find.byKey(const ValueKey('billingPlan-proMax')), findsOneWidget);
      for (final offer in billingOffers) {
        expect(find.text(offer.price), findsOneWidget);
      }
      if (plan == BillingPlan.premium) {
        await tester.tap(checkout);
        await tester.pump();
        expect(cubit.state.productId, 'pro_max');
        await tester.pumpWidget(const SizedBox());
      } else {
        expect(tester.widget<FilledButton>(checkout).onPressed, isNull);
        expect(store.buyCount, 0);
      }
    });
  }
  testWidgets('dev displays real comparison without enabling payments', (
    tester,
  ) async {
    store.installedPackage = 'app.nexlingo.dev';
    final boundary = GlobalKey();
    await pump(tester, boundary: boundary);
    expectBenefits(tester);
    expect(find.text('--'), findsNWidgets(2));
    expect(tester.widget<FilledButton>(checkout).onPressed, isNull);
    expect(AppNotification.listenable.value, isNull);
    expect(store.restoreCount, 0);
    expect(find.textContaining('Google'), findsNothing);
    expect(find.textContaining('Apple'), findsNothing);
    await captureNavigation(tester, boundary, 'plans-dev');
    expect(tester.takeException(), isNull);
  });
  for (final plan in [BillingPlan.premium, BillingPlan.proMax]) {
    testWidgets('$plan renewal opens verified management without another buy', (
      tester,
    ) async {
      final id = plan == BillingPlan.premium ? 'premium' : 'pro_max';
      store.restored = [
        StorePurchase(
          productId: id,
          token: 'renewal-fixture',
          status: StorePurchaseStatus.restored,
        ),
      ];
      repository.verification = Result.success(
        BillingEntitlement(
          productId: id,
          plan: plan,
          state: 'CANCELED',
          entitled: true,
          autoRenewing: false,
        ),
      );
      Uri? opened;
      await pump(
        tester,
        openLink: (uri) async {
          opened = uri;
          return true;
        },
      );
      final current = find.byKey(ValueKey('billingPlan-${plan.name}'));
      await tester.ensureVisible(current);
      await tester.tap(current);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('billingPlan-basic')), findsOneWidget);
      final l = AppLocalizations.of(tester.element(find.byType(PremiumPage)));
      expect(find.text(l.billingRenew), findsOneWidget);
      expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
      await tester.tap(checkout);
      await tester.pumpAndSettle();
      expect(opened?.queryParameters, {'sku': id, 'package': 'app.nexlingo'});
      expect(store.buyCount, 0);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'plan refresh retains comparison without enabling lower checkout',
    (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('billingPlan-basic')));
      await tester.pumpAndSettle();
      repository.plan = BillingPlan.premium;
      await cubit.load();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('billingPlan-basic')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('billingBenefit-core-basic')),
        findsNothing,
      );
      expect(checkout, findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('billingPlanStatus')))
            .onPressed,
        isNull,
      );
      repository.plan = BillingPlan.proMax;
      await cubit.load();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('billingPlan-premium')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('billingBenefit-ai-premium')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('billingPlan-proMax')), findsOneWidget);
      expect(checkout, findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('billingPlanStatus')))
            .onPressed,
        isNull,
      );
      expect(store.buyCount, 0);
    },
  );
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
  testWidgets(
    'iOS manages current and lower plans before restore without store prices',
    (tester) async {
      repository.plan = BillingPlan.proMax;
      store.offers = [];
      final opened = <Uri>[];
      await pump(
        tester,
        openLink: (uri) async {
          opened.add(uri);
          return true;
        },
      );
      expect(cubit.state.subscription, isNull);
      await tester.tap(checkout);
      await tester.pumpAndSettle();
      expect(
        opened.single.toString(),
        'https://apps.apple.com/account/subscriptions',
      );
      await tester.tap(find.byKey(const ValueKey('billingPlan-premium')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('billingPlanStatus')));
      await tester.pumpAndSettle();
      expect(opened, [opened.first, opened.first]);
      expect(store.buyCount, 0);
      expect(store.restoreCount, 0);
      expect(cubit.state.plan, BillingPlan.proMax);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );
  testWidgets(
    'lower plan opens verified management without buying or granting access',
    (tester) async {
      store.restored = [restoredPremium];
      repository.verification = const Result.success(premiumEntitlement);
      Uri? opened;
      await pump(
        tester,
        openLink: (uri) async {
          opened = uri;
          return true;
        },
      );
      await tester.tap(find.byKey(const ValueKey('billingPlan-basic')));
      await tester.pumpAndSettle();
      expect(checkout, findsNothing);
      final status = find.byKey(const Key('billingPlanStatus'));
      expect(tester.widget<FilledButton>(status).onPressed, isNotNull);
      await tester.tap(status);
      await tester.pumpAndSettle();
      expect(opened?.queryParameters, {
        'sku': 'premium',
        'package': 'app.nexlingo',
      });
      expect(store.buyCount, 0);
      expect(cubit.state.plan, BillingPlan.premium);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('comparison renders only backend supplied tutor limits', (
    tester,
  ) async {
    repository.catalogResult = Result.success(
      BillingCatalog(
        packageName: billingCatalog.packageName,
        accountId: billingCatalog.accountId,
        products: const [
          BillingProduct(
            id: 'premium',
            plan: BillingPlan.premium,
            durationDays: 30,
            description: 'Backend benefits',
            tutorDailyLimit: 7,
          ),
          proProduct,
        ],
      ),
    );
    await pump(tester, language: 'en');
    final l = AppLocalizations.of(tester.element(find.byType(PremiumPage)));
    expect(find.text(l.billingBenefitAiDaily), findsOneWidget);
    expect(find.text('Backend benefits'), findsNothing);
    expect(store.buyCount, 0);
    expect(tester.takeException(), isNull);
  });
  testWidgets('catalog error is transient, pull refresh still recovers', (
    tester,
  ) async {
    repository.catalogResult = billingFailure(BillingProblem.network);
    await pump(tester);
    expect(find.text('Gói hiện chưa khả dụng'), findsWidgets);
    expect(find.byKey(const Key('billingReload')), findsOneWidget);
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
