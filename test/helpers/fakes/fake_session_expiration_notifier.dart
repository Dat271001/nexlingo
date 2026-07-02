import 'package:nexlingo/core/auth/session_expiration_notifier.dart';

final class FakeSessionExpirationNotifier extends SessionExpirationNotifier {
  int emitCount = 0;

  @override
  void notifyExpired() {
    super.notifyExpired();
    emitCount += 1;
  }
}
