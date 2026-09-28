enum OAuthFailure implements Exception {
  expired,
  accountLocked,
  invalidCallback,
  unavailable;

  static OAuthFailure? fromBackendCode(Object? code) => switch (code) {
    3003 || '3003' || 'INVALID_OAUTH2_CODE' => expired,
    1002 || '1002' || 'ACCOUNT_LOCKED' => accountLocked,
    _ => null,
  };
}
