import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';

abstract interface class AuthenticationRemoteDataSource {
  Future<AuthSessionDto> exchangeOAuthCode(String code);

  Future<AuthSessionDto> login(LoginRequestDto request);

  Future<void> register(RegisterRequestDto request);

  Future<UserResponseDto> me();

  Future<void> logout(String refreshToken, {String? accessToken});

  Future<void> deleteAccount(String refreshToken);

  Future<void> changePassword(ChangePasswordRequestDto request);
}
