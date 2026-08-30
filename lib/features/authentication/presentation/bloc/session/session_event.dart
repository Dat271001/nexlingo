import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';

sealed class SessionEvent {
  const SessionEvent();
}

final class SessionRestorationRequested extends SessionEvent {
  const SessionRestorationRequested();
}

final class SessionAppIntroCompleted extends SessionEvent {
  const SessionAppIntroCompleted();
}

final class SessionAppIntroStarted extends SessionEvent {
  const SessionAppIntroStarted();
}

final class SessionAuthenticatedDetected extends SessionEvent {
  const SessionAuthenticatedDetected(this.user);

  final AuthenticatedUser user;
}

final class SessionOnboardingCompleted extends SessionEvent {
  const SessionOnboardingCompleted();
}

final class SessionAccountSetupAcknowledged extends SessionEvent {
  const SessionAccountSetupAcknowledged();
}

final class SessionAccountSetupRevalidated extends SessionEvent {
  const SessionAccountSetupRevalidated({
    required this.user,
    required this.generation,
    required this.result,
  });

  final AuthenticatedUser user;
  final int generation;
  final Result<AccountSetupDestination> result;
}

final class SessionOnboardingStatusRetryRequested extends SessionEvent {
  const SessionOnboardingStatusRetryRequested();
}

final class SessionLogoutRequested extends SessionEvent {
  const SessionLogoutRequested();
}

final class SessionExpiredDetected extends SessionEvent {
  const SessionExpiredDetected();
}

final class SessionUserUpdated extends SessionEvent {
  const SessionUserUpdated(this.user);

  final AuthenticatedUser user;
}
