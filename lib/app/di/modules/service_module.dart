import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';

@module
abstract class ServiceModule {
  @lazySingleton
  SessionExpirationNotifier get sessionExpirationNotifier =>
      SessionExpirationNotifier();
}
