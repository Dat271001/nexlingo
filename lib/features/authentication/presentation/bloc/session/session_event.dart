import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';

sealed class SessionEvent {
  const SessionEvent();
}

final class SessionRestorationRequested extends SessionEvent {
  const SessionRestorationRequested();
}

/// A user-initiated OAuth callback resumes Login without restoring an old account.
final class SessionLoginRequested extends SessionEvent {
  const SessionLoginRequested();
}

final class SessionAppIntroCompleted extends SessionEvent {
  const SessionAppIntroCompleted();
}

final class SessionAppIntroStarted extends SessionEvent {
  const SessionAppIntroStarted();
}

final class SessionAuthenticatedDetected extends SessionEvent {
  const SessionAuthenticatedDetected(this.user, {this.snapshot});

  final AuthenticatedUser user;
  final SessionSnapshot? snapshot;
}

final class SessionDestinationMounted extends SessionEvent {
  const SessionDestinationMounted();
}

final class SessionOnboardingCompleted extends SessionEvent {
  const SessionOnboardingCompleted();
}

final class SessionAccountSetupAcknowledged extends SessionEvent {
  const SessionAccountSetupAcknowledged();
}

final class SessionRoadmapRetryRequested extends SessionEvent {
  const SessionRoadmapRetryRequested();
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
