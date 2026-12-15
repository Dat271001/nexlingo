import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/core/network/network_log_formatter.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/premium/data/billing_repository_impl.dart';
import 'package:nexlingo/features/premium/domain/billing_models.dart';
import '../../helpers/fakes/fake_token_storage.dart';
import 'billing_fakes.dart';

class _Adapter implements HttpClientAdapter {
  Object? data;
  int status = 200;
  final requests = <RequestOptions>[];
  Completer<void>? gate;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    await gate?.future;
    return ResponseBody.fromString(
      jsonEncode(status == 200 ? {'success': true, 'data': data} : data),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('billing credentials are redacted from debug logs', () {
    const formatter = NetworkLogFormatter();
    final formatted = formatter.body({
      'purchaseToken': 'private-token',
      'signedTransaction': 'private-jws',
      'originalTransactionId': 'private-original',
      'transactionId': 'private-transaction',
      'appAccountToken': 'private-owner',
      'obfuscatedAccountId': 'private-account',
      'serverVerificationData': 'private-server-data',
      'localVerificationData': 'private-local-data',
    });
    expect(formatted, isNot(contains('private-')));
  });
  late _Adapter adapter;
  late Dio dio;
  late TokenManager tokens;
  late BillingRepositoryImpl repository;
  late SessionExpirationNotifier expiration;
  late int refreshCount;
  Future<TokenPair> Function()? refreshOperation;
  const initialTokens = TokenPair(
    accessToken: 'access-a',
    refreshToken: 'refresh-a',
  );
  const refreshedTokens = TokenPair(
    accessToken: 'access-b',
    refreshToken: 'refresh-b',
  );
  final catalogJson = {
    'packageName': 'app.nexlingo',
    'obfuscatedAccountId': 'f' * 64,
    'products': [
      {
        'planId': 2,
        'plan': 'PREMIUM',
        'productId': 'premium',
        'durationDays': 30,
        'description': 'Server benefit',
      },
    ],
  };
  final entitlementJson = {
    'productId': 'premium',
    'plan': 'PREMIUM',
    'store': 'GOOGLE',
    'state': 'ACTIVE',
    'entitled': true,
    'autoRenewing': true,
    'expiresAt': '2026-11-14T10:00:00',
  };
  setUp(() async {
    adapter = _Adapter();
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    tokens = TokenManager(FakeTokenStorage());
    await tokens.establishSession(initialTokens);
    expiration = SessionExpirationNotifier();
    refreshCount = 0;
    refreshOperation = null;
    repository = BillingRepositoryImpl(
      dio,
      tokens,
      refreshCoordinator: TokenRefreshCoordinator(
        tokenManager: tokens,
        sessionExpirationNotifier: expiration,
        refresh: (_) async {
          refreshCount++;
          if (refreshOperation != null) return refreshOperation!();
          adapter.status = 200;
          return refreshedTokens;
        },
      ),
    );
  });
  tearDown(() async {
    dio.close(force: true);
    await expiration.dispose();
  });
  test('catalog maps documented identifiers without static price', () async {
    adapter.data = catalogJson;
    final result = await repository.products();
    expect(result.dataOrNull!.packageName, 'app.nexlingo');
    expect(result.dataOrNull!.accountId, 'f' * 64);
    expect(result.dataOrNull!.products.single.plan, BillingPlan.premium);
    expect(adapter.requests.single.path, '/api/v1/iap/google/products');
  });
  test('Apple catalog and verification use App Store contract', () async {
    final appleRepository = BillingRepositoryImpl(
      dio,
      tokens,
      refreshCoordinator: TokenRefreshCoordinator(
        tokenManager: tokens,
        sessionExpirationNotifier: expiration,
        refresh: (_) async => refreshedTokens,
      ),
      useAppleEndpoints: true,
    );
    adapter.data = {
      'bundleId': 'app.nexlingo',
      'appAccountToken': '00000000-0000-0000-0000-000000000000',
      'products': [
        {
          'plan': 'PREMIUM',
          'productId': 'premium.apple',
          'durationDays': 30,
          'description': 'App Store product',
        },
      ],
    };
    final catalog = await appleRepository.products();
    expect(catalog.dataOrNull!.packageName, 'app.nexlingo');
    expect(
      catalog.dataOrNull!.accountId,
      '00000000-0000-0000-0000-000000000000',
    );
    expect(adapter.requests.last.path, '/api/v1/iap/apple/products');

    adapter.data = {
      'productId': 'premium.apple',
      'store': 'APPLE',
      'environment': 'SANDBOX',
      'state': 'ACTIVE',
      'plan': 'PREMIUM',
      'entitled': true,
      'autoRenewing': true,
      'expiresAt': '2026-11-14T10:00:00',
    };
    final result = await appleRepository.verify(
      const StorePurchase(
        productId: 'premium.apple',
        token: 'signed-jws',
        status: StorePurchaseStatus.purchased,
      ),
    );
    expect(adapter.requests.last.path, '/api/v1/iap/apple/verify');
    expect(adapter.requests.last.data, {
      'productId': 'premium.apple',
      'signedTransaction': 'signed-jws',
    });
    expect(result.dataOrNull!.plan, BillingPlan.premium);
    expect(result.dataOrNull!.sandbox, isTrue);
  });
  test('verify sends only productId and server verification token', () async {
    adapter.data = entitlementJson;
    final result = await repository.verify(purchasedPremium);
    expect(adapter.requests.single.path, '/api/v1/iap/google/verify');
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.data, {
      'productId': 'premium',
      'purchaseToken': 'fake-token-premium',
    });
    expect(
      adapter.requests.single.extra[RequestExtraKeys.skipTokenRefresh],
      true,
    );
    expect(result.dataOrNull!.entitled, true);
    expect(result.dataOrNull!.expiresAt, DateTime(2026, 11, 14, 10));
  });
  for (final (code, problem) in [
    (7001, BillingProblem.planNotFound),
    (7004, BillingProblem.invalidPurchase),
    (7005, BillingProblem.otherAccount),
    (7006, BillingProblem.storeUnavailable),
  ]) {
    test('$code is typed without exposing token or backend message', () async {
      adapter.status = code == 7006 ? 503 : 400;
      adapter.data = {'code': code, 'message': 'private diagnostic'};
      final result = await repository.verify(purchasedPremium);
      expect(result.failureOrNull!.cause, problem);
      expect(result.failureOrNull.toString(), isNot(contains('fake-token')));
      expect(
        result.failureOrNull.toString(),
        isNot(contains('private diagnostic')),
      );
      expect(adapter.requests, hasLength(1));
    });
  }
  test(
    'transient reads retry once, transaction submission never retries on 503',
    () async {
      adapter.status = 503;
      expect((await repository.currentPlan()).isFailure, true);
      expect(adapter.requests, hasLength(2));
      expect((await repository.verify(purchasedPremium)).isFailure, true);
      expect(adapter.requests, hasLength(3));
    },
  );

