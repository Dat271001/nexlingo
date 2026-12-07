import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/features/premium/data/apple_billing_store.dart';
import 'package:nexlingo/features/premium/domain/billing_models.dart';

class _Client extends Mock implements InAppPurchase {}

const _product = BillingProduct(
  id: 'premium.apple',
  plan: BillingPlan.premium,
  durationDays: 30,
  description: 'Premium App Store product',
);

void main() {
  late _Client client;
  late AppleBillingStore store;
  late StreamController<List<PurchaseDetails>> updates;

  setUpAll(() {
    registerFallbackValue(
      PurchaseParam(
        productDetails: ProductDetails(
          id: _product.id,
          title: 'Premium',
          description: 'Premium',
          price: '€9.99',
          rawPrice: 9.99,
          currencyCode: 'EUR',
        ),
      ),
    );
    registerFallbackValue(
      PurchaseDetails(
        productID: _product.id,
        verificationData: PurchaseVerificationData(
          localVerificationData: 'local',
          serverVerificationData: 'signed-jws',
          source: 'app_store',
        ),
        transactionDate: null,
        status: PurchaseStatus.purchased,
      ),
    );
  });

  setUp(() {
    client = _Client();
    store = AppleBillingStore(client: client);
    updates = StreamController<List<PurchaseDetails>>.broadcast();
    when(() => client.purchaseStream).thenAnswer((_) => updates.stream);
    when(
      () => client.buyNonConsumable(purchaseParam: any(named: 'purchaseParam')),
    ).thenAnswer((_) async => true);
    when(() => client.completePurchase(any())).thenAnswer((_) async {});
  });

  tearDown(() => updates.close());

  test('uses localized App Store price and backend account token', () async {
    when(() => client.queryProductDetails({_product.id})).thenAnswer(
      (_) async => ProductDetailsResponse(
        productDetails: [
          ProductDetails(
            id: _product.id,
            title: 'Premium',
            description: 'Premium',
            price: '€9.99',
            rawPrice: 9.99,
            currencyCode: 'EUR',
          ),
        ],
        notFoundIDs: const [],
      ),
    );

    final offer = (await store.query([_product])).single;
    expect(offer.price, '€9.99');
    expect(offer.period, 'P30D');
    await store.buy(offer, '00000000-0000-0000-0000-000000000000');

    final param =
        verify(
              () => client.buyNonConsumable(
                purchaseParam: captureAny(named: 'purchaseParam'),
              ),
            ).captured.single
            as PurchaseParam;
    expect(param.applicationUserName, '00000000-0000-0000-0000-000000000000');
  });

  test(
    'maps StoreKit signed transaction and completes the original purchase',
    () async {
      final original = PurchaseDetails(
        productID: _product.id,
        verificationData: PurchaseVerificationData(
          localVerificationData: 'local',
          serverVerificationData: 'signed-jws',
          source: 'app_store',
        ),
        transactionDate: null,
        status: PurchaseStatus.purchased,
      );
      final first = store.purchases.first;
      updates.add([original]);
      final purchase = (await first).single;
      expect(purchase.token, 'signed-jws');
      await store.complete(purchase);
      verify(() => client.completePurchase(original)).called(1);
    },
  );
}
