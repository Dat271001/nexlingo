import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import '../data/apple_billing_diagnostics.dart';
import '../domain/billing_models.dart';
import '../domain/billing_repository.dart';

enum BillingLoad {
  initial,
  backend,
  store,
  ready,
  preview,
  unsupported,
  failed,
}

enum BillingAction { idle, restoring, launching, waiting, verifying, pending }

enum BillingNotice {
  success,
  restored,
  noPurchases,
  pending,
  canceled,
  inactive,
}

final class BillingState {
  const BillingState({
    this.load = BillingLoad.initial,
    this.action = BillingAction.idle,
    this.catalog,
    this.offers = const [],
    this.plan,
    this.entitlements = const {},
    this.productId,
    this.problem,
    this.notice,
    this.noticeId = 0,
    this.planUnavailable = false,
    this.recoveryRequired = false,
    this.managing = false,
    this.purchaseSupported = true,
    this.preparing = false,
    this.storeCheckoutFailure = false,
    this.suppressProblemFeedback = false,
  });
  final BillingLoad load;
  final BillingAction action;
  final BillingCatalog? catalog;
  final List<StoreOffer> offers;
  final BillingPlan? plan;
  final Map<String, BillingEntitlement> entitlements;
  final String? productId;
  final BillingProblem? problem;
  final BillingNotice? notice;
  final int noticeId;
  final bool planUnavailable;
  final bool recoveryRequired, managing, purchaseSupported, preparing;
  final bool storeCheckoutFailure;
  final bool suppressProblemFeedback;
  bool get busy =>
      preparing ||
      action != BillingAction.idle && action != BillingAction.pending;
  bool canRequest(BillingProduct product) =>
      purchaseSupported &&
      offered(product) &&
      !busy &&
      !loading &&
      action != BillingAction.pending;
  bool get canRestore =>
      purchaseSupported &&
      (action == BillingAction.idle ||
          action == BillingAction.pending ||
          action == BillingAction.waiting);
  bool get loading =>
      load == BillingLoad.initial ||
      load == BillingLoad.backend ||
      load == BillingLoad.store;
  BillingEntitlement? get sandboxSubscription => entitlements.values
      .where(
        (e) =>
            e.sandbox &&
            e.entitled &&
            (e.expiresAt?.isAfter(DateTime.now()) ?? true),
      )
      .firstOrNull;
  BillingPlan? get displayedPlan {
    final test = sandboxSubscription;
    return test != null && test.plan.index > (plan?.index ?? -1)
        ? test.plan
        : plan;
  }

  BillingEntitlement? get subscription => entitlements.values
      .where(
        (e) =>
            e.plan == displayedPlan &&
            e.entitled &&
            (!e.sandbox || e == sandboxSubscription),
      )
      .firstOrNull;
  bool offered(BillingProduct product) =>
      !planUnavailable &&
      plan != null &&
      product.plan.index > displayedPlan!.index;
  bool canBuy(BillingProduct product) =>
      purchaseSupported &&
      offered(product) &&
      load == BillingLoad.ready &&
      !busy &&
      action != BillingAction.pending &&
      !recoveryRequired &&
      offers.any((o) => o.productId == product.id);
  BillingState copy({
    BillingLoad? load,
    BillingAction? action,
    BillingCatalog? catalog,
    List<StoreOffer>? offers,
    BillingPlan? plan,
    Map<String, BillingEntitlement>? entitlements,
    String? productId,
    BillingProblem? problem,
    BillingNotice? notice,
    int? noticeId,
    bool? planUnavailable,
    bool? recoveryRequired,
    bool? managing,
    bool? purchaseSupported,
    bool? preparing,
    bool storeCheckoutFailure = false,
    bool suppressProblemFeedback = false,
  }) => BillingState(
    load: load ?? this.load,
    action: action ?? this.action,
    catalog: catalog ?? this.catalog,
    offers: offers ?? this.offers,
    plan: plan ?? this.plan,
    entitlements: entitlements ?? this.entitlements,
    productId: productId ?? this.productId,
    problem: problem,
    notice: notice,
    noticeId: noticeId ?? this.noticeId,
    planUnavailable: planUnavailable ?? this.planUnavailable,
    recoveryRequired: recoveryRequired ?? this.recoveryRequired,
    managing: managing ?? this.managing,
    purchaseSupported: purchaseSupported ?? this.purchaseSupported,
    preparing: preparing ?? this.preparing,
    storeCheckoutFailure: storeCheckoutFailure,
    suppressProblemFeedback: suppressProblemFeedback,
  );
}

