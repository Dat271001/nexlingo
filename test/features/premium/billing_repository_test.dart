import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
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
  setUp(() {
    adapter = _Adapter();
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    tokens = TokenManager(FakeTokenStorage());
    repository = BillingRepositoryImpl(dio, tokens);
  });
  tearDown(() => dio.close(force: true));
  test('catalog maps documented identifiers without static price', () async {
    adapter.data = catalogJson;
    final result = await repository.products();
    expect(result.dataOrNull!.packageName, 'app.nexlingo');
    expect(result.dataOrNull!.accountId, 'f' * 64);
    expect(result.dataOrNull!.products.single.plan, BillingPlan.premium);
    expect(adapter.requests.single.path, '/api/v1/iap/google/products');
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
}
