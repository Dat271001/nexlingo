import 'package:nexlingo/core/error/result.dart';
import 'billing_models.dart';

abstract interface class BillingRepository {
  Future<Result<BillingCatalog>> products();
  Future<Result<BillingEntitlement>> verify(StorePurchase purchase);
  Future<Result<BillingPlan>> currentPlan();
}

abstract interface class BillingStore {
  void reset();
  bool get supported;
  Stream<List<StorePurchase>> get purchases;
  Future<bool> available();
  Future<String> packageName();
  Future<List<StoreOffer>> query(List<BillingProduct> products);
  Future<bool> buy(
    StoreOffer offer,
    String accountId, {
    StorePurchase? replacing,
  });
  Future<void> restore();
  Future<void> complete(StorePurchase purchase);
}