/// One account-owned listener survives route changes. Tokens stay only in memory.
final class BillingCubit extends Cubit<BillingState> {
  BillingCubit({
    required BillingRepository repository,
    required BillingStore store,
    this.currentSessionAccount,
  }) : _repository = repository,
       _store = store,
       super(const BillingState());
  final BillingRepository _repository;
  final BillingStore _store;
  final String? Function()? currentSessionAccount;
  Timer? _waitingTimer;

  StreamSubscription<List<StorePurchase>>? _subscription;
  Future<void> _activation = Future.value(), _tail = Future.value();
  String? _account;
  bool get hasVerifiedAppleSandbox =>
      _isApple &&
      !isClosed &&
      _account != null &&
      currentSessionAccount?.call() == _account &&
      state.sandboxSubscription != null;
  int _epoch = 0, _planRead = 0, _received = 0;
  bool _restoring = false, _loading = false, _restoreSucceeded = false;
  bool _backgroundRestore = false;
  bool _explicitRestore = false;
  bool _restoreVerified = false;
  bool get _isApple => defaultTargetPlatform == TargetPlatform.iOS;
  ({String product, int startedMs})? _checkout;
  final _seenTransactions = <String>{};
  final _conflicts = <String>{};
  bool get _needsRecovery => _failed.isNotEmpty || _conflicts.isNotEmpty;
  Future<BillingCatalog>? _catalogRequest;
  static const _storeTimeout = Duration(seconds: 25);

  Future<BillingCatalog> _catalog(int epoch) =>
      _catalogRequest ??= _repository.products().then(_unwrap).whenComplete(() {
        if (_active(epoch)) _catalogRequest = null;
      });

  @override
  void onChange(Change<BillingState> change) {
    super.onChange(change);
    final next = change.nextState;
    if (_isApple &&
        (change.currentState.load != next.load ||
            change.currentState.action != next.action ||
            next.problem != null)) {
      logAppleBilling('state', {
        'load': next.load.name,
        'action': next.action.name,
        if (next.problem != null) 'problem': next.problem!.name,
      });
    }
  }

  Future<void>? _planRequest;
  final _queued = <String>{}, _failed = <String>{};
  final _verifiedPurchases = <String, StorePurchase>{};
  bool _active(int epoch) => !isClosed && _account != null && epoch == _epoch;

  Future<void> setAccount(String? account) {
    if (_account == account || isClosed) return _activation;
    if (_isApple) {
      logAppleBilling('accountChanged', {'signedIn': account != null});
    }
    _waitingTimer?.cancel();
    _account = account;
    _conflicts.clear();
    _catalogRequest = null;
    final epoch = ++_epoch;
    _planRead++;
    _planRequest = null;
    _checkout = null;
    _seenTransactions.clear();
    _explicitRestore = _restoreVerified = _backgroundRestore = false;
    _restoring = false;
    _loading = false;
    _restoreSucceeded = false;
    _queued.clear();
    _failed.clear();
    _verifiedPurchases.clear();
    _tail = Future.value();
    _store.reset();
    emit(const BillingState());
    final previous = _subscription;
    _subscription = null;
    return _activation = _activate(epoch, previous);
  }

