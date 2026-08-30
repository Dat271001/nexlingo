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

final class SessionAuthenticatedDetected extends SessionEvent {
  const SessionAuthenticatedDetected(this.user);

  final AuthenticatedUser user;
}

final class SessionOnboardingCompleted extends SessionEvent {
  const SessionOnboardingCompleted();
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
