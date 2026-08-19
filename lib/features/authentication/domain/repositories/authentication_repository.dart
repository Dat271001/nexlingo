import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';

abstract interface class AuthenticationRepository {
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });

  // TRANSITIONAL ONLY: removed when Task 11 retires the OTP flow.
  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<void>> registerBackend({
    required String fullName,
    required String email,
    required String password,
  });

  // TRANSITIONAL ONLY: removed when Task 11 retires the OTP flow.
  Future<Result<AuthSession>> verifyOtp({
    required String challengeId,
    required String otp,
  });

  // TRANSITIONAL ONLY: removed when Task 11 retires the OTP flow.
  Future<Result<OtpChallenge>> resendOtp({required String challengeId});

  Future<Result<AuthSession?>> restoreSession();

  Future<Result<void>> logout();

  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  });
}