  Future<void> _activate(
    int epoch,
    StreamSubscription<List<StorePurchase>>? previous,
  ) async {
    await previous?.cancel();
    if (!_active(epoch)) return;
    if (!_store.supported) {
      emit(state.copy(load: BillingLoad.unsupported, purchaseSupported: false));
      return;
    }
    try {
      final package = await _store.packageName().timeout(_storeTimeout);
      if (!_active(epoch)) return;
      // These flavors browse the catalog, not the production purchase account.
      if (package.endsWith('.dev') || package.endsWith('.staging')) {
        emit(state.copy(purchaseSupported: false));
        return;
      }
      _subscription = _store.purchases.listen(
        (items) => _enqueue(items, epoch),
        onError: (Object _) {
          if (_active(epoch)) {
            _error(BillingProblem.storeUnavailable, recovery: true);
          }
        },
      );
      if (_isApple) {
        // Keep observing unfinished StoreKit transactions. Query current entitlements
        // on explicit restore or checkout, never claim history on every login.
        _restoreSucceeded = true;
        return;
      }
      _backgroundRestore = true;
      try {
        await _restore(epoch, silent: true);
      } finally {
        if (_active(epoch)) _backgroundRestore = false;
      }
    } on Object catch (error) {
      if (_active(epoch)) _error(_problem(error), recovery: true);
    }
  }

  void _enqueue(List<StorePurchase> items, int epoch) {
    if (!_active(epoch)) return;
    for (final purchase in items) {
      final identity = purchase.transactionId ?? purchase.token;
      final status = purchase.status;
      final phase = status == StorePurchaseStatus.restored
          ? StorePurchaseStatus.purchased
          : status;
      // A restored StoreKit 2 update can precede one requiring finish().
      // Only coalesce updates with the same completion obligation.
      final key = _isApple
          ? '${purchase.productId}:$identity:$phase:${purchase.needsCompletion}'
          : '${purchase.productId}:${purchase.token}:${status == StorePurchaseStatus.pending ? 'pending' : 'final'}';
      if (!_queued.add(key)) continue;
      _received++;
      final restore = _explicitRestore;
      final checkout = _checkout;
      final fresh =
          status == StorePurchaseStatus.purchased &&
          !purchase.isRenewal &&
          checkout != null &&
          checkout.product == purchase.productId &&
          (purchase.purchasedAtMs == null ||
              purchase.purchasedAtMs! >= checkout.startedMs);
      final first =
          !_isApple ||
          phase != StorePurchaseStatus.purchased ||
          _seenTransactions.add(identity);
      final fromCheckout =
          (fresh && first) ||
          (checkout != null &&
              (checkout.product == purchase.productId ||
                  purchase.productId.isEmpty) &&
              (status == StorePurchaseStatus.pending ||
                  status == StorePurchaseStatus.canceled ||
                  status == StorePurchaseStatus.error));
      if (fromCheckout) _waitingTimer?.cancel();
      if (fromCheckout && status != StorePurchaseStatus.pending) {
        _checkout = null;
      }
      // Stores can replay a purchase after login restore has already returned.
      // Capture intent before this event waits behind another verification.
      final automatic = !fromCheckout && !(_restoring && !_backgroundRestore);
      _tail = _tail.then((_) async {
        if (!_active(epoch)) return;
        try {
          await _process(
            purchase,
            epoch,
            interactive: !_isApple || fromCheckout,
            restore: restore,
            automatic: automatic,
          );
        } finally {
          if (_active(epoch)) _queued.remove(key);
        }
      });
    }
  }

