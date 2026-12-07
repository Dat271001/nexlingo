import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../domain/billing_models.dart';
import '../domain/billing_repository.dart';

/// App Store implementation of the shared billing contract.
///
/// The backend supplies the product identifiers and account token. StoreKit
/// supplies the localized price and signed transaction; entitlement is never
/// granted from this class before server verification succeeds.
final class AppleBillingStore implements BillingStore {
  AppleBillingStore({InAppPurchase? client}) : _providedClient = client;

  final InAppPurchase? _providedClient;
  InAppPurchase get _client => _providedClient ?? InAppPurchase.instance;
  final _details = <String, ProductDetails>{};
  final _transactions = <String, PurchaseDetails>{};
  int _generation = 0;

  @override
  void reset() {
    _generation++;
    _details.clear();
    _transactions.clear();
  }

  @override
  bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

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
      return items
          .map((item) {
            final token = item.verificationData.serverVerificationData;
            _transactions['${item.productID}:$token'] = item;
            final status = switch (item.status) {
              PurchaseStatus.pending => StorePurchaseStatus.pending,
              PurchaseStatus.purchased => StorePurchaseStatus.purchased,
              PurchaseStatus.restored => StorePurchaseStatus.restored,
              PurchaseStatus.canceled => StorePurchaseStatus.canceled,
              PurchaseStatus.error => StorePurchaseStatus.error,
            };
            return StorePurchase(
              productId: item.productID,
              token: token,
              status: status,
              needsCompletion: item.pendingCompletePurchase,
              problem: item.error == null ? null : _problem(item.error!),
            );
          })
          .toList(growable: false);
    });
  }

  @override
  Future<List<StoreOffer>> query(List<BillingProduct> products) async {
    final generation = _generation;
    _details.clear();
    final response = await _client.queryProductDetails(
      products.map((product) => product.id).toSet(),
    );
    if (generation != _generation) return [];
    if (response.error != null) {
      throw BillingException(_problem(response.error!));
    }
    final byId = <String, ProductDetails>{
      for (final detail in response.productDetails) detail.id: detail,
    };
    final offers = <StoreOffer>[];
    for (final product in products) {
      final detail = byId[product.id];
      if (detail == null || detail.price.trim().isEmpty) continue;
      _details[detail.id] = detail;
      offers.add(
        StoreOffer(
          productId: detail.id,
          price: detail.price,
          // App Store does not expose a cross-platform ISO period through the
          // generic plugin. Duration is backend-owned, never a price guess.
          period: 'P${product.durationDays}D',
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
  }) {
    final details = _details[offer.productId];
    if (details == null || replacing != null) {
      throw const BillingException(BillingProblem.unavailable);
    }
    return _client.buyNonConsumable(
      purchaseParam: PurchaseParam(
        productDetails: details,
        applicationUserName: accountId,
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
    if (kDebugMode) {
      debugPrint('[Billing] App Store purchase failed: ${error.code}');
    }
    return BillingProblem.storeUnavailable;
  }
}
