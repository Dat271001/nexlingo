import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';

final class ChangePasswordUseCase {
  const ChangePasswordUseCase(this._repository);

  final AuthenticationRepository _repository;

  Future<Result<void>> call({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    final invalid =
        oldPassword.isEmpty ||
        PasswordValidator.validateNewPassword(newPassword) != null ||
        confirmPassword != newPassword;
    if (invalid) {
      return Future<Result<void>>.value(
        const Result<void>.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Change password information is invalid',
          ),
        ),
      );
    }
    return _repository.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
  }
}