  Future<void> _process(
    StorePurchase purchase,
    int epoch, {
    required bool interactive,
    required bool restore,
    required bool automatic,
  }) async {
    if (_isApple) {
      logAppleBilling('transaction', {
        'status': purchase.status.name,
        'automatic': automatic,
        'restore': restore,
      });
    }
    final silent = _isApple && !interactive && !restore;
    bool suppress(BillingProblem? problem) =>
        _backgroundRestore ||
        (automatic && problem == BillingProblem.otherAccount);
    final key =
        '${purchase.productId}:${purchase.transactionId ?? purchase.token}';
    final transactionKey = purchase.transactionId ?? key;
    if (automatic && _conflicts.contains(transactionKey)) return;
    switch (purchase.status) {
      case StorePurchaseStatus.pending:
        if (silent) return;
        _notify(
          BillingNotice.pending,
          action: BillingAction.pending,
          productId: purchase.productId,
        );
        return;
      case StorePurchaseStatus.canceled:
        if (silent) return;
        _notify(BillingNotice.canceled);
        return;
      case StorePurchaseStatus.error:
        _error(
          purchase.problem ?? BillingProblem.storeUnavailable,
          recovery: purchase.problem == BillingProblem.alreadyOwned,
          storeCheckoutFailure: !_isApple,
          suppressFeedback: suppress(purchase.problem),
        );
        return;
      case StorePurchaseStatus.purchased:
      case StorePurchaseStatus.restored:
        break;
    }
    emit(
      state.copy(
        action: BillingAction.verifying,
        productId: purchase.productId,
      ),
    );
    try {
      if (purchase.token.isEmpty) {
        throw const BillingException(BillingProblem.invalidPurchase);
      }
      final owner = purchase.storeAccountId;
      if (owner != null && owner.isNotEmpty) {
        final catalog = state.catalog ?? await _catalog(epoch);
        if (!_active(epoch)) return;
        if (owner.toLowerCase() != catalog.accountId.toLowerCase()) {
          // Do not post another account's signed transaction or finish it.
          if (_isApple) {
            logAppleBilling('ownership', {'result': 'accountMismatch'});
          }
          throw const BillingException(BillingProblem.otherAccount);
        }
      }
      // Credentials may change just before SessionBloc publishes the new account.
      if (currentSessionAccount case final session?) {
        if (session() != _account) {
          throw const BillingException(BillingProblem.refresh);
        }
      }
      final entitlement = _unwrap(await _repository.verify(purchase));
      if (!_active(epoch)) return;
      _conflicts.remove(transactionKey);
      emit(
        state.copy(
          entitlements: {
            for (final entry in state.entitlements.entries)
              if (!_isApple ||
                  !entitlement.entitled ||
                  entry.value.sandbox != entitlement.sandbox)
                entry.key: entry.value,
            purchase.productId: entitlement,
          },
        ),
      );
      if (!entitlement.canComplete) {
        _verifiedPurchases.remove(purchase.productId);
        _failed.remove(key);
        if (entitlement.state == 'PENDING') {
          if (silent) {
            emit(state.copy(action: BillingAction.idle));
          } else {
            _notify(BillingNotice.pending, action: BillingAction.pending);
          }
        } else {
          await _refreshPlan(epoch);
          if (_active(epoch)) {
            if (silent) {
              emit(state.copy(action: BillingAction.idle));
            } else {
              _notify(BillingNotice.inactive);
            }
          }
        }
        return;
      }
      _verifiedPurchases[purchase.productId] = purchase;
      if (purchase.needsCompletion) {
        try {
          await _store.complete(purchase).timeout(_storeTimeout);
        } on Object {
          throw const BillingException(BillingProblem.completion);
        }
      }
      if (!_active(epoch)) return;
      _failed.remove(key);
      await _refreshPlan(epoch, afterVerification: true);
      if (!_active(epoch)) return;
      if (interactive) {
        _notify(BillingNotice.success);
      } else {
        if (restore) _restoreVerified = true;
        emit(
          state.copy(
            action: _checkout == null
                ? BillingAction.idle
                : BillingAction.waiting,
            recoveryRequired: _needsRecovery,
          ),
        );
      }
    } on Object catch (error) {
      if (_active(epoch)) {
        final problem = _problem(error);
        if (problem == BillingProblem.otherAccount) {
          _failed.remove(key);
          _conflicts.add(transactionKey);
        } else {
          _failed.add(key);
        }
        _error(problem, recovery: true, suppressFeedback: suppress(problem));
      }
    }
  }

