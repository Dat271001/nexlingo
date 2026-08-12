import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';

abstract interface class AuthenticationRemoteDataSource {
  Future<AuthSessionDto> login(LoginRequestDto request);

  Future<OtpChallengeDto> register(RegisterRequestDto request);

  Future<AuthSessionDto> verifyOtp(VerifyOtpRequestDto request);

  Future<OtpChallengeDto> resendOtp(ResendOtpRequestDto request);

  Future<AuthSessionDto> restoreSession();

  Future<AuthSessionDto> refreshSession(String refreshToken);
}
