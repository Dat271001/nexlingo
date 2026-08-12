import 'package:dio/dio.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:retrofit/retrofit.dart';

part 'authentication_api.g.dart';

@RestApi()
abstract class AuthenticationApi {
  factory AuthenticationApi(Dio dio, {String baseUrl}) = _AuthenticationApi;

  @POST('/auth/login')
  Future<AuthSessionDto> login(@Body() LoginRequestDto request);

  @POST('/auth/register')
  Future<OtpChallengeDto> register(@Body() RegisterRequestDto request);

  @POST('/auth/verify-otp')
  Future<AuthSessionDto> verifyOtp(@Body() VerifyOtpRequestDto request);

  @POST('/auth/resend-otp')
  Future<OtpChallengeDto> resendOtp(@Body() ResendOtpRequestDto request);

  @POST('/auth/refresh')
  Future<AuthSessionDto> refresh(@Body() Map<String, Object?> request);
}
