import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class VerifyOtpCommand {
  const VerifyOtpCommand({required this.challengeId, required this.otp});

  final String challengeId;
  final String otp;
}

final class VerifyOtpUseCase {
  const VerifyOtpUseCase(this._repository);

  final AuthenticationRepository _repository;

  Future<Result<AuthSession>> call(VerifyOtpCommand command) {
    if (command.challengeId.isEmpty || command.otp.trim().length != 6) {
      return Future<Result<AuthSession>>.value(
        const Result<AuthSession>.failure(
          AppFailure(code: AppErrorCode.validation, message: 'OTP is invalid'),
        ),
      );
    }
    return _repository.verifyOtp(
      challengeId: command.challengeId,
      otp: command.otp.trim(),
    );
  }
}
