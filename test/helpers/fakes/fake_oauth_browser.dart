import 'package:nexlingo/features/authentication/domain/repositories/oauth_browser.dart';

final class FakeOAuthBrowser implements OAuthBrowser {
  @override
  Stream<void> get callbacks => const Stream.empty();
  Future<String?> Function()? onOpen;
  String? pending;
  int openCount = 0;
  @override
  Future<String?> open() async {
    openCount++;
    return onOpen?.call();
  }

  @override
  Future<bool> hasPendingCallback() async => pending != null;
  @override
  Future<String?> takePendingCallback() async {
    final value = pending;
    pending = null;
    return value;
  }

  @override
  Future<void> dispose() async {}
}
