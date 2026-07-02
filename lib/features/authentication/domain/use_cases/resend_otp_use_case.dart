import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';

final class ResendOtpUseCase {
  const ResendOtpUseCase(this._repository);

  final AuthenticationRepository _repository;

  Future<Result<OtpChallenge>> call(String challengeId) {
    return _repository.resendOtp(challengeId: challengeId);
  }
}
