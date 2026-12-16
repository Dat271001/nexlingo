import 'dart:async';
import 'package:flutter/foundation.dart';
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

  group('StoreKit feedback', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test(
      'login and replay verify silently, explicit restore reports once',
      () async {
        final notices = <BillingNotice>[];
        cubit.stream.listen((s) {
          if (s.notice case final notice?) notices.add(notice);
        });
        store.restored = [restoredPremium, purchasedPremium];
        await Future.wait([cubit.setAccount('1'), cubit.load()]);
        expect(repository.verified, isEmpty);
        expect(store.restoreCount, 0);
        expect(events.where((v) => v == 'plan'), hasLength(1));
        store.controller.add(store.restored);
        await Future<void>.delayed(Duration.zero);
        expect(repository.verified, hasLength(1));
        expect(store.completed, hasLength(1));
        expect(cubit.state.plan, BillingPlan.premium);
        expect(notices, isEmpty);
        await cubit.restore();
        await Future<void>.delayed(Duration.zero);
        expect(notices, [BillingNotice.restored]);
        expect(repository.verified, hasLength(2));
      },
    );

    test('restore cannot swallow a transaction requiring completion', () async {
      store.restored = const [
        StorePurchase(
          productId: 'premium',
          token: 'fake-token-premium',
          status: StorePurchaseStatus.restored,
          needsCompletion: false,
        ),
        purchasedPremium,
        purchasedPremium,
      ];
      await ready();
      store.controller.add(store.restored);
      await Future<void>.delayed(Duration.zero);
      expect(store.completed, [purchasedPremium]);
      expect(cubit.state.noticeId, 0);
      expect(cubit.state.plan, BillingPlan.premium);
    });

    test(
      'delayed account A transaction cannot be posted as B or block a different store account',
      () async {
        await ready();
        await cubit.checkout(premiumProduct);
        expect(store.accountId, billingCatalog.accountId);
        final purchaseA = StorePurchase(
          productId: 'premium',
          token: 'signed-a',
          storeAccountId: store.accountId,
          needsCompletion: true,
          status: StorePurchaseStatus.purchased,
        );
        await cubit.setAccount(null);
        repository.catalogResult = const Result.success(
          BillingCatalog(
            packageName: 'app.nexlingo',
            accountId: 'account-b',
            products: [premiumProduct, proProduct],
          ),
        );
        await cubit.setAccount('2');
        await cubit.load();
        store.controller.add([purchaseA]);
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.suppressProblemFeedback, true);
        expect(cubit.state.plan, BillingPlan.basic);
        expect(cubit.state.offers, billingOffers);
        store.restored = [purchaseA];
        await cubit.checkout(premiumProduct);
        expect(cubit.state.problem, BillingProblem.otherAccount);
        expect(cubit.state.suppressProblemFeedback, false);
        expect(repository.verified, isEmpty);
        expect(store.completed, isEmpty);
        expect(store.buyCount, 1);
        store.restored = [];
        await cubit.checkout(premiumProduct);
        expect(store.buyCount, 2);
        expect(store.accountId, 'account-b');
        repository.catalogResult = null;
        await ready();
        store.restored = [purchaseA];
        await cubit.restore();
        expect(store.completed, [purchaseA]);
        expect(cubit.state.plan, BillingPlan.premium);
      },
    );

    test(
      'verified sandbox subscription displays separately from the server plan',
      () async {
        await cubit.close();
        var account = '1';
        cubit = BillingCubit(
          repository: repository,
          store: store,
          currentSessionAccount: () => account,
        );
        await ready();
        expect(cubit.hasVerifiedAppleSandbox, isFalse);
        repository.planResult = const Result.success(BillingPlan.basic);
        repository.verification = const Result.success(
          BillingEntitlement(
            productId: 'premium',
            plan: BillingPlan.premium,
            state: 'ACTIVE',
            entitled: true,
            autoRenewing: true,
            sandbox: true,
          ),
        );
        store.restored = [restoredPremium];
        await cubit.restore();
        expect(cubit.state.plan, BillingPlan.basic);
        expect(cubit.state.displayedPlan, BillingPlan.premium);
        expect(cubit.state.canBuy(premiumProduct), isFalse);
        expect(cubit.hasVerifiedAppleSandbox, isTrue);
        account = '2';
        expect(cubit.hasVerifiedAppleSandbox, isFalse);
        await cubit.setAccount('2');
        expect(cubit.state.displayedPlan, isNull);
      },
    );

    test(
      'a token switch before the session event prevents verification as another account',
      () async {
        await cubit.close();
        var session = '1';
        cubit = BillingCubit(
          repository: repository,
          store: store,
          currentSessionAccount: () => session,
        );
        await ready();
        await cubit.checkout(premiumProduct);
        session = '2';
        store.controller.add([purchasedPremium]);
        await Future<void>.delayed(Duration.zero);
        expect(repository.verified, isEmpty);
        expect(store.completed, isEmpty);
        await cubit.setAccount('2');
        expect(cubit.state.catalog, isNull);
        expect(cubit.state.entitlements, isEmpty);
      },
    );

    test('StoreKit checkout errors remain visible', () async {
      await ready();
      store.buyError = const BillingException(BillingProblem.storeUnavailable);
      await cubit.buy(premiumProduct);
      expect(cubit.state.problem, BillingProblem.storeUnavailable);
      expect(cubit.state.suppressProblemFeedback, isFalse);
      expect(cubit.state.storeCheckoutFailure, isFalse);
      expect(cubit.state.action, BillingAction.idle);
    });

    test(
      'only a new verified checkout shows success, even across replays',
      () async {
        await ready();
        final notices = <BillingNotice>[];
        cubit.stream.listen((s) {
          if (s.notice case final notice?) notices.add(notice);
        });
        await cubit.buy(premiumProduct);
        repository.verifyGate = Completer();
        store.controller.add([purchasedPremium, purchasedPremium]);
        await Future<void>.delayed(Duration.zero);
        expect(notices, isEmpty);
        expect(repository.verified, hasLength(1));
        repository.verifyGate!.complete(
          const Result.success(premiumEntitlement),
        );
        await Future<void>.delayed(Duration.zero);
        expect(notices, [BillingNotice.success]);
        store.controller.add([purchasedPremium]);
        await Future<void>.delayed(Duration.zero);
        expect(notices, [BillingNotice.success]);
        expect(repository.verified, hasLength(2));
        expect(cubit.state.action, BillingAction.idle);
      },
    );

    test(
      'an older transaction and a renewal cannot consume checkout feedback',
      () async {
        await ready();
        await cubit.buy(premiumProduct);
        for (final event in const [
          StorePurchase(
            productId: 'premium',
            token: 'old',
            purchasedAtMs: 1,
            status: StorePurchaseStatus.purchased,
          ),
          StorePurchase(
            productId: 'premium',
            token: 'renew',
            isRenewal: true,
            status: StorePurchaseStatus.purchased,
          ),
        ]) {
          store.controller.add([event]);
          await Future<void>.delayed(Duration.zero);
          expect(cubit.state.noticeId, 0);
          expect(cubit.state.action, BillingAction.waiting);
        }
        store.controller.add([purchasedPremium]);
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.notice, BillingNotice.success);
        expect(repository.verified, hasLength(3));
      },
    );
  });

  test(
    'background restore keeps ownership conflict recoverable without feedback',
    () async {
      store.restored = [restoredPremium];
      repository.verification = billingFailure(BillingProblem.otherAccount);

      await cubit.setAccount('1');

      expect(cubit.state.problem, BillingProblem.otherAccount);
      expect(cubit.state.recoveryRequired, true);
      expect(cubit.state.suppressProblemFeedback, true);

      await cubit.restore();

      expect(cubit.state.suppressProblemFeedback, false);
    },
  );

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
  test(
    'buy refreshes Play details even when prices are already visible',
    () async {
      await ready();
      events.clear();
      store.queryGate = Completer();
      final purchase = cubit.buy(premiumProduct);
      expect(store.buyCount, 0);
      expect(cubit.state.busy, isTrue);
      await cubit.buy(proProduct);
      store.queryGate!.complete(billingOffers);
      await purchase;
      expect(events, ['query', 'buy']);
      expect(store.buyCount, 1);
    },
  );
  for (final offer in [
    const StoreOffer(productId: 'premium', price: '109.000 ₫', period: 'P1M'),
    const StoreOffer(productId: 'premium', price: '99.000 ₫', period: 'P1Y'),
    const StoreOffer(
      productId: 'premium',
      price: '99.000 ₫',
      period: 'P1M',
      basePlanId: 'new-base',
    ),
  ]) {
    test(
      'changed offer requires another confirmation: ${offer.price}/${offer.period}/${offer.basePlanId}',
      () async {
        await ready();
        store.offers = [offer];
        await cubit.buy(premiumProduct);
        expect(store.buyCount, 0);
        expect(cubit.state.problem, BillingProblem.offerChanged);
        expect(cubit.state.storeCheckoutFailure, isFalse);
        expect(cubit.state.offers.single, same(offer));
        expect(cubit.state.busy, isFalse);
        await cubit.checkout(premiumProduct);
        expect(store.buyCount, 1);
      },
    );
  }
  test('disappeared product never launches a stale offer', () async {
    await ready();
    store.offers = [];
    await cubit.buy(premiumProduct);
    expect(store.buyCount, 0);
    expect(cubit.state.problem, BillingProblem.unavailable);
    expect(cubit.state.storeCheckoutFailure, isFalse);
    expect(cubit.state.offers, isEmpty);
  });
  test(
    'account change during final Play query cannot launch purchase',
    () async {
      await ready();
      store.queryGate = Completer();
      final purchase = cubit.buy(premiumProduct);
      await cubit.setAccount(null);
      store.queryGate!.complete(billingOffers);
      await purchase;
      expect(store.buyCount, 0);
      expect(cubit.state.offers, isEmpty);
    },
  );
  for (final problem in [
    BillingProblem.unavailable,
    BillingProblem.alreadyOwned,
    BillingProblem.network,
  ]) {
    test('store failure preserves $problem without granting access', () async {
      await ready();
      await cubit.buy(premiumProduct);
      final handled = cubit.stream.firstWhere(
        (s) => s.action == BillingAction.idle,
      );
      store.controller.add([
        StorePurchase(
          productId: '',
          token: '',
          status: StorePurchaseStatus.error,
          problem: problem,
        ),
      ]);
      final state = await handled;
      expect(state.problem, problem);
      expect(state.storeCheckoutFailure, isTrue);
      expect(state.copy().storeCheckoutFailure, isFalse);
      expect(state.recoveryRequired, problem == BillingProblem.alreadyOwned);
      expect(state.plan, BillingPlan.basic);
      expect(repository.verified, isEmpty);
      expect(store.completed, isEmpty);
    });
  }
  for (final throwsError in [false, true]) {
    test(
      'failed native launch releases checkout, throws=$throwsError',
      () async {
        await ready();
        store.launched = false;
        if (throwsError) {
          store.buyError = const BillingException(
            BillingProblem.storeUnavailable,
          );
        }
        await cubit.checkout(premiumProduct);
        expect(cubit.state.problem, BillingProblem.storeUnavailable);
        expect(cubit.state.storeCheckoutFailure, isTrue);
        expect(cubit.state.busy, isFalse);
        expect(store.buyCount, 1);
        expect(repository.verified, isEmpty);
        await cubit.load();
        expect(cubit.state.problem, isNull);
        expect(cubit.state.storeCheckoutFailure, isFalse);
        expect(store.buyCount, 1);
      },
    );
  }
  test(
    'checkout refreshes missing prices before launching exactly once',
    () async {
      store.offers = [];
      await ready();
      expect(cubit.state.canRequest(premiumProduct), true);
      store.queryGate = Completer();
      final checkout = cubit.checkout(premiumProduct);
      expect(cubit.state.preparing, true);
      await cubit.checkout(proProduct);
      store.queryGate!.complete(billingOffers);
      await checkout;
      expect(store.buyCount, 1);
      expect(cubit.state.action, BillingAction.waiting);
      expect(cubit.state.preparing, false);
    },
  );
  test(
    'checkout without store price reports failure and never charges',
    () async {
      store.offers = [];
      await ready();
      await cubit.checkout(premiumProduct);
      expect(cubit.state.problem, BillingProblem.unavailable);
      expect(store.buyCount, 0);
      expect(cubit.state.preparing, false);
      expect(cubit.state.canRequest(premiumProduct), true);
    },
  );
  test('checkout recovers failed startup restore before payment', () async {
    store.failRestore = true;
    await ready();
    store.failRestore = false;
    await cubit.checkout(premiumProduct);
    expect(store.restoreCount, 2);
    expect(store.buyCount, 1);
    expect(cubit.state.action, BillingAction.waiting);
  });
  test('checkout never bypasses failed restore or package mismatch', () async {
    store.failRestore = true;
    await ready();
    await cubit.checkout(premiumProduct);
    expect(store.buyCount, 0);
    expect(cubit.state.problem, BillingProblem.storeUnavailable);
    expect(cubit.state.preparing, false);
    store.installedPackage = 'app.unrelated';
    await cubit.load();
    await cubit.checkout(premiumProduct);
    expect(store.buyCount, 0);
    expect(cubit.state.problem, BillingProblem.configuration);
  });
  test(
    'logout during checkout preparation cannot buy for another account',
    () async {
      store.offers = [];
      await ready();
      store.queryGate = Completer();
      final checkout = cubit.checkout(premiumProduct);
      await cubit.stream.firstWhere((s) => s.load == BillingLoad.store);
      await cubit.setAccount(null);
      store.queryGate!.complete(billingOffers);
      await checkout;
      expect(store.buyCount, 0);
      expect(cubit.state.plan, isNull);
      expect(cubit.state.preparing, false);
    },
  );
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
    expect(events, contains('query'));
    expect(cubit.state.offers, billingOffers);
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
      store.installedPackage = 'app.unrelated';
      await ready();
      expect(cubit.state.problem, BillingProblem.configuration);
      expect(cubit.state.catalog, same(billingCatalog));
      expect(events, isNot(contains('query')));
      await cubit.buy(premiumProduct);
      expect(store.buyCount, 0);
    },
  );
  for (final flavor in ['dev', 'staging']) {
    test(
      '$flavor shows real catalog without a store or configuration error',
      () async {
        store.installedPackage = 'app.nexlingo.$flavor';
        await ready();
        expect(cubit.state.load, BillingLoad.preview);
        expect(cubit.state.catalog, same(billingCatalog));
        expect(cubit.state.plan, BillingPlan.basic);
        expect(cubit.state.problem, isNull);
        expect(cubit.state.noticeId, 0);
        expect(cubit.state.offers, isEmpty);
        expect(cubit.state.canBuy(premiumProduct), false);
        expect(cubit.state.canRestore, false);
        expect(store.controller.hasListener, false);
        await cubit.restore();
        await cubit.buy(premiumProduct);
        await cubit.checkout(premiumProduct);
        expect(events, ['plan', 'products']);
        expect(store.availableCount, 0);
        expect(store.buyCount, 0);
        expect(store.restoreCount, 0);
      },
    );
  }
  test(
    'dev failed refresh retains catalog and cannot enable store recovery',
    () async {
      store.installedPackage = 'app.nexlingo.dev';
      await ready();
      repository.catalogResult = billingFailure(BillingProblem.network);
      await cubit.load();
      expect(cubit.state.catalog, same(billingCatalog));
      expect(cubit.state.load, BillingLoad.failed);
      expect(cubit.state.problem, BillingProblem.network);
      expect(cubit.state.canRestore, false);
      await cubit.restore();
      expect(store.restoreCount, 0);
      repository.catalogResult = null;
      await cubit.load();
      expect(cubit.state.load, BillingLoad.preview);
      expect(cubit.state.problem, isNull);
    },
  );
  test(
    'store failure retains backend catalog with no purchasable offers',
    () async {
      await cubit.setAccount('1');
      store.isAvailable = false;
      await cubit.load();
      expect(cubit.state.catalog, same(billingCatalog));
      expect(cubit.state.load, BillingLoad.failed);
      expect(cubit.state.problem, BillingProblem.storeUnavailable);
      expect(cubit.state.canBuy(premiumProduct), false);
      store.isAvailable = true;
      await cubit.load();
      expect(cubit.state.load, BillingLoad.ready);
      expect(cubit.state.canBuy(premiumProduct), true);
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
      expect(events, ['plan']);
      expect(cubit.state.load, BillingLoad.unsupported);
      expect(cubit.state.plan, BillingPlan.basic);
      expect(cubit.state.problem, isNull);
      expect(cubit.state.canRestore, false);
      expect(cubit.state.canBuy(premiumProduct), false);
      await cubit.restore();
      await cubit.buy(premiumProduct);
      expect(store.packageCount, 0);
      expect(store.availableCount, 0);
      expect(store.controller.hasListener, false);
      expect(store.buyCount, 0);
      expect(store.restoreCount, 0);
    },
  );
  test(
    'unsupported platform plan error is recoverable without store APIs',
    () async {
      store.supported = false;
      repository.planResult = billingFailure(BillingProblem.network);
      await ready();
      expect(cubit.state.load, BillingLoad.unsupported);
      expect(cubit.state.problem, BillingProblem.refresh);
      repository.planResult = const Result.success(BillingPlan.premium);
      await cubit.load();
      expect(cubit.state.plan, BillingPlan.premium);
      expect(cubit.state.problem, isNull);
      expect(events, ['plan', 'plan']);
      expect(store.availableCount, 0);
    },
  );
}
