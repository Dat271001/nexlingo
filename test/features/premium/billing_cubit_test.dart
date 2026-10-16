import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/premium/domain/billing_models.dart';
import 'package:nexlingo/features/premium/presentation/billing_cubit.dart';
import 'billing_fakes.dart';

void main() {
  late List<String> events;
  late FakeBillingRepository repository;
  late FakeBillingStore store;
  late BillingCubit cubit;
  setUp(() {
    events = [];
    repository = FakeBillingRepository(events);
    store = FakeBillingStore(events);
    cubit = BillingCubit(repository: repository, store: store);
  });
  tearDown(() async {
    await cubit.close();
    await store.controller.close();
  });
  Future<void> ready() async {
    await cubit.setAccount('1');
    await cubit.load();
  }

  test(
    'login subscribes once, restores, paywall loads backend then Google',
    () async {
      await ready();
      await cubit.setAccount('1');
      expect(store.controller.hasListener, true);
      expect(store.restoreCount, 1);
      expect(events, ['restore', 'plan', 'products', 'query']);
      expect(cubit.state.plan, BillingPlan.basic);
      expect(cubit.state.offers, billingOffers);
      expect(cubit.state.canBuy(premiumProduct), true);
    },
  );
  test(
    'backend loading is observable and repeated loads are coalesced',
    () async {
      await cubit.setAccount('1');
      repository.catalogGate = Completer();
      final loading = cubit.load();
      await cubit.stream.firstWhere((s) => s.load == BillingLoad.backend);
      await cubit.load();
      expect(cubit.state.loading, true);
      repository.catalogGate!.complete(Result.success(billingCatalog));
      await loading;
      expect(events.where((e) => e == 'products'), hasLength(1));
    },
  );
  test('buy passes obfuscated account and locks rapid taps', () async {
    await ready();
    final buying = cubit.buy(premiumProduct);
    expect(cubit.state.action, BillingAction.launching);
    await cubit.buy(proProduct);
    await buying;
    expect(store.buyCount, 1);
    expect(store.accountId, billingCatalog.accountId);
    expect(cubit.state.action, BillingAction.waiting);
    expect(cubit.state.canBuy(proProduct), false);
  });
  test('purchased verifies, completes, then refreshes current plan', () async {
    store.restored = [purchasedPremium];
    await cubit.setAccount('1');
    expect(events, ['restore', 'verify', 'complete', 'plan']);
    expect(cubit.state.plan, BillingPlan.premium);
    expect(cubit.state.entitlements['premium']!.entitled, true);
    expect(store.completed, [purchasedPremium]);
  });
  for (final problem in [
    BillingProblem.invalidPurchase,
    BillingProblem.otherAccount,
    BillingProblem.storeUnavailable,
    BillingProblem.planNotFound,
    BillingProblem.network,
  ]) {
    test(
      '$problem never completes or grants plan and can retry via restore',
      () async {
        store.restored = [restoredPremium];
        repository.verification = billingFailure(problem);
        await cubit.setAccount('1');
        expect(store.completed, isEmpty);
        expect(cubit.state.plan, isNull);
        expect(cubit.state.recoveryRequired, true);
        repository.verification = const Result.success(premiumEntitlement);
        await cubit.restore();
        expect(repository.verified.map((p) => p.token).toSet(), {
          'fake-token-premium',
        });
        expect(store.completed, hasLength(1));
        expect(cubit.state.plan, BillingPlan.premium);
        expect(cubit.state.recoveryRequired, false);
      },
    );
  }
  test('pending event neither verifies nor completes', () async {
    store.restored = [
      const StorePurchase(
        productId: 'premium',
        token: 'pending',
        status: StorePurchaseStatus.pending,
      ),
    ];
    await cubit.setAccount('1');
    expect(repository.verified, isEmpty);
    expect(store.completed, isEmpty);
    expect(cubit.state.action, BillingAction.pending);
  });
  for (final status in [
    StorePurchaseStatus.canceled,
    StorePurchaseStatus.error,
  ]) {
    test('$status releases checkout without verify or completion', () async {
      await ready();
      await cubit.buy(premiumProduct);
      final handled = cubit.stream.firstWhere(
        (s) => s.action == BillingAction.idle,
      );
      store.controller.add([
        StorePurchase(productId: '', token: '', status: status),
      ]);
      final result = await handled;
      expect(result.canBuy(premiumProduct), true);
      expect(repository.verified, isEmpty);
      expect(store.completed, isEmpty);
      if (status == StorePurchaseStatus.canceled) {
        expect(result.notice, BillingNotice.canceled);
      } else {
        expect(result.problem, BillingProblem.storeUnavailable);
      }
    });
  }
  test(
    'already acknowledged restore still verifies and refreshes without completing',
    () async {
      store.restored = [
        const StorePurchase(
          productId: 'premium',
          token: 'already-acknowledged',
          status: StorePurchaseStatus.restored,
        ),
      ];
      await cubit.setAccount('1');
      expect(events, ['restore', 'verify', 'plan']);
      expect(store.completed, isEmpty);
      expect(cubit.state.plan, BillingPlan.premium);
    },
  );
  test(
    'current-plan refresh failure never announces success and remains recoverable',
    () async {
      await ready();
      store.restored = [restoredPremium];
      repository.planResult = billingFailure(BillingProblem.network);
      final failure = cubit.stream.firstWhere(
        (s) => s.problem == BillingProblem.refresh,
      );
      await cubit.restore();
      expect((await failure).notice, isNull);
      expect(cubit.state.plan, BillingPlan.basic);
      expect(cubit.state.recoveryRequired, true);
      expect(store.completed, hasLength(1));
      repository.planResult = null;
      await cubit.restore();
      expect(cubit.state.plan, BillingPlan.premium);
      expect(cubit.state.recoveryRequired, false);
    },
  );
  test(
    'waiting for a missing Google callback can recover with restore',
    () async {
      await ready();
      await cubit.buy(premiumProduct);
      expect(cubit.state.action, BillingAction.waiting);
      expect(cubit.state.canRestore, true);
      store.restored = [restoredPremium];
      await cubit.restore();
      expect(cubit.state.plan, BillingPlan.premium);
      expect(store.buyCount, 1);
    },
  );
  test('pending followed by purchased in same batch is not dropped', () async {
    store.restored = [
      const StorePurchase(
        productId: 'premium',
        token: 'fake-token-premium',
        status: StorePurchaseStatus.pending,
      ),
      purchasedPremium,
    ];
    await cubit.setAccount('1');
    expect(repository.verified, hasLength(1));
    expect(cubit.state.plan, BillingPlan.premium);
  });
  for (final state in [
    'PENDING',
    'ON_HOLD',
    'EXPIRED',
    'REVOKED',
    'REPLACED',
  ]) {
    test('non-entitled $state never completes', () async {
      store.restored = [restoredPremium];
      repository.verification = Result.success(
        BillingEntitlement(
          productId: 'premium',
          plan: BillingPlan.premium,
          state: state,
          entitled: false,
          autoRenewing: false,
        ),
      );
      await cubit.setAccount('1');
      expect(store.completed, isEmpty);
      expect(cubit.state.subscription, isNull);
      expect(cubit.state.plan, isNot(BillingPlan.premium));
    });
  }
  test('verify PENDING blocks completion even with entitled true', () async {
    store.restored = [restoredPremium];
    repository.verification = const Result.success(
      BillingEntitlement(
        productId: 'premium',
        plan: BillingPlan.premium,
        state: 'PENDING',
        entitled: true,
        autoRenewing: false,
      ),
    );
    await cubit.setAccount('1');
    expect(store.completed, isEmpty);
    expect(cubit.state.action, BillingAction.pending);
  });
  for (final state in ['CANCELED', 'IN_GRACE_PERIOD']) {
    test('entitled $state remains usable', () async {
      store.restored = [restoredPremium];
      repository.verification = Result.success(
        BillingEntitlement(
          productId: 'premium',
          plan: BillingPlan.premium,
          state: state,
          entitled: true,
          autoRenewing: false,
        ),
      );
      await cubit.setAccount('1');
      expect(store.completed, hasLength(1));
      expect(cubit.state.plan, BillingPlan.premium);
    });
  }
  test('duplicates within a batch verify and complete once', () async {
    store.restored = [purchasedPremium, purchasedPremium, restoredPremium];
    await cubit.setAccount('1');
    expect(repository.verified, hasLength(1));
    expect(store.completed, hasLength(1));
  });
  test('PREMIUM upgrade uses backend-verified Google purchase', () async {
    store.restored = [restoredPremium];
    await ready();
    expect(cubit.state.canBuy(premiumProduct), false);
    expect(cubit.state.canBuy(proProduct), true);
    await cubit.buy(proProduct);
    expect(store.replacement, restoredPremium);
  });
  test(
    'cross-channel PREMIUM with successful empty restore has no replacement',
    () async {
      repository.plan = BillingPlan.premium;
      await ready();
      await cubit.buy(proProduct);
      expect(store.buyCount, 1);
      expect(store.replacement, isNull);
    },
  );
  test(
    'failed restore blocks upgrade instead of charging a second subscription',
    () async {
      store.failRestore = true;
      repository.plan = BillingPlan.premium;
      await ready();
      await cubit.buy(proProduct);
      expect(store.buyCount, 0);
    },
  );
  test('PRO_MAX has no buy and unknown current plan cannot buy', () async {
    repository.plan = BillingPlan.proMax;
    await ready();
    expect(cubit.state.offered(proProduct), false);
    await cubit.buy(premiumProduct);
    expect(store.buyCount, 0);
    await cubit.setAccount('2');
    repository.planResult = billingFailure(BillingProblem.network);
    await cubit.load();
    expect(cubit.state.canBuy(proProduct), false);
  });
  test('missing store products never use fallback prices', () async {
    store.offers = [];
    await ready();
    expect(cubit.state.load, BillingLoad.ready);
    expect(cubit.state.canBuy(premiumProduct), false);
  });
  test(
    'package mismatch preserves actual app and prevents store query and buy',
    () async {
      store.installedPackage = 'app.nexlingo.dev';
      await ready();
      expect(cubit.state.problem, BillingProblem.configuration);
      expect(events, isNot(contains('query')));
      await cubit.buy(premiumProduct);
      expect(store.buyCount, 0);
    },
  );
  test(
    'manual empty restore reports empty only after store completes',
    () async {
      await ready();
      final notices = <BillingNotice>[];
      final subscription = cubit.stream.listen((s) {
        if (s.notice != null) notices.add(s.notice!);
      });
      final restored = cubit.stream.firstWhere(
        (s) => s.notice == BillingNotice.noPurchases,
      );
      await cubit.restore();
      await restored;
      expect(notices, [BillingNotice.noPurchases]);
      await subscription.cancel();
    },
  );
  test('restore after restart re-verifies an unfinished purchase', () async {
    store.restored = [restoredPremium];
    await cubit.setAccount('1');
    await cubit.setAccount(null);
    await cubit.setAccount('1');
    expect(repository.verified, hasLength(2));
  });
  test(
    'logout during verify cannot complete or publish stale entitlement',
    () async {
      store.restored = [restoredPremium];
      repository.verifyGate = Completer();
      final activating = cubit.setAccount('1');
      await cubit.stream.firstWhere((s) => s.action == BillingAction.verifying);
      await cubit.setAccount(null);
      repository.verifyGate!.complete(const Result.success(premiumEntitlement));
      await activating;
      expect(store.completed, isEmpty);
      expect(cubit.state.plan, isNull);
      expect(cubit.state.entitlements, isEmpty);
      expect(store.controller.hasListener, false);
    },
  );
  test(
    'completion failure can restore without granting optimistic plan',
    () async {
      store.restored = [restoredPremium];
      store.failComplete = true;
      await cubit.setAccount('1');
      expect(cubit.state.plan, isNull);
      expect(cubit.state.recoveryRequired, true);
      store.failComplete = false;
      await cubit.restore();
      expect(cubit.state.plan, BillingPlan.premium);
    },
  );
  test(
    'management uses catalog package and verified SKU; failure is reported',
    () async {
      store.restored = [restoredPremium];
      await ready();
      Uri? opened;
      await cubit.manage((uri) async {
        opened = uri;
        return true;
      });
      expect(opened!.host, 'play.google.com');
      expect(opened!.queryParameters, {
        'sku': 'premium',
        'package': 'app.nexlingo',
      });
      final failure = cubit.stream.firstWhere(
        (s) => s.problem == BillingProblem.link,
      );
      await cubit.manage((_) async => false);
      expect(cubit.state.managing, false);
      expect((await failure).problem, BillingProblem.link);
    },
  );
  test(
    'unsupported platforms never initialize a store or offer checkout',
    () async {
      store.supported = false;
      await ready();
      expect(events, isEmpty);
      expect(cubit.state.load, BillingLoad.failed);
    },
  );
}
