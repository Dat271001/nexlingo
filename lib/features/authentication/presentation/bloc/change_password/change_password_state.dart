import 'package:nexlingo/core/error/app_failure.dart';

enum ChangePasswordStatus { initial, loading, success, failure }

final class ChangePasswordState {
  const ChangePasswordState({
    required this.status,
    required this.wasSubmitted,
    required this.obscureCurrentPassword,
    required this.obscureNewPassword,
    required this.obscureConfirmPassword,
    this.failure,
  });

  const ChangePasswordState.initial()
    : status = ChangePasswordStatus.initial,
      wasSubmitted = false,
      obscureCurrentPassword = true,
      obscureNewPassword = true,
      obscureConfirmPassword = true,
      failure = null;

  final ChangePasswordStatus status;
  final bool wasSubmitted;
  final bool obscureCurrentPassword;
  final bool obscureNewPassword;
  final bool obscureConfirmPassword;
  final AppFailure? failure;

  ChangePasswordState copyWith({
    ChangePasswordStatus? status,
    bool? wasSubmitted,
    bool? obscureCurrentPassword,
    bool? obscureNewPassword,
    bool? obscureConfirmPassword,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return ChangePasswordState(
      status: status ?? this.status,
      wasSubmitted: wasSubmitted ?? this.wasSubmitted,
      obscureCurrentPassword:
          obscureCurrentPassword ?? this.obscureCurrentPassword,
      obscureNewPassword: obscureNewPassword ?? this.obscureNewPassword,
      obscureConfirmPassword:
          obscureConfirmPassword ?? this.obscureConfirmPassword,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}
