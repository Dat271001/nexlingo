import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api.dart';
import 'package:nexlingo/features/authentication/data/api/authentication_api_envelopes.dart';

final class BackendRefreshTokenOperation {
  BackendRefreshTokenOperation(this._publicAuthenticationApi);

  final AuthenticationApi _publicAuthenticationApi;

  Future<TokenPair> call(String refreshToken) async {
    final response = await _publicAuthenticationApi.refreshToken({
      'refreshToken': refreshToken,
    }, AuthenticationRequestExtras.publicAuth);
    final authResponse = response.requireData();
    if (authResponse.accessToken.isEmpty || authResponse.refreshToken.isEmpty) {
      throw const ApiResponseContractException(
        'Backend API response omitted domain-critical authentication data',
      );
    }
    return TokenPair(
      accessToken: authResponse.accessToken,
      refreshToken: authResponse.refreshToken,
      snapshot: authResponse.snapshot(),
    );
  }
}
