import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/validators/email_validator.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';

final class LoginCommand {
  const LoginCommand({required this.email, required this.password});

  final String email;
  final String password;
}

final class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthenticationRepository _repository;

  Future<Result<AuthSession>> call(LoginCommand command) {
    final emailError = EmailValidator.validate(command.email);
    final passwordError = PasswordValidator.validateLoginCredential(
      command.password,
    );
    if (emailError != null || passwordError != null) {
      return Future<Result<AuthSession>>.value(
        const Result<AuthSession>.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Invalid email or password',
          ),
        ),
      );
    }
    return _repository.login(
      email: command.email.trim().toLowerCase(),
      password: command.password,
    );
  }
}
