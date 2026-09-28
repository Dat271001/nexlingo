import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';

enum LoginStatus { initial, loading, success, failure }

enum OAuthPhase {
  idle,
  openingBrowser,
  waitingForCallback,
  exchangingCode,
  authenticated,
  cancelled,
  failure,
}

final class LoginState {
  const LoginState({
    required this.status,
    required this.obscurePassword,
    required this.wasSubmitted,
    this.failure,
    this.user,
    this.snapshot,
    this.oauthPhase = OAuthPhase.idle,
  });

  const LoginState.initial()
    : status = LoginStatus.initial,
      obscurePassword = true,
      wasSubmitted = false,
      failure = null,
      user = null,
      snapshot = null,
      oauthPhase = OAuthPhase.idle;

  final OAuthPhase oauthPhase;
  bool get isBusy =>
      status == LoginStatus.loading ||
      status == LoginStatus.success ||
      oauthPhase == OAuthPhase.openingBrowser ||
      oauthPhase == OAuthPhase.waitingForCallback ||
      oauthPhase == OAuthPhase.exchangingCode;

  final LoginStatus status;
  final bool obscurePassword;
  final bool wasSubmitted;
  final AppFailure? failure;
  final AuthenticatedUser? user;
  final SessionSnapshot? snapshot;

  LoginState copyWith({
    LoginStatus? status,
    bool? obscurePassword,
    bool? wasSubmitted,
    AppFailure? failure,
    AuthenticatedUser? user,
    SessionSnapshot? snapshot,
    OAuthPhase? oauthPhase,
    bool clearFailure = false,
    bool clearUser = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      wasSubmitted: wasSubmitted ?? this.wasSubmitted,
      failure: clearFailure ? null : failure ?? this.failure,
      user: clearUser ? null : user ?? this.user,
      snapshot: clearUser ? null : snapshot ?? this.snapshot,
      oauthPhase: oauthPhase ?? this.oauthPhase,
    );
  }
}
