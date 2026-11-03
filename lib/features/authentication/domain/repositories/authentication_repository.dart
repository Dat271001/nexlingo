import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';

abstract interface class AuthenticationRepository {
  Future<Result<AuthSession>> exchangeOAuthCode(String code);

  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });

  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<void>> forgotPassword(String email);

  Future<Result<OtpChallenge>> resendRegistrationOtp(String email);
  Future<Result<AuthSession>> verifyRegistration(String email, String otp);
  Future<Result<PasswordResetGrant>> verifyResetOtp(String email, String otp);
  Future<Result<void>> resetPassword(String token, String newPassword);

  Future<Result<AuthSession?>> restoreSession();

  Future<Result<void>> logout();

  Future<Result<void>> deleteAccount();

  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  });
}
