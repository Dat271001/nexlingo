import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';

abstract interface class AuthenticationRepository {
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });

  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<AuthSession>> verifyOtp({
    required String challengeId,
    required String otp,
  });

  Future<Result<OtpChallenge>> resendOtp({required String challengeId});

  Future<Result<AuthSession?>> restoreSession();

  Future<Result<AuthSession>> refreshSession(String refreshToken);

  Future<void> logout();
}
