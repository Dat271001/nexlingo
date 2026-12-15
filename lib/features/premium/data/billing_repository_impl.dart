import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import '../domain/billing_models.dart';
import '../domain/billing_repository.dart';
import 'apple_billing_diagnostics.dart';

final class BillingRepositoryImpl implements BillingRepository {
  BillingRepositoryImpl(
    this._dio,
    this._tokens, {
    TokenRefreshCoordinator? refreshCoordinator,
    this.useAppleEndpoints = false,
  }) : _refreshCoordinator = refreshCoordinator;
  final Dio _dio;
  final TokenManager _tokens;
  final TokenRefreshCoordinator? _refreshCoordinator;
  final bool useAppleEndpoints;

  String get _storeName => useAppleEndpoints ? 'APPLE' : 'GOOGLE';
  String get _productsPath => useAppleEndpoints
      ? '/api/v1/iap/apple/products'
      : '/api/v1/iap/google/products';
  String get _verifyPath => useAppleEndpoints
      ? '/api/v1/iap/apple/verify'
      : '/api/v1/iap/google/verify';

  Future<Result<T>> _call<T>(
    String path,
    T Function(Map<String, dynamic>) decode, {
    Map<String, String>? body,
  }) async {
    final revision = _tokens.sessionRevision;
    var accessToken = _tokens.accessToken;
    final watch = Stopwatch()..start();
    Response<Object?>? response;
    void diagnostic(String event, {Object? error}) {
      if (!useAppleEndpoints) return;
      final http = error is DioException ? error.response : response;
      final headers = error is DioException
          ? error.requestOptions.headers
          : http?.requestOptions.headers;
      final data = http?.data;
      logAppleBilling(event, {
        'host': Uri.tryParse(_dio.options.baseUrl)?.host,
        'endpoint': path,
        'status': http?.statusCode,
        'ms': watch.elapsedMilliseconds,
        'requestId': appleBillingErrorCode(
          headers?['X-Request-ID']?.toString(),
        ),
        if (error != null) 'type': error.runtimeType.toString(),
        if (error is DioException) 'transport': error.type.name,
        if (data is Map && data['code'] is int) 'code': data['code'],
      });
    }

    Future<Response<Object?>> send() {
      if (revision != _tokens.sessionRevision) {
        throw const StaleSessionRefreshException();
      }
      // Bind credentials to this account, including while Dio queues the request.
      return _dio.request<Object?>(
        path,
        data: body,
        options: Options(
          method: body == null ? 'GET' : 'POST',
          headers: {
            if (accessToken != null) 'authorization': 'Bearer $accessToken',
          },
          extra: {
            RequestExtraKeys.skipAuthentication: true,
            RequestExtraKeys.skipTokenRefresh: true,
          },
        ),
      );
    }

    try {
      try {
        response = await send();
      } on DioException catch (error) {
        final transient =
            body == null &&
            (const {
                  DioExceptionType.connectionTimeout,
                  DioExceptionType.receiveTimeout,
                  DioExceptionType.connectionError,
                  DioExceptionType.sendTimeout,
                }.contains(error.type) ||
                const {502, 503, 504}.contains(error.response?.statusCode));
        if (transient) {
          diagnostic('retryRead', error: error);
          await Future<void>.delayed(const Duration(milliseconds: 350));
          response = await send();
        } else {
          if (error.response?.statusCode != 401 ||
              _refreshCoordinator == null ||
              revision != _tokens.sessionRevision) {
            rethrow;
          }
          if (accessToken == _tokens.accessToken) {
            await _refreshCoordinator.refreshOnce();
          }
          accessToken = _tokens.accessToken;
          // Verify is idempotent for the same purchase token. Retry only this account.
          response = await send();
        }
      }
      if (revision != _tokens.sessionRevision) {
        throw const BillingException(BillingProblem.unknown);
      }
      final envelope = response.data! as Map<String, dynamic>;
      if (envelope['success'] != true) {
        throw const FormatException('Billing response not acknowledged');
      }
      final result = decode(envelope['data']! as Map<String, dynamic>);
      diagnostic('requestOk');
      return Result.success(result);
    } on Object catch (error) {
      diagnostic('requestFailed', error: error);
      final mapped = ExceptionMapper.toFailure(error);
      final data = error is DioException ? error.response?.data : null;
      final problem = switch (data is Map ? data['code'] : null) {
        7001 => BillingProblem.planNotFound,
        7004 => BillingProblem.invalidPurchase,
        7005 => BillingProblem.otherAccount,
        7006 || 'IAP_STORE_UNAVAILABLE' => BillingProblem.storeUnavailable,
        _ => switch (mapped.code) {
          AppErrorCode.networkUnavailable ||
          AppErrorCode.timeout ||
          AppErrorCode.server => BillingProblem.network,
          _ =>
            error is DioException && error.response?.statusCode == 503
                ? BillingProblem.storeUnavailable
                : BillingProblem.unknown,
        },
      };
      // Never retain a DioException containing a purchase token in UI state.
      return Result.failure(
        AppFailure(
          code: mapped.code,
          message: 'Billing request failed.',
          cause: problem,
        ),
      );
    }
  }

