import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/features/premium/data/google_billing_store.dart';
import 'package:nexlingo/features/premium/domain/billing_models.dart';
import 'billing_fakes.dart';

class _Client extends Mock implements InAppPurchase {}

SubscriptionOfferDetailsWrapper _offer({
  String base = 'monthly',
  String? promo,
}) => SubscriptionOfferDetailsWrapper(
  basePlanId: base,
  offerId: promo,
  offerTags: const [],
  offerIdToken: 'offer-$base-${promo ?? 'base'}',
  pricingPhases: const [
    PricingPhaseWrapper(
      billingCycleCount: 0,
      billingPeriod: 'P1M',
      formattedPrice: '99.000 ₫',
      priceAmountMicros: 99000000000,
      priceCurrencyCode: 'VND',
      recurrenceMode: RecurrenceMode.infiniteRecurring,
    ),
  ],
);
List<GooglePlayProductDetails> _products(
  List<SubscriptionOfferDetailsWrapper> offers,
) => GooglePlayProductDetails.fromProductDetails(
  ProductDetailsWrapper(
    description: 'Google description',
    name: 'Premium',
    productId: 'premium',
    productType: ProductType.subs,
    title: 'Premium',
    subscriptionOfferDetails: offers,
  ),
);
GooglePlayPurchaseDetails _purchase({bool pending = false}) =>
    GooglePlayPurchaseDetails.fromPurchase(
      PurchaseWrapper(
        orderId: 'order-1',
        packageName: 'app.nexlingo',
        purchaseTime: 10,
        purchaseToken: 'server-token',
        signature: 'signature',
        products: const ['premium'],
        isAutoRenewing: true,
        originalJson: '{"not":"the token"}',
        isAcknowledged: false,
        purchaseState: pending
            ? PurchaseStateWrapper.pending
            : PurchaseStateWrapper.purchased,
      ),
    ).single;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Client client;
  late GoogleBillingStore store;
  late StreamController<List<PurchaseDetails>> updates;
  setUpAll(() {
    registerFallbackValue(
      PurchaseParam(productDetails: _products([_offer()]).single),
    );
    registerFallbackValue(_purchase());
  });
  setUp(() {
    client = _Client();
    store = GoogleBillingStore(client: client);
    updates = StreamController.broadcast();
    when(() => client.purchaseStream).thenAnswer((_) => updates.stream);
    when(() => client.restorePurchases()).thenAnswer((_) async {});
    when(() => client.completePurchase(any())).thenAnswer((_) async {});
    when(
      () => client.buyNonConsumable(purchaseParam: any(named: 'purchaseParam')),
    ).thenAnswer((_) async => true);
  });
  tearDown(() => updates.close());
  void queryReturns(List<ProductDetails> products) {
    when(() => client.queryProductDetails({'premium'})).thenAnswer(
      (_) async =>
          ProductDetailsResponse(productDetails: products, notFoundIDs: []),
    );
  }

  test(
    'uses Google price, base offer and obfuscated account, never promotional price',
    () async {
      queryReturns(_products([_offer(promo: 'trial'), _offer()]));
      final offers = await store.query([premiumProduct]);
      expect(offers.single.price, '99.000 ₫');
      expect(offers.single.period, 'P1M');
      expect(offers.single.basePlanId, 'monthly');
      await store.buy(offers.single, billingCatalog.accountId);
      final param =
          verify(
                () => client.buyNonConsumable(
                  purchaseParam: captureAny(named: 'purchaseParam'),
                ),
              ).captured.single
              as GooglePlayPurchaseParam;
      expect(param.applicationUserName, billingCatalog.accountId);
      expect(param.offerToken, 'offer-monthly-base');
      expect(param.changeSubscriptionParam, isNull);
    },
  );
  test(
    'multiple base plans and missing details are unavailable, not guessed',
    () async {
      queryReturns(_products([_offer(), _offer(base: 'annual')]));
      expect(await store.query([premiumProduct]), isEmpty);
      queryReturns([]);
      expect(await store.query([premiumProduct]), isEmpty);
      verifyNever(
        () =>
            client.buyNonConsumable(purchaseParam: any(named: 'purchaseParam')),
      );
    },
  );
  test(
    'purchase token is serverVerificationData and completion uses original object',
    () async {
      final original = _purchase();
      final first = store.purchases.first;
      updates.add([original]);
      final purchase = (await first).single;
      expect(purchase.token, 'server-token');
      expect(
        purchase.token,
        isNot(original.verificationData.localVerificationData),
      );
      await store.complete(purchase);
      verify(() => client.completePurchase(original)).called(1);
    },
  );
  test(
    'restore PENDING must not be mistaken for a paid restored purchase',
    () async {
      final original = _purchase(pending: true)
        ..status = PurchaseStatus.restored;
      final first = store.purchases.first;
      updates.add([original]);
      expect((await first).single.status, StorePurchaseStatus.pending);
      verifyNever(() => client.completePurchase(any()));
    },
  );
  test(
    'upgrade carries the actual restored Google purchase into replacement',
    () async {
      queryReturns(_products([_offer()]));
      final offers = await store.query([premiumProduct]);
      final original = _purchase()..status = PurchaseStatus.restored;
      final first = store.purchases.first;
      updates.add([original]);
      final previous = (await first).single;
      await store.buy(
        offers.single,
        billingCatalog.accountId,
        replacing: previous,
      );
      final param =
          verify(
                () => client.buyNonConsumable(
                  purchaseParam: captureAny(named: 'purchaseParam'),
                ),
              ).captured.single
              as GooglePlayPurchaseParam;
      expect(param.changeSubscriptionParam!.oldPurchaseDetails, same(original));
      expect(param.changeSubscriptionParam!.replacementMode, isNull);
    },
  );
  test('restore delegates without starting a new transaction', () async {
    await store.restore();
    verify(() => client.restorePurchases()).called(1);
    verifyNever(
      () => client.buyNonConsumable(purchaseParam: any(named: 'purchaseParam')),
    );
  });

  for (final (status, expected) in [
    (PurchaseStatus.canceled, StorePurchaseStatus.canceled),
    (PurchaseStatus.error, StorePurchaseStatus.error),
  ]) {
    test(
      'forwards $status even without Google native purchase details',
      () async {
        final batch = store.purchases.first;
        updates.add([
          PurchaseDetails(
            productID: '',
            verificationData: PurchaseVerificationData(
              localVerificationData: '',
              serverVerificationData: '',
              source: 'google_play',
            ),
            transactionDate: null,
            status: status,
          ),
        ]);
        expect((await batch).single.status, expected);
        verifyNever(() => client.completePurchase(any()));
      },
    );
  }

  test('account reset clears offers and native purchase tokens', () async {
    queryReturns(_products([_offer()]));
    final offer = (await store.query([premiumProduct])).single;
    final first = store.purchases.first;
    updates.add([_purchase()]);
    final purchase = (await first).single;
    store.reset();
    await expectLater(
      store.buy(offer, billingCatalog.accountId),
      throwsA(isA<BillingException>()),
    );
    await expectLater(
      store.complete(purchase),
      throwsA(isA<BillingException>()),
    );
    verifyNever(() => client.completePurchase(any()));
  });
  for (final (response, problem) in [
    (BillingResponse.itemUnavailable, BillingProblem.unavailable),
    (BillingResponse.itemAlreadyOwned, BillingProblem.alreadyOwned),
    (BillingResponse.networkError, BillingProblem.network),
    (BillingResponse.developerError, BillingProblem.configuration),
    (BillingResponse.error, BillingProblem.storeUnavailable),
  ]) {
    test(
      'maps $response from the native callback without losing its reason',
      () async {
        final result = store.purchases.first;
        updates.add([
          PurchaseDetails(
              productID: '',
              verificationData: PurchaseVerificationData(
                localVerificationData: '',
                serverVerificationData: '',
                source: 'google_play',
              ),
              transactionDate: null,
              status: PurchaseStatus.error,
            )
            ..error = IAPError(
              source: 'google_play',
              code: 'purchase_error',
              message: response.toString(),
            ),
        ]);
        final purchase = (await result).single;
        expect(purchase.problem, problem);
        expect(purchase.status, StorePurchaseStatus.error);
        verifyNever(() => client.completePurchase(any()));
      },
    );
  }

  test(
    'late catalog and stream from previous account cannot repopulate cache',
    () async {
      final gate = Completer<ProductDetailsResponse>();
      when(
        () => client.queryProductDetails({'premium'}),
      ).thenAnswer((_) => gate.future);
      final query = store.query([premiumProduct]);
      final staleBatch = store.purchases.first;
      store.reset();
      gate.complete(
        ProductDetailsResponse(
          productDetails: _products([_offer()]),
          notFoundIDs: [],
        ),
      );
      updates.add([_purchase()]);
      expect(await query, isEmpty);
      expect(await staleBatch, isEmpty);
      await expectLater(
        store.buy(billingOffers.first, billingCatalog.accountId),
        throwsA(isA<BillingException>()),
      );
      verifyNever(
        () =>
            client.buyNonConsumable(purchaseParam: any(named: 'purchaseParam')),
      );
    },
  );
}