  Future<void> load() async {
    if (_account == null || isClosed || _loading) return;
    _loading = true;
    final epoch = _epoch;
    if (_store.supported) {
      emit(state.copy(load: BillingLoad.backend, planUnavailable: true));
    }
    await _activation;
    if (!_active(epoch)) return;
    try {
      // A quota outage must not prevent the catalog or localized prices from loading.
      await Future.wait([
        _refreshPlan(epoch).catchError((Object error) {
          if (_active(epoch)) _error(_problem(error), keepAction: true);
        }),
        if (_store.supported) _loadCatalog(epoch),
      ]);
    } finally {
      if (_active(epoch)) _loading = false;
    }
  }

  Future<void> _loadCatalog(int epoch) async {
    try {
      final catalog = await _catalog(epoch);
      if (!_active(epoch)) return;
      emit(state.copy(catalog: catalog, load: BillingLoad.store));
      final installedPackage = await _store.packageName().timeout(
        _storeTimeout,
      );
      if (!_active(epoch)) return;
      if (catalog.packageName != installedPackage) {
        if (installedPackage == '${catalog.packageName}.dev' ||
            installedPackage == '${catalog.packageName}.staging') {
          emit(
            state.copy(
              load: BillingLoad.preview,
              offers: const [],
              purchaseSupported: false,
            ),
          );
          return;
        }
        throw const BillingException(BillingProblem.configuration);
      }
      if (!await _store.available().timeout(_storeTimeout)) {
        throw const BillingException(BillingProblem.storeUnavailable);
      }
      if (!_active(epoch)) return;
      final offers = catalog.products.isEmpty
          ? <StoreOffer>[]
          : await _store.query(catalog.products).timeout(_storeTimeout);
      if (!_active(epoch)) return;
      emit(state.copy(offers: offers, load: BillingLoad.ready));
    } on Object catch (error) {
      if (_active(epoch)) {
        emit(state.copy(load: BillingLoad.failed));
        _error(_problem(error), keepAction: true);
      }
    }
  }

  Future<void> _refreshPlan(int epoch, {bool afterVerification = false}) {
    if (afterVerification) _planRequest = null;
    return _planRequest ??= _readPlan(epoch);
  }

  Future<void> _readPlan(int epoch) async {
    final read = ++_planRead;
    final result = await _repository.currentPlan().whenComplete(() {
      if (_active(epoch) && read == _planRead) _planRequest = null;
    });
    if (!_active(epoch) || read != _planRead) return;
    if (result.isFailure) {
      emit(state.copy(planUnavailable: true));
      throw const BillingException(BillingProblem.refresh);
    }
    emit(state.copy(plan: result.dataOrNull!, planUnavailable: false));
  }

  Future<void> restore() async {
    final epoch = _epoch;
    await _activation;
    if (!_active(epoch) || isClosed || !state.canRestore || !_store.supported) {
      return;
    }
    await _restore(epoch, silent: false);
  }

