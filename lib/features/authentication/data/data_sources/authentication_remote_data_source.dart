import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/data/dto/email_otp_dtos.dart';

abstract interface class AuthenticationRemoteDataSource {
  Future<AuthSessionDto> exchangeOAuthCode(String code);

  Future<AuthSessionDto> login(LoginRequestDto request);

  Future<RegisterOtpResponseDto> register(RegisterRequestDto request);
  Future<RegisterOtpResponseDto> resendRegistrationOtp(String email);
  Future<AuthSessionDto> verifyRegistration(String email, String otp);
  Future<VerifyResetOtpResponseDto> verifyResetOtp(String email, String otp);
  Future<void> resetPassword(String token, String newPassword);

  Future<void> forgotPassword(String email);

  Future<UserResponseDto> me();

  Future<void> logout(String refreshToken, {String? accessToken});

  Future<void> deleteAccount(String refreshToken);

  Future<TokenPairDto> changePassword(ChangePasswordRequestDto request);
}
