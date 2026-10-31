import 'package:dio/dio.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api_envelopes.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/data/dto/email_otp_dtos.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';

final class ApiAuthenticationRemoteDataSource
    implements AuthenticationRemoteDataSource {
  ApiAuthenticationRemoteDataSource({
    required AuthenticationApi publicApi,
    required AuthenticationApi authenticatedApi,
  }) : _publicApi = publicApi,
       _authenticatedApi = authenticatedApi;

  final AuthenticationApi _publicApi;
  final AuthenticationApi _authenticatedApi;

  @override
  Future<void> deleteAccount(String refreshToken) async {
    final response = await _authenticatedApi.deleteAccount(
      {'confirmation': 'DELETE', 'refreshToken': refreshToken},
      {
        // A deletion request is never replayed by the token interceptor.
        RequestExtraKeys.skipTokenRefresh: true,
      },
    );
    // Success means accepted (possibly PENDING), not completed server deletion.
    response.requireSuccess();
  }

  @override
  Future<AuthSessionDto> exchangeOAuthCode(String code) async {
    try {
      final response = await _publicApi.exchangeOAuthCode({
        'code': code,
      }, AuthenticationRequestExtras.publicAuth);
      return _toAuthSession(response.requireData());
    } on DioException catch (error) {
      final data = error.response?.data;
      if (data is Map) {
        final failure = OAuthFailure.fromBackendCode(
          data['code'] ?? data['errorCode'],
        );
        if (failure != null) throw failure;
      }
      rethrow;
    }
  }

  @override
  Future<TokenPairDto> changePassword(ChangePasswordRequestDto request) async {
    final response = await _authenticatedApi.changePassword(request);
    return response.requireData();
  }

  @override
  Future<AuthSessionDto> login(LoginRequestDto request) async {
    final response = await _publicApi.login(
      request,
      AuthenticationRequestExtras.publicAuth,
    );
    return _toAuthSession(response.requireData());
  }

  @override
  Future<UserResponseDto> me() async {
    final response = await _authenticatedApi.me();
    return response.requireData();
  }

  @override
  Future<void> logout(String refreshToken, {String? accessToken}) async {
    final response = await _authenticatedApi.logout(
      {'refreshToken': refreshToken},
      {
        ...AuthenticationRequestExtras.logout,
        // Use the captured session, never credentials from a subsequent login.
        RequestExtraKeys.skipAuthentication: true,
      },
      authorization: accessToken == null || accessToken.isEmpty
          ? null
          : 'Bearer $accessToken',
    );
    response.requireSuccess();
  }

  @override
  Future<RegisterOtpResponseDto> register(RegisterRequestDto request) async {
    final response = await _publicApi.register(
      request,
      AuthenticationRequestExtras.publicAuth,
    );
    final challenge = response.requireData();
    _checkEmail(request.email, challenge.email);
    return challenge;
  }

  @override
  Future<RegisterOtpResponseDto> resendRegistrationOtp(String email) async {
    final response = await _publicApi.resendRegistrationOtp(
      email,
      AuthenticationRequestExtras.publicAuth,
    );
    final challenge = response.requireData();
    _checkEmail(email, challenge.email);
    return challenge;
  }

  @override
  Future<AuthSessionDto> verifyRegistration(String email, String otp) async {
    final response = await _publicApi.verifyRegistration({
      'email': email,
      'otp': otp,
    }, AuthenticationRequestExtras.publicAuth);
    final data = response.requireData();
    _checkEmail(email, data.email);
    return _toAuthSession(data);
  }

  @override
  Future<VerifyResetOtpResponseDto> verifyResetOtp(
    String email,
    String otp,
  ) async => (await _publicApi.verifyResetOtp({
    'email': email,
    'otp': otp,
  }, AuthenticationRequestExtras.publicAuth)).requireData();

  @override
  Future<void> resetPassword(String token, String newPassword) async {
    (await _publicApi.resetPassword({
      'token': token,
      'newPassword': newPassword,
    }, AuthenticationRequestExtras.publicAuth)).requireSuccess();
  }

  @override
  Future<void> forgotPassword(String email) async {
    final response = await _publicApi.forgotPassword(
      email,
      AuthenticationRequestExtras.publicAuth,
    );
    response.requireSuccess();
  }
}

void _checkEmail(String expected, String actual) {
  if (expected.trim().toLowerCase() != actual.trim().toLowerCase()) {
    throw const ApiResponseContractException('Challenge identity mismatch');
  }
}

AuthSessionDto _toAuthSession(AuthResponseDto response) {
  if (response.accessToken.isEmpty ||
      response.refreshToken.isEmpty ||
      response.email.isEmpty ||
      response.fullName.isEmpty) {
    throw const ApiResponseContractException(
      'Backend API response omitted domain-critical authentication data',
    );
  }
  return AuthSessionDto(
    user: UserDto(
      id: response.userId.toString(),
      fullName: response.fullName,
      email: response.email,
      role: response.role,
      provider: response.provider,
      avatarUrl: response.avatarUrl,
    ),
    tokenPair: TokenPairDto(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    ),
    snapshot: response.snapshot(),
  );
}