  Future<void> _restore(int epoch, {required bool silent}) async {
    if (_restoring || !_active(epoch)) return;
    _restoring = true;
    _explicitRestore = !silent;
    _restoreVerified = false;
    if (!_backgroundRestore) _conflicts.clear();
    if (!silent) {
      _waitingTimer?.cancel();
      _checkout = null;
    }
    _restoreSucceeded = false;
    final before = _received;
    emit(state.copy(action: BillingAction.restoring));
    try {
      if (!await _store.available().timeout(_storeTimeout)) {
        throw const BillingException(BillingProblem.storeUnavailable);
      }
      if (!_active(epoch)) return;
      await _store.restore().timeout(_storeTimeout);
      if (!_active(epoch)) return;
      // StoreKit 2 and Play publish the current entitlement batch before completing.
      // A different store account may have no current purchases to reconcile.
      if (_isApple && _received == before) _failed.clear();
      await _tail;
      if (!_active(epoch)) return;
      if (_conflicts.isNotEmpty &&
          !_backgroundRestore &&
          state.problem != BillingProblem.otherAccount) {
        _error(BillingProblem.otherAccount, recovery: true);
      }
      _restoreSucceeded = true;
      if (_isApple && !silent && _restoreVerified && !_needsRecovery) {
        _notify(BillingNotice.restored);
      } else if (_received == before && !silent) {
        await _refreshPlan(epoch);
        if (!_active(epoch)) return;
        _notify(BillingNotice.noPurchases);
      } else if (state.action == BillingAction.restoring) {
        emit(state.copy(action: BillingAction.idle));
      }
      emit(
        state.copy(
          recoveryRequired: _needsRecovery,
          problem: state.problem,
          suppressProblemFeedback: state.suppressProblemFeedback,
        ),
      );
    } on Object catch (error) {
      if (_active(epoch)) {
        _error(
          _problem(error),
          recovery: true,
          suppressFeedback: _backgroundRestore,
        );
      }
    } finally {
      if (_active(epoch)) {
        _restoring = false;
        _explicitRestore = false;
      }
    }
  }

  Future<void> checkout(BillingProduct product) async {
    if (!state.canRequest(product)) return;
    final epoch = _epoch;
    emit(state.copy(preparing: true, productId: product.id));
    try {
      if (state.load != BillingLoad.ready ||
          !state.offers.any((o) => o.productId == product.id)) {
        await load();
      }
      if (!_active(epoch)) return;
      if (state.load != BillingLoad.ready) return;
      if (!state.offers.any((o) => o.productId == product.id)) {
        _error(BillingProblem.unavailable, keepAction: true);
        return;
      }
      if (_isApple || !_restoreSucceeded || state.recoveryRequired) {
        await _restore(epoch, silent: true);
      }
    } finally {
      if (_active(epoch)) {
        emit(state.copy(preparing: false, problem: state.problem));
      }
    }
    if (_active(epoch) && state.canBuy(product)) await buy(product);
  }

  Future<void> buy(BillingProduct product) async {
    if (!state.canBuy(product) ||
        !_restoreSucceeded ||
        _restoring ||
        _account == null) {
      return;
    }
    if (_subscription == null) {
      _error(BillingProblem.storeUnavailable, recovery: true);
      return;
    }
    final epoch = _epoch;
    final received = _received;
    final offer = state.offers.firstWhere((o) => o.productId == product.id);
    final accountId = state.catalog!.accountId;
    StorePurchase? previous;
    if (!_isApple && state.plan == BillingPlan.premium) {
      final subscription = state.subscription;
      if (subscription != null) {
        previous = _verifiedPurchases[subscription.productId];
      }
      if (subscription != null && previous == null) {
        _error(BillingProblem.unavailable, recovery: true);
        return;
      }
    }
    emit(state.copy(action: BillingAction.launching, productId: product.id));
    var storeCheckoutStarted = false;
    try {
      // Prices can remain visible while Play's ProductDetails/offer token ages.
      // Refresh under the same purchase lock, then require the displayed terms.
      final offers = await _store
          .query(state.catalog!.products)
          .timeout(_storeTimeout);
      if (!_active(epoch) || received != _received) return;
      emit(state.copy(offers: offers));
      final fresh = offers
          .where((item) => item.productId == product.id)
          .firstOrNull;
      if (fresh == null) {
        throw const BillingException(BillingProblem.unavailable);
      }
      if (fresh.price != offer.price ||
          fresh.period != offer.period ||
          fresh.basePlanId != offer.basePlanId) {
        throw const BillingException(BillingProblem.offerChanged);
      }
      if (currentSessionAccount case final session?) {
        if (session() != _account) {
          throw const BillingException(BillingProblem.refresh);
        }
      }
      storeCheckoutStarted = true;
      _checkout = (
        product: product.id,
        startedMs: DateTime.now().millisecondsSinceEpoch,
      );
      final launched = await _store
          .buy(fresh, accountId, replacing: previous)
          .timeout(const Duration(minutes: 2));
      if (!_active(epoch) || received != _received) return;
      if (!launched) {
        throw const BillingException(BillingProblem.storeUnavailable);
      }
      emit(state.copy(action: BillingAction.waiting));
      if (_isApple) {
        _waitingTimer?.cancel();
        _waitingTimer = Timer(const Duration(minutes: 2), () {
          if (_active(epoch) && state.action == BillingAction.waiting) {
            // The store may still deliver a late result. Never relaunch automatically.
            _notify(
              BillingNotice.pending,
              action: BillingAction.pending,
              productId: product.id,
            );
          }
        });
      }
    } on Object catch (error) {
      if (_active(epoch) && received == _received) {
        _checkout = null;
        _error(
          _problem(error),
          storeCheckoutFailure: storeCheckoutStarted && !_isApple,
        );
      }
    }
  }

