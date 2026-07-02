import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';

@module
abstract class ServiceModule {
  SessionExpirationNotifier get sessionExpirationNotifier =>
      SessionExpirationNotifier();
}
