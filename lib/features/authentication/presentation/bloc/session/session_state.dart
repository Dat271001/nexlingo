import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';

part 'session_state.freezed.dart';

@freezed
sealed class SessionState with _$SessionState {
  const factory SessionState.initial() = SessionInitial;

  const factory SessionState.restoring() = SessionRestoring;

  const factory SessionState.restorationFailure({required AppFailure failure}) =
      SessionRestorationFailure;

  const factory SessionState.appIntroRequired({
    @Default(false) bool hasStarted,
    @Default(false) bool isStarting,
    @Default(false) bool isCompleting,
  }) = SessionAppIntroRequired;

  const factory SessionState.onboardingResolving({
    required AuthenticatedUser user,
  }) = SessionOnboardingResolving;

  const factory SessionState.onboardingRequired({
    required AuthenticatedUser user,
    required AccountSetupDestination destination,
    @Default(false) bool isCompleting,
  }) = SessionOnboardingRequired;

  const factory SessionState.onboardingStatusFailure({
    required AuthenticatedUser user,
    required AppFailure failure,
    OnboardingStatus? status,
  }) = SessionOnboardingStatusFailure;

  const factory SessionState.unauthenticated() = SessionUnauthenticated;

  const factory SessionState.authenticated({
    required AuthenticatedUser user,
    @Default(false) bool isDeletingAccount,
    AppFailure? accountDeletionFailure,
  }) = SessionAuthenticated;

  const factory SessionState.expired() = SessionExpired;
}
