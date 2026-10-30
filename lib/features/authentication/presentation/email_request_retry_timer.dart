import 'dart:async';

import 'package:nexlingo/features/authentication/domain/entities/email_request_limit.dart';

final class EmailRequestRetryTimer {
  Timer? _timer;
  DateTime? _retryAt;

  bool get isBlocked => _retryAt?.isAfter(DateTime.now()) ?? false;

  void start(Object? cause, void Function() onAvailable) {
    dispose();
    _retryAt = cause is EmailRequestLimit ? cause.retryAt : null;
    if (!isBlocked) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isBlocked) {
        dispose();
        onAvailable();
      }
    });
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
