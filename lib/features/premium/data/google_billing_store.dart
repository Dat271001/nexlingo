import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../domain/billing_models.dart';
import '../domain/billing_repository.dart';

final class GoogleBillingStore implements BillingStore {
  GoogleBillingStore({InAppPurchase? client}) : _providedClient = client;
  final InAppPurchase? _providedClient;
  InAppPurchase get _client => _providedClient ?? InAppPurchase.instance;
  final _details = <String, GooglePlayProductDetails>{};
  final _transactions = <String, GooglePlayPurchaseDetails>{};
  int _generation = 0;

  @override
  void reset() {
    _generation++;
    _details.clear();
    _transactions.clear();
  }

  @override
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  @override
  Future<String> packageName() async =>
      (await PackageInfo.fromPlatform()).packageName;
  @override
  Future<bool> available() => _client.isAvailable();

  @override
  Stream<List<StorePurchase>> get purchases {
    final generation = _generation;
    return _client.purchaseStream.map((items) {
      if (generation != _generation) return <StorePurchase>[];
      return items.map((item) {
        final token = item.verificationData.serverVerificationData;
        if (item is GooglePlayPurchaseDetails) {
          _transactions['${item.productID}:$token'] = item;
        }
        // Android restore marks even unpaid purchases as restored. Preserve pending.
        // Cancellation/store failures can be plain PurchaseDetails with no product.
        final status = item.status == PurchaseStatus.canceled
            ? StorePurchaseStatus.canceled
            : item.error != null
            ? StorePurchaseStatus.error
            : item is GooglePlayPurchaseDetails &&
                  item.billingClientPurchase.purchaseState ==
                      PurchaseStateWrapper.pending
            ? StorePurchaseStatus.pending
            : switch (item.status) {
                PurchaseStatus.pending => StorePurchaseStatus.pending,
                PurchaseStatus.purchased => StorePurchaseStatus.purchased,
                PurchaseStatus.restored => StorePurchaseStatus.restored,
                PurchaseStatus.canceled => StorePurchaseStatus.canceled,
                PurchaseStatus.error => StorePurchaseStatus.error,
              };
        return StorePurchase(
          productId: item.productID,
          token: token,
          storeAccountId: item is GooglePlayPurchaseDetails
              ? item.billingClientPurchase.obfuscatedAccountId
              : null,
          purchasedAtMs: int.tryParse(item.transactionDate ?? ''),
          status: status,
          needsCompletion: item.pendingCompletePurchase,
          problem: item.error == null ? null : _problem(item.error!),
        );
      }).toList();
    });
  }

  @override
  Future<List<StoreOffer>> query(List<BillingProduct> products) async {
    final generation = _generation;
    _details.clear();
    final response = await _client.queryProductDetails(
      products.map((p) => p.id).toSet(),
    );
    if (generation != _generation) return [];
    if (response.error != null) {
      throw BillingException(_problem(response.error!));
    }
    _details.clear();
    final offers = <StoreOffer>[];
    for (final product in products) {
      final candidates = response.productDetails
          .whereType<GooglePlayProductDetails>()
          .where((p) {
            if (p.id != product.id || p.subscriptionIndex == null) return false;
            final offer = p
                .productDetails
                .subscriptionOfferDetails![p.subscriptionIndex!];
            return offer.offerId == null &&
                offer.offerIdToken.isNotEmpty &&
                offer.installmentPlanDetails == null &&
                offer.pricingPhases.length == 1 &&
                RegExp(
                  r'^P[1-9][0-9]*[DWMY]$',
                ).hasMatch(offer.pricingPhases.single.billingPeriod) &&
                offer.pricingPhases.single.recurrenceMode ==
                    RecurrenceMode.infiniteRecurring;
          })
          .toList();
      // The API does not identify a base plan: never guess between multiple offers.
      if (candidates.length != 1) continue;
      final item = candidates.single;
      final phase = item
          .productDetails
          .subscriptionOfferDetails![item.subscriptionIndex!]
          .pricingPhases
          .single;
      _details[item.id] = item;
      offers.add(
        StoreOffer(
          productId: item.id,
          price: item.price,
          period: phase.billingPeriod,
          basePlanId: item
              .productDetails
              .subscriptionOfferDetails![item.subscriptionIndex!]
              .basePlanId,
        ),
      );
    }
    return offers;
  }

  @override
  Future<bool> buy(
    StoreOffer offer,
    String accountId, {
    StorePurchase? replacing,
  }) async {
    final details = _details[offer.productId];
    if (details == null) {
      throw const BillingException(BillingProblem.unavailable);
    }
    final previous = replacing == null
        ? null
        : _transactions['${replacing.productId}:${replacing.token}'];
    if (replacing != null && previous == null) {
      throw const BillingException(BillingProblem.unavailable);
    }
    return _client.buyNonConsumable(
      purchaseParam: GooglePlayPurchaseParam(
        productDetails: details,
        applicationUserName: accountId,
        offerToken: details.offerToken,
        changeSubscriptionParam: previous == null
            ? null
            : ChangeSubscriptionParam(oldPurchaseDetails: previous),
      ),
    );
  }

  @override
  Future<void> restore() => _client.restorePurchases();
  @override
  Future<void> complete(StorePurchase purchase) async {
    final details = _transactions['${purchase.productId}:${purchase.token}'];
    if (details == null) {
      throw const BillingException(BillingProblem.completion);
    }
    await _client.completePurchase(details);
  }

  static BillingProblem _problem(IAPError error) {
    // This plugin reports BillingResponse.toString() in IAPError.message.
    // Never display/debug-log raw payloads or purchase tokens.
    final response = BillingResponse.values
        .where((value) => value.toString() == error.message)
        .firstOrNull;
    final problem = switch (response) {
      BillingResponse.itemUnavailable => BillingProblem.unavailable,
      BillingResponse.itemAlreadyOwned => BillingProblem.alreadyOwned,
      BillingResponse.developerError => BillingProblem.configuration,
      BillingResponse.networkError => BillingProblem.network,
      _ => BillingProblem.storeUnavailable,
    };
    if (kDebugMode) {
      debugPrint('[Billing] store response=$response problem=${problem.name}');
    }
    return problem;
  }
}