  test('current plan uses existing ai-usage endpoint', () async {
    adapter.data = {'plan': 'PRO_MAX'};
    expect((await repository.currentPlan()).dataOrNull, BillingPlan.proMax);
    expect(adapter.requests.single.path, '/api/v1/me/ai-usage');
  });
  test('malformed entitlement is not success', () async {
    for (final replacement in [
      {'entitled': 'true'},
      {'productId': 'other'},
      {'store': 'APPLE'},
      {'plan': 'unknown'},
    ]) {
      adapter.data = {...entitlementJson, ...replacement};
      expect((await repository.verify(purchasedPremium)).isFailure, true);
    }
  });
  test('untrusted account id and duplicate products fail closed', () async {
    adapter.data = {
      ...catalogJson,
      'obfuscatedAccountId': 'email@example.test',
    };
    expect((await repository.products()).isFailure, true);
    adapter.data = {
      ...catalogJson,
      'products': [
        ...catalogJson['products']! as List,
        ...catalogJson['products']! as List,
      ],
    };
    expect((await repository.products()).isFailure, true);
  });
  test('response from a previous session is discarded', () async {
    adapter.data = entitlementJson;
    adapter.gate = Completer();
    final request = repository.verify(purchasedPremium);
    await tokens.clear();
    adapter.gate!.complete();
    expect((await request).isFailure, true);
  });

  test(
    'expired credentials refresh once and retry the same purchase token',
    () async {
      adapter.status = 401;
      adapter.data = entitlementJson;
      expect((await repository.verify(purchasedPremium)).isSuccess, true);
      expect(refreshCount, 1);
      expect(adapter.requests, hasLength(2));
      expect(
        adapter.requests.first.headers['authorization'],
        'Bearer access-a',
      );
      expect(adapter.requests.last.headers['authorization'], 'Bearer access-b');
      expect(adapter.requests.last.data, adapter.requests.first.data);
    },
  );

  test('repeated unauthorized response is not retried in a loop', () async {
    adapter.status = 401;
    adapter.data = {};
    refreshOperation = () async => refreshedTokens;
    expect((await repository.verify(purchasedPremium)).isFailure, true);
    expect(refreshCount, 1);
    expect(adapter.requests, hasLength(2));
  });

  test('changing account during refresh never replays the purchase', () async {
    adapter.status = 401;
    adapter.data = {};
    refreshOperation = () async {
      await tokens.establishSession(
        const TokenPair(
          accessToken: 'another-account',
          refreshToken: 'another-refresh',
        ),
      );
      return refreshedTokens;
    };
    expect((await repository.verify(purchasedPremium)).isFailure, true);
    expect(adapter.requests, hasLength(1));
    expect(tokens.accessToken, 'another-account');
  });

  test(
    'queued request cannot take credentials from a newly logged in account',
    () async {
      adapter.data = entitlementJson;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            await tokens.establishSession(
              const TokenPair(
                accessToken: 'another-account',
                refreshToken: 'another-refresh',
              ),
            );
            handler.next(options);
          },
        ),
      );
      dio.interceptors.add(AuthInterceptor(tokens));
      expect((await repository.verify(purchasedPremium)).isFailure, true);
      expect(
        adapter.requests.single.headers['authorization'],
        'Bearer access-a',
      );
      expect(refreshCount, 0);
    },
  );
}