  Future<void> manage(Future<bool> Function(Uri) open) async {
    final catalog = state.catalog;
    final subscription = state.subscription;
    if (state.managing ||
        (!_isApple && (catalog == null || subscription == null))) {
      return;
    }
    final epoch = _epoch;
    emit(state.copy(managing: true));
    try {
      final uri = defaultTargetPlatform == TargetPlatform.iOS
          ? AppExternalLinks.appleSubscriptions
          : Uri.https('play.google.com', '/store/account/subscriptions', {
              'sku': subscription!.productId,
              'package': catalog!.packageName,
            });
      if (!await open(uri)) throw const BillingException(BillingProblem.link);
    } on Object {
      if (_active(epoch)) _error(BillingProblem.link, keepAction: true);
    } finally {
      if (_active(epoch)) emit(state.copy(managing: false));
    }
  }

  T _unwrap<T>(Result<T> result) {
    if (result.isSuccess) return result.dataOrNull as T;
    throw BillingException(
      result.failureOrNull?.cause is BillingProblem
          ? result.failureOrNull!.cause! as BillingProblem
          : BillingProblem.unknown,
    );
  }

  BillingProblem _problem(Object error) => error is BillingException
      ? error.problem
      : BillingProblem.storeUnavailable;
  void _notify(
    BillingNotice notice, {
    BillingAction action = BillingAction.idle,
    String? productId,
  }) => emit(
    state.copy(
      action: action,
      notice: notice,
      noticeId: state.noticeId + 1,
      productId: productId,
      recoveryRequired: _needsRecovery,
    ),
  );
  void _error(
    BillingProblem problem, {
    bool recovery = false,
    bool keepAction = false,
    bool storeCheckoutFailure = false,
    bool suppressFeedback = false,
  }) => emit(
    state.copy(
      action: keepAction ? state.action : BillingAction.idle,
      problem: problem,
      noticeId: state.noticeId + 1,
      recoveryRequired: recovery || state.recoveryRequired,
      storeCheckoutFailure: storeCheckoutFailure,
      suppressProblemFeedback: suppressFeedback,
    ),
  );

  @override
  Future<void> close() async {
    _epoch++;
    _waitingTimer?.cancel();
    _account = null;
    _seenTransactions.clear();
    _conflicts.clear();
    _checkout = null;
    _store.reset();
    final cancel = _subscription?.cancel();
    _queued.clear();
    _failed.clear();
    _verifiedPurchases.clear();
    final closing = super.close();
    await cancel;
    await closing;
  }
}
