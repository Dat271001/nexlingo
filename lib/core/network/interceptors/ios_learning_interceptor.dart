import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/config/platform_features.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/core/preferences/ai_sharing_consent.dart';

/// Installed on the authenticated iOS client only, after AuthInterceptor.
final class IosLearningInterceptor extends Interceptor {
  IosLearningInterceptor({
    required this.tokens,
    required this.consent,
    required this.hasVerifiedSandbox,
  });

  final TokenManager tokens;
  final AiSharingConsent consent;
  final bool Function() hasVerifiedSandbox;
  Future<bool?> Function()? ask;
  void Function()? onDenied;
  void Function()? onSaveError;

  static bool needsConsent(String method, String path) {
    if (method != 'POST') return false;
    return path == '/api/v1/tutor/conversations' ||
        RegExp(
          r'^/api/v1/tutor/conversations/\d+/(messages|attachments)$',
        ).hasMatch(path) ||
        path.startsWith('/api/v1/speaking-session/') ||
        path == '/api/v1/me/speaking-scenarios/suggest' ||
        path == '/api/v1/ipa/phonemes/practice' ||
        path ==
            '/api/v1/onboarding/placement-test/pronunciation/submit-answer' ||
        path == '/api/v1/final-test/pronunciation/submit-answer' ||
        RegExp(r'^/api/v1/final-test/\d+/complete$').hasMatch(path);
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!PlatformFeatures.isIosApp) {
      handler.next(options);
      return;
    }
    if (AuthInterceptor.isStale(options, tokens)) {
      handler.reject(AuthInterceptor.staleSession(options));
      return;
    }
    final account = tokens.currentTokenPair?.snapshot?.userId;
    if (needsConsent(options.method, options.uri.path)) {
      var allowed = false;
      if (account != null && account.isNotEmpty) {
        try {
          final refused = consent.choice(account) == false;
          allowed = await consent.request(account, () async {
            final decision = await ask?.call();
            if (AuthInterceptor.isStale(options, tokens) ||
                account != tokens.currentTokenPair?.snapshot?.userId) {
              return null;
            }
            return decision;
          });
          if (refused && !allowed) onDenied?.call();
        } on Object {
          onSaveError?.call();
        }
      }
      if (AuthInterceptor.isStale(options, tokens) ||
          account != tokens.currentTokenPair?.snapshot?.userId) {
        handler.reject(AuthInterceptor.staleSession(options));
        return;
      }
      if (!allowed || account == null || consent.choice(account) != true) {
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.cancel,
            message: 'AI data sharing is not enabled.',
          ),
        );
        return;
      }
    }
    const environment = 'X-NexLingo-Apple-Environment';
    options.headers.remove(environment);
    if (account != null && hasVerifiedSandbox()) {
      options.headers[environment] = 'SANDBOX';
    }
    handler.next(options);
  }
}
