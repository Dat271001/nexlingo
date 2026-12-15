import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
  late DebugPrintCallback originalPrint;
  final logs = <String>[];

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
    originalPrint = debugPrint;
    logs.clear();
    debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
    client = _Client();
    store = AppleBillingStore(client: client);
    updates = StreamController<List<PurchaseDetails>>.broadcast();
    when(() => client.purchaseStream).thenAnswer((_) => updates.stream);
    when(
      () => client.buyNonConsumable(purchaseParam: any(named: 'purchaseParam')),
    ).thenAnswer((_) async => true);
    when(() => client.completePurchase(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    debugPrint = originalPrint;
    await updates.close();
  });

  test(
    'queries exact Apple IDs and keeps available localized prices',
    () async {
      const premium = BillingProduct(
        id: 'premium',
        plan: BillingPlan.premium,
        durationDays: 30,
        description: '',
      );
      const pro = BillingProduct(
        id: 'promax',
        plan: BillingPlan.proMax,
        durationDays: 30,
        description: '',
      );
      when(() => client.queryProductDetails({'premium', 'promax'})).thenAnswer(
        (_) async => ProductDetailsResponse(
          productDetails: [
            ProductDetails(
              id: 'premium',
              title: 'Premium',
              description: '',
              price: '9,99 €',
              rawPrice: 9.99,
              currencyCode: 'EUR',
            ),
          ],
          notFoundIDs: const ['promax'],
        ),
      );
      final offers = await store.query([premium, pro]);
      expect(offers.single.productId, 'premium');
      expect(offers.single.price, '9,99 €');
      expect(logs.join(), contains('"notFoundIds":["promax"]'));
      expect(logs.join(), contains('"price":"9,99 €"'));
    },
  );

  test(
    'logs availability and query errors without private error payloads',
    () async {
      when(() => client.isAvailable()).thenAnswer((_) async => false);
      expect(await store.available(), false);
      expect(logs.join(), contains('"available":false'));
      when(() => client.queryProductDetails({_product.id})).thenAnswer(
        (_) async => ProductDetailsResponse(
          productDetails: [],
          notFoundIDs: [_product.id],
          error: IAPError(
            source: 'app_store',
            code: 'storekit_error',
            message: 'private-receipt',
            details: {'token': 'private-token'},
          ),
        ),
      );
      await expectLater(
        store.query([_product]),
        throwsA(isA<BillingException>()),
      );
      expect(logs.join(), contains('storekit_error'));
      expect(logs.join(), isNot(contains('private-')));
      when(() => client.queryProductDetails({_product.id})).thenThrow(
        PlatformException(code: 'channel_error', message: 'private-account'),
      );
      await expectLater(
        store.query([_product]),
        throwsA(isA<PlatformException>()),
      );
      expect(logs.join(), contains('channel_error'));
      expect(logs.join(), isNot(contains('private-')));
    },
  );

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
    expect(offer.period, 'P1M');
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
          localVerificationData:
              '{"appAccountToken":"owner-value","transactionReason":"RENEWAL"}',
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
      expect(purchase.storeAccountId, 'owner-value');
      expect(purchase.isRenewal, true);
      expect(logs.join(), isNot(contains('owner-value')));
      await store.complete(purchase);
      verify(() => client.completePurchase(original)).called(1);
    },
  );
}
