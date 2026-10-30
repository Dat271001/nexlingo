import 'dart:async';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/premium/domain/billing_models.dart';
import 'package:nexlingo/features/premium/domain/billing_repository.dart';

const premiumProduct = BillingProduct(
  id: 'premium',
  plan: BillingPlan.premium,
  durationDays: 30,
  description:
      'Gói cao cấp trong 1 tháng: không giới hạn lượt dùng AI, tự tạo tối đa 20 kịch bản luyện nói, 20 lượt nói mỗi phiên.',
);
const proProduct = BillingProduct(
  id: 'pro_max',
  plan: BillingPlan.proMax,
  durationDays: 30,
  description:
      'Toàn bộ quyền lợi Premium, cộng giáo viên theo dõi tiến độ, giao bài và nhận xét.',
);
final billingCatalog = BillingCatalog(
  packageName: 'app.nexlingo',
  accountId: 'a' * 64,
  products: const [premiumProduct, proProduct],
);
const billingOffers = [
  StoreOffer(productId: 'premium', price: '99.000 ₫', period: 'P1M'),
  StoreOffer(productId: 'pro_max', price: '199.000 ₫', period: 'P1M'),
];
const purchasedPremium = StorePurchase(
  productId: 'premium',
  token: 'fake-token-premium',
  status: StorePurchaseStatus.purchased,
  needsCompletion: true,
);
const restoredPremium = StorePurchase(
  productId: 'premium',
  token: 'fake-token-premium',
  status: StorePurchaseStatus.restored,
  needsCompletion: true,
);
const premiumEntitlement = BillingEntitlement(
  productId: 'premium',
  plan: BillingPlan.premium,
  state: 'ACTIVE',
  entitled: true,
  autoRenewing: true,
);
Result<T> billingFailure<T>(BillingProblem problem) => Result.failure(
  AppFailure(
    code: AppErrorCode.server,
    message: 'Billing unavailable',
    cause: problem,
  ),
);

class FakeBillingRepository implements BillingRepository {
  FakeBillingRepository(this.events);
  final List<String> events;
  BillingPlan plan = BillingPlan.basic;
  Result<BillingCatalog>? catalogResult;
  Result<BillingEntitlement>? verification;
  Result<BillingPlan>? planResult;
  Completer<Result<BillingCatalog>>? catalogGate;
  Completer<Result<BillingEntitlement>>? verifyGate;
  final verified = <StorePurchase>[];
  @override
  Future<Result<BillingCatalog>> products() async {
    events.add('products');
    return catalogGate != null
        ? catalogGate!.future
        : catalogResult ?? Result.success(billingCatalog);
  }

  @override
  Future<Result<BillingPlan>> currentPlan() async {
    events.add('plan');
    return planResult ?? Result.success(plan);
  }

  @override
  Future<Result<BillingEntitlement>> verify(StorePurchase purchase) async {
    events.add('verify');
    verified.add(purchase);
    final result = verifyGate != null
        ? await verifyGate!.future
        : verification ?? const Result.success(premiumEntitlement);
    if (result.dataOrNull?.entitled ?? false) plan = result.dataOrNull!.plan;
    return result;
  }
}

class FakeBillingStore implements BillingStore {
  FakeBillingStore(this.events);
  final List<String> events;
  final controller = StreamController<List<StorePurchase>>.broadcast();
  List<StorePurchase> restored = [];
  List<StoreOffer> offers = billingOffers;
  Completer<List<StoreOffer>>? queryGate;
  Completer<void>? restoreGate;
  final completed = <StorePurchase>[];
  bool isAvailable = true,
      failRestore = false,
      failComplete = false,
      launched = true;
  String installedPackage = 'app.nexlingo';
  int restoreCount = 0, buyCount = 0, resetCount = 0;
  int packageCount = 0, availableCount = 0;
  StorePurchase? replacement;
  Object? buyError;
  String? accountId;
  @override
  void reset() => resetCount++;
  @override
  bool supported = true;
  @override
  Stream<List<StorePurchase>> get purchases => controller.stream;
  @override
  Future<bool> available() async {
    availableCount++;
    return isAvailable;
  }

  @override
  Future<String> packageName() async {
    packageCount++;
    return installedPackage;
  }

  @override
  Future<List<StoreOffer>> query(List<BillingProduct> products) async {
    events.add('query');
    return queryGate != null ? queryGate!.future : offers;
  }

  @override
  Future<void> restore() async {
    events.add('restore');
    restoreCount++;
    if (restoreGate case final gate?) await gate.future;
    if (failRestore) {
      throw const BillingException(BillingProblem.storeUnavailable);
    }
    controller.add(restored);
  }

  @override
  Future<bool> buy(
    StoreOffer offer,
    String accountId, {
    StorePurchase? replacing,
  }) async {
    events.add('buy');
    buyCount++;
    this.accountId = accountId;
    replacement = replacing;
    if (buyError case final error?) throw error;
    return launched;
  }

  @override
  Future<void> complete(StorePurchase purchase) async {
    events.add('complete');
    if (failComplete) throw const BillingException(BillingProblem.completion);
    completed.add(purchase);
  }
}
