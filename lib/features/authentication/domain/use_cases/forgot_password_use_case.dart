import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import '../entities/otp_challenge.dart';
import '../repositories/authentication_repository.dart';
import '../validators/email_validator.dart';
import '../validators/password_validator.dart';

final class ForgotPasswordUseCase {
  const ForgotPasswordUseCase(this._repository);
  final AuthenticationRepository _repository;

  Future<Result<void>> call(String email) {
    if (EmailValidator.validate(email) != null || email.trim().length > 100) {
      return Future.value(
        const Result.failure(
          AppFailure(code: AppErrorCode.validation, message: 'Invalid email'),
        ),
      );
    }
    return _repository.forgotPassword(email.trim().toLowerCase());
  }

  Future<Result<PasswordResetGrant>> verify(String email, String otp) {
    if (!RegExp(r'^[0-9]{6}$').hasMatch(otp) ||
        EmailValidator.validate(email) != null) {
      return Future.value(
        const Result.failure(
          AppFailure(code: AppErrorCode.validation, message: 'Invalid OTP'),
        ),
      );
    }
    return _repository.verifyResetOtp(email.trim().toLowerCase(), otp);
  }

  Future<Result<void>> reset(String token, String password, String confirm) {
    if (token.isEmpty ||
        password != confirm ||
        PasswordValidator.validateNewPassword(password) != null) {
      return Future.value(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Invalid password',
          ),
        ),
      );
    }
    return _repository.resetPassword(token, password);
  }
}
