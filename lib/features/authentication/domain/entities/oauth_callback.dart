import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';

final class OAuthCallback {
  const OAuthCallback._(this.code, this.failure);
  final String? code;
  final OAuthFailure? failure;

  static bool isOAuthUri(Uri uri) =>
      uri.scheme == 'englishapp' &&
      uri.host == 'oauth2' &&
      uri.path == '/redirect';

  static OAuthCallback parse(String value) {
    try {
      final uri = Uri.parse(value);
      if (uri.scheme != 'englishapp' ||
          uri.host != 'oauth2' ||
          uri.path != '/redirect' ||
          uri.hasPort ||
          uri.userInfo.isNotEmpty ||
          uri.hasFragment) {
        return const OAuthCallback._(null, OAuthFailure.invalidCallback);
      }
      final codes = uri.queryParametersAll['code'];
      final errors = uri.queryParametersAll['error'];
      if (errors != null) {
        return OAuthCallback._(
          null,
          codes == null &&
                  errors.length == 1 &&
                  errors.single == 'account_locked'
              ? OAuthFailure.accountLocked
              : OAuthFailure.invalidCallback,
        );
      }
      if (codes == null ||
          codes.length != 1 ||
          !RegExp(
            r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
          ).hasMatch(codes.single)) {
        return const OAuthCallback._(null, OAuthFailure.invalidCallback);
      }
      return OAuthCallback._(codes.single.toLowerCase(), null);
    } on FormatException {
      return const OAuthCallback._(null, OAuthFailure.invalidCallback);
    }
  }
}
