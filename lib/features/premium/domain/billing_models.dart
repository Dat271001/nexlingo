enum BillingPlan {
  basic('BASIC'),
  premium('PREMIUM'),
  proMax('PRO_MAX');

  const BillingPlan(this.value);
  final String value;
  static BillingPlan parse(String value) =>
      values.firstWhere((p) => p.value == value);
}

enum BillingProblem {
  unavailable,
  network,
  invalidPurchase,
  otherAccount,
  storeUnavailable,
  planNotFound,
  configuration,
  unknown,
  link,
  refresh,
  completion,
  offerChanged,
  alreadyOwned,
}

final class BillingException implements Exception {
  const BillingException(this.problem);
  final BillingProblem problem;
}

final class BillingProduct {
  const BillingProduct({
    required this.id,
    required this.plan,
    required this.durationDays,
    required this.description,
    this.tutorDailyLimit,
  });
  final String id, description;
  final BillingPlan plan;
  final int durationDays;
  final int? tutorDailyLimit;
}

final class BillingCatalog {
  const BillingCatalog({
    required this.packageName,
    required this.accountId,
    required this.products,
  });
  final String packageName, accountId;
  final List<BillingProduct> products;
}

final class StoreOffer {
  const StoreOffer({
    required this.productId,
    required this.price,
    required this.period,
    this.basePlanId,
  });
  final String productId, price;
  // ISO 8601 period reported by Google, never inferred from a backend price.
  final String period;
  final String? basePlanId;
}

enum StorePurchaseStatus { pending, purchased, restored, canceled, error }

final class StorePurchase {
  const StorePurchase({
    required this.productId,
    required this.token,
    required this.status,
    this.transactionId,
    this.storeAccountId,
    this.purchasedAtMs,
    this.isRenewal = false,
    this.needsCompletion = false,
    this.problem,
  });
  final String productId, token;
  final String? transactionId;
  // For rejecting cross-account callbacks only. Server verification grants entitlement.
  final String? storeAccountId;
  final int? purchasedAtMs;
  final bool isRenewal;
  final StorePurchaseStatus status;
  final bool needsCompletion;
  final BillingProblem? problem;
}

final class BillingEntitlement {
  const BillingEntitlement({
    required this.productId,
    required this.plan,
    required this.state,
    required this.entitled,
    required this.autoRenewing,
    this.expiresAt,
    this.sandbox = false,
  });
  final String productId, state;
  final BillingPlan plan;
  final bool entitled, autoRenewing, sandbox;
  final DateTime? expiresAt;
  bool get canComplete => entitled && state != 'PENDING';
}
