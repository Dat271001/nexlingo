abstract interface class OAuthBrowser {
  Stream<void> get callbacks;

  /// Null means the user cancelled; callbacks are never written to disk.
  Future<String?> open();
  Future<bool> hasPendingCallback();
  Future<String?> takePendingCallback();
  Future<void> dispose();
}
