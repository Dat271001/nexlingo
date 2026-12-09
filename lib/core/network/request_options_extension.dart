abstract final class RequestExtraKeys {
  static const String skipAuthentication = 'skipAuthentication';
  static const String skipTokenRefresh = 'skipTokenRefresh';
  static const String hasBeenRetried = 'hasBeenRetried';
  static const String sessionRevision = 'originatingSessionRevision';
  static const String allowTokenRefreshRetry = 'allowTokenRefreshRetry';
}

abstract final class AuthenticationRequestExtras {
  static const publicAuth = <String, dynamic>{
    RequestExtraKeys.skipAuthentication: true,
    RequestExtraKeys.skipTokenRefresh: true,
  };

  static const logout = <String, dynamic>{
    RequestExtraKeys.skipTokenRefresh: true,
  };
}