  @override
  Future<Result<BillingCatalog>> products() => _call(_productsPath, (json) {
    final packageName =
        (json[useAppleEndpoints ? 'bundleId' : 'packageName']) as String?;
    final accountId =
        (json[useAppleEndpoints ? 'appAccountToken' : 'obfuscatedAccountId'])
            as String?;
    final accountValid = useAppleEndpoints
        ? accountId != null &&
              RegExp(
                r'^[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12}$',
              ).hasMatch(accountId)
        : accountId != null && RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(accountId);
    if (packageName == null || packageName.trim().isEmpty || !accountValid) {
      throw const FormatException('Invalid billing account configuration');
    }
    final products = (json['products']! as List).map((value) {
      final item = value as Map<String, dynamic>;
      final id = item['productId']! as String;
      final days = item['durationDays']! as int;
      final plan = BillingPlan.parse(item['plan']! as String);
      if (id.isEmpty || days <= 0 || plan == BillingPlan.basic) {
        throw const FormatException('Invalid product');
      }
      return BillingProduct(
        id: id,
        plan: plan,
        durationDays: days,
        description: item['description'] as String? ?? '',
        tutorDailyLimit: item['tutorDailyLimit'] as int?,
      );
    }).toList();
    if (products.map((p) => p.id).toSet().length != products.length ||
        products.map((p) => p.plan).toSet().length != products.length) {
      throw const FormatException('Ambiguous catalog');
    }
    if (useAppleEndpoints) {
      logAppleBilling('catalog', {
        'host': Uri.tryParse(_dio.options.baseUrl)?.host,
        'bundleId': packageName,
        'products': [
          for (final product in products)
            {'plan': product.plan.name, 'productId': product.id},
        ],
      });
    }
    return BillingCatalog(
      packageName: packageName,
      accountId: accountId,
      products: List.unmodifiable(products),
    );
  });

  @override
  Future<Result<BillingEntitlement>> verify(StorePurchase purchase) => _call(
    _verifyPath,
    (json) {
      if (json['productId'] != purchase.productId ||
          json['store'] != _storeName) {
        throw const FormatException('Mismatched purchase');
      }
      const states = {
        'ACTIVE',
        'PENDING',
        'IN_GRACE_PERIOD',
        'CANCELED',
        'ON_HOLD',
        'PAUSED',
        'EXPIRED',
        'REVOKED',
        'REPLACED',
      };
      if (!states.contains(json['state']) ||
          json['entitled'] == true && json['plan'] == 'BASIC') {
        throw const FormatException('Invalid entitlement');
      }
      return BillingEntitlement(
        productId: json['productId']! as String,
        plan: BillingPlan.parse(json['plan']! as String),
        state: json['state']! as String,
        entitled: json['entitled']! as bool,
        autoRenewing: json['autoRenewing']! as bool,
        sandbox: useAppleEndpoints && json['environment'] == 'SANDBOX',
        expiresAt: json['expiresAt'] == null
            ? null
            : DateTime.parse(json['expiresAt']! as String),
      );
    },
    body: {
      'productId': purchase.productId,
      if (useAppleEndpoints) 'signedTransaction': purchase.token,
      if (!useAppleEndpoints) 'purchaseToken': purchase.token,
    },
  );

  @override
  Future<Result<BillingPlan>> currentPlan() => _call(
    '/api/v1/me/ai-usage',
    (json) => BillingPlan.parse(json['plan']! as String),
  );
}
