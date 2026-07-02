import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';

enum LoginStatus { initial, loading, success, failure }

final class LoginState {
  const LoginState({
    required this.status,
    required this.obscurePassword,
    required this.wasSubmitted,
    this.failure,
    this.user,
  });

  const LoginState.initial()
    : status = LoginStatus.initial,
      obscurePassword = true,
      wasSubmitted = false,
      failure = null,
      user = null;

  final LoginStatus status;
  final bool obscurePassword;
  final bool wasSubmitted;
  final AppFailure? failure;
  final AuthenticatedUser? user;

  LoginState copyWith({
    LoginStatus? status,
    bool? obscurePassword,
    bool? wasSubmitted,
    AppFailure? failure,
    AuthenticatedUser? user,
    bool clearFailure = false,
    bool clearUser = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      wasSubmitted: wasSubmitted ?? this.wasSubmitted,
      failure: clearFailure ? null : failure ?? this.failure,
      user: clearUser ? null : user ?? this.user,
    );
  }
}
