import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/result.dart';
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
  BillingEntitlement? get subscription => entitlements.values
      .where((e) => e.plan == plan && e.entitled)
      .firstOrNull;
  bool offered(BillingProduct product) =>
      plan != null && product.plan.index > plan!.index;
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
  }) : _repository = repository,
       _store = store,
       super(const BillingState());
  final BillingRepository _repository;
  final BillingStore _store;
  StreamSubscription<List<StorePurchase>>? _subscription;
  Future<void> _activation = Future.value(), _tail = Future.value();
  String? _account;
  int _epoch = 0, _planRead = 0, _received = 0;
  bool _restoring = false, _loading = false, _restoreSucceeded = false;
  bool _backgroundRestore = false;
  bool _explicitRestore = false;
  bool _restoreVerified = false;
  bool get _isApple => defaultTargetPlatform == TargetPlatform.iOS;
  ({String product, int startedMs})? _checkout;
  final _seenTransactions = <String>{};
  Future<void>? _planRequest;
  final _queued = <String>{}, _failed = <String>{};
  final _verifiedPurchases = <String, StorePurchase>{};
  bool _active(int epoch) => !isClosed && _account != null && epoch == _epoch;

  Future<void> setAccount(String? account) {
    if (_account == account || isClosed) return _activation;
    _account = account;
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
      final package = await _store.packageName();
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
      final interactive =
          !_isApple ||
          (fresh && first) ||
          (checkout?.product == purchase.productId &&
              (status == StorePurchaseStatus.pending ||
                  status == StorePurchaseStatus.canceled ||
                  status == StorePurchaseStatus.error));
      if (_isApple && interactive && status != StorePurchaseStatus.pending) {
        _checkout = null;
      }
      _tail = _tail.then((_) async {
        if (!_active(epoch)) return;
        try {
          await _process(
            purchase,
            epoch,
            interactive: interactive,
            restore: restore,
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
  }) async {
    final silent = _isApple && !interactive && !restore;
    final key = '${purchase.productId}:${purchase.token}';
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
          suppressFeedback: _backgroundRestore,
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
      final entitlement = _unwrap(await _repository.verify(purchase));
      if (!_active(epoch)) return;
      emit(
        state.copy(
          entitlements: {
            ...state.entitlements,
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
          await _store.complete(purchase);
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
            recoveryRequired: _failed.isNotEmpty,
          ),
        );
      }
    } on Object catch (error) {
      if (_active(epoch)) {
        _failed.add(key);
        _error(
          _problem(error),
          recovery: true,
          suppressFeedback: _backgroundRestore,
        );
      }
    }
  }

  Future<void> load() async {
    if (_account == null || isClosed || _loading) return;
    _loading = true;
    final epoch = _epoch;
    if (_store.supported) emit(state.copy(load: BillingLoad.backend));
    final planRead = _planRead;
    await _activation;
    if (!_active(epoch)) return;
    if (!_store.supported) {
      try {
        await _refreshPlan(epoch);
      } on Object catch (error) {
        if (_active(epoch)) _error(_problem(error), keepAction: true);
      } finally {
        if (_active(epoch)) _loading = false;
      }
      return;
    }
    try {
      if (!_isApple || planRead == _planRead || state.plan == null) {
        await _refreshPlan(epoch);
      }
      if (!_active(epoch)) return;
      final catalog = _unwrap(await _repository.products());
      if (!_active(epoch)) return;
      emit(state.copy(catalog: catalog, load: BillingLoad.store));
      final installedPackage = await _store.packageName();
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
      if (!await _store.available()) {
        throw const BillingException(BillingProblem.storeUnavailable);
      }
      if (!_active(epoch)) return;
      final offers = catalog.products.isEmpty
          ? <StoreOffer>[]
          : await _store.query(catalog.products);
      if (!_active(epoch)) return;
      emit(state.copy(offers: offers, load: BillingLoad.ready));
    } on Object catch (error) {
      if (_active(epoch)) {
        emit(state.copy(load: BillingLoad.failed));
        _error(_problem(error), keepAction: true);
      }
    } finally {
      if (_active(epoch)) _loading = false;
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
    if (result.isFailure) throw const BillingException(BillingProblem.refresh);
    emit(state.copy(plan: result.dataOrNull!));
  }

  Future<void> restore() async {
    await _activation;
    if (_account == null ||
        isClosed ||
        !state.canRestore ||
        !_store.supported) {
      return;
    }
    await _restore(_epoch, silent: false);
  }

  Future<void> _restore(int epoch, {required bool silent}) async {
    if (_restoring || !_active(epoch)) return;
    _restoring = true;
    _explicitRestore = !silent;
    _restoreVerified = false;
    if (!silent) _checkout = null;
    _restoreSucceeded = false;
    final before = _received;
    emit(state.copy(action: BillingAction.restoring));
    try {
      if (!await _store.available()) {
        throw const BillingException(BillingProblem.storeUnavailable);
      }
      if (!_active(epoch)) return;
      await _store.restore();
      // Android publishes the restore batch before restorePurchases completes.
      await _tail;
      if (!_active(epoch)) return;
      _restoreSucceeded = true;
      if (_isApple && !silent && _restoreVerified && _failed.isEmpty) {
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
          recoveryRequired: _failed.isNotEmpty,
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
      if (!_restoreSucceeded || state.recoveryRequired) {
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
    final epoch = _epoch;
    final received = _received;
    final offer = state.offers.firstWhere((o) => o.productId == product.id);
    final accountId = state.catalog!.accountId;
    StorePurchase? previous;
    if (state.plan == BillingPlan.premium) {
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
      final offers = await _store.query(state.catalog!.products);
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
      storeCheckoutStarted = true;
      if (_isApple) {
        _checkout = (
          product: product.id,
          startedMs: DateTime.now().millisecondsSinceEpoch,
        );
      }
      final launched = await _store.buy(fresh, accountId, replacing: previous);
      if (!_active(epoch) || received != _received) return;
      if (!launched) {
        throw const BillingException(BillingProblem.storeUnavailable);
      }
      emit(state.copy(action: BillingAction.waiting));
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
    if (catalog == null || subscription == null || state.managing) return;
    final epoch = _epoch;
    emit(state.copy(managing: true));
    try {
      final uri = defaultTargetPlatform == TargetPlatform.iOS
          ? Uri.parse('https://apps.apple.com/account/subscriptions')
          : Uri.https('play.google.com', '/store/account/subscriptions', {
              'sku': subscription.productId,
              'package': catalog.packageName,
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
      recoveryRequired: _failed.isNotEmpty,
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
    _account = null;
    _seenTransactions.clear();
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
