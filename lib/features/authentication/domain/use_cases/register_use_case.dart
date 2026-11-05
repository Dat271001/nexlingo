import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/validators/email_validator.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';

final class RegisterCommand {
  const RegisterCommand({
    required this.fullName,
    required this.email,
    required this.password,
  });

  final String fullName;
  final String email;
  final String password;
}

final class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthenticationRepository _repository;

  Future<Result<OtpChallenge>> call(RegisterCommand command) {
    final invalid =
        command.fullName.trim().length < 2 ||
        command.fullName.trim().length > 100 ||
        command.email.trim().length > 100 ||
        EmailValidator.validate(command.email) != null ||
        PasswordValidator.validate(command.password) != null;
    if (invalid) {
      return Future<Result<OtpChallenge>>.value(
        const Result<OtpChallenge>.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Registration information is invalid',
          ),
        ),
      );
    }
    return _repository.register(
      fullName: command.fullName.trim(),
      email: command.email.trim().toLowerCase(),
      password: command.password,
    );
  }

  Future<Result<AuthSession>> verify(String email, String otp) {
    if (!RegExp(r'^[0-9]{6}$').hasMatch(otp) ||
        EmailValidator.validate(email) != null) {
      return Future.value(
        const Result.failure(
          AppFailure(code: AppErrorCode.validation, message: 'Invalid OTP'),
        ),
      );
    }
    return _repository.verifyRegistration(email.trim().toLowerCase(), otp);
  }

  Future<Result<OtpChallenge>> resend(String email) =>
      _repository.resendRegistrationOtp(email.trim().toLowerCase());
}
