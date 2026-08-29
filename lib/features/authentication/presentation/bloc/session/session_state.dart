import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';

part 'session_state.freezed.dart';

@freezed
sealed class SessionState with _$SessionState {
  const factory SessionState.initial() = SessionInitial;

  const factory SessionState.restoring() = SessionRestoring;

  const factory SessionState.appIntroRequired() = SessionAppIntroRequired;

  const factory SessionState.onboardingRequired({
    @Default(false) bool isCompleting,
  }) = SessionOnboardingRequired;

  const factory SessionState.unauthenticated() = SessionUnauthenticated;

  const factory SessionState.authenticated({required AuthenticatedUser user}) =
      SessionAuthenticated;

  const factory SessionState.expired() = SessionExpired;
}
