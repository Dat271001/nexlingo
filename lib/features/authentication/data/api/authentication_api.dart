import 'package:dio/dio.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api_envelopes.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:retrofit/retrofit.dart';

part 'authentication_api.g.dart';

@RestApi()
abstract class AuthenticationApi {
  factory AuthenticationApi(Dio dio, {String baseUrl}) = _AuthenticationApi;

  @POST('/api/v1/auth/oauth2/exchange')
  Future<ApiResponseAuthResponseDto> exchangeOAuthCode(
    @Body() Map<String, String> request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/login')
  Future<ApiResponseAuthResponseDto> login(
    @Body() LoginRequestDto request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/register')
  Future<ApiResponseRegisterOtpDto> register(
    @Body() RegisterRequestDto request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/register/resend-otp')
  Future<ApiResponseRegisterOtpDto> resendRegistrationOtp(
    @Query('email') String email,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/register/verify')
  Future<ApiResponseAuthResponseDto> verifyRegistration(
    @Body() Map<String, String> request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/verify-reset-otp')
  Future<ApiResponseResetOtpDto> verifyResetOtp(
    @Body() Map<String, String> request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/reset-password')
  Future<ApiResponseVoidDto> resetPassword(
    @Body() Map<String, String> request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/refresh-token')
  Future<ApiResponseAuthResponseDto> refreshToken(
    @Body() Map<String, String> request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/forgot-password')
  Future<ApiResponseVoidDto> forgotPassword(
    @Query('email') String email,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/logout')
  Future<ApiResponseVoidDto> logout(
    @Body() Map<String, String> request,
    @Extras() Map<String, dynamic> extras, {
    @Header('authorization') String? authorization,
  });

  @GET('/api/v1/users/me')
  Future<ApiResponseUserResponseDto> me();

  @PUT('/api/v1/users/me')
  Future<ApiResponseUserResponseDto> updateProfile(
    @Body() Map<String, dynamic> request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/users/me/deletion-request')
  Future<ApiResponseVoidDto> deleteAccount(
    @Body() Map<String, String> request,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/api/v1/auth/change-password')
  Future<ApiResponseTokenPairDto> changePassword(
    @Body() ChangePasswordRequestDto request,
  );
}
