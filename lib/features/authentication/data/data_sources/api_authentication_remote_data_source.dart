import 'package:dio/dio.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api_envelopes.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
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
  Future<void> changePassword(ChangePasswordRequestDto request) async {
    final response = await _authenticatedApi.changePassword(request);
    response.requireSuccess();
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
  Future<void> logout(String refreshToken) async {
    final response = await _authenticatedApi.logout(
      refreshToken,
      AuthenticationRequestExtras.logout,
    );
    response.requireSuccess();
  }

  @override
  Future<void> register(RegisterRequestDto request) async {
    final response = await _publicApi.register(
      request,
      AuthenticationRequestExtras.publicAuth,
    );
    response.requireData();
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
