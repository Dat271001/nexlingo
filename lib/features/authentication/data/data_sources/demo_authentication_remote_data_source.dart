import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';

abstract final class DemoAuthenticatedUsers {
  static const AuthenticatedUser learner = AuthenticatedUser(
    id: 'demo-user',
    fullName: 'Demo Learner',
    email: DemoAuthenticationRemoteDataSource.demoEmail,
  );
}

final class DemoAuthenticationException implements Exception {
  const DemoAuthenticationException(this.message);

  final String message;

  @override
  String toString() => 'DemoAuthenticationException: $message';
}

// Test/development fixture only. Production bootstrap uses the backend API.
final class DemoAuthenticationRemoteDataSource
    implements AuthenticationRemoteDataSource {
  @override
  Future<AuthSessionDto> exchangeOAuthCode(String code) =>
      throw UnsupportedError('OAuth requires the production API data source.');
  DemoAuthenticationRemoteDataSource();

  @override
  Future<void> deleteAccount(String refreshToken) => throw UnsupportedError(
    'Account deletion requires the production API data source.',
  );

  static const String demoEmail = 'demo@nexlingo.app';
  static const String demoPassword = 'English1';
  static const String demoOtp = '123456';

  final Map<String, _PendingRegistration> _registrations =
      <String, _PendingRegistration>{};
  int _tokenCounter = 0;

  @override
  Future<AuthSessionDto> login(LoginRequestDto request) async {
    await _smallDelay();
    final email = request.email.trim().toLowerCase();
    if (email != demoEmail || request.password != demoPassword) {
      throw const DemoAuthenticationException('Invalid credentials');
    }
    return _sessionFor(
      const UserDto(
        id: 'demo-user',
        fullName: 'Demo Learner',
        email: demoEmail,
      ),
    );
  }

  @override
  Future<OtpChallengeDto> register(RegisterRequestDto request) async {
    await _smallDelay();
    final email = request.email.trim().toLowerCase();
    final challengeId = 'challenge-${email.hashCode.abs()}';
    _registrations[challengeId] = _PendingRegistration(
      fullName: request.fullName.trim(),
      email: email,
    );
    return OtpChallengeDto(
      challengeId: challengeId,
      email: email,
      cooldownSeconds: 30,
    );
  }

  Future<OtpChallengeDto> resendOtp(ResendOtpRequestDto request) async {
    await _smallDelay();
    final registration = _registrations[request.challengeId];
    if (registration == null) {
      throw const DemoAuthenticationException('Unknown OTP challenge');
    }
    return OtpChallengeDto(
      challengeId: request.challengeId,
      email: registration.email,
      cooldownSeconds: 30,
    );
  }

  Future<AuthSessionDto> restoreSession() async {
    await _smallDelay();
    return _sessionFor(
      const UserDto(
        id: 'demo-user',
        fullName: 'Demo Learner',
        email: demoEmail,
      ),
    );
  }

  Future<AuthSessionDto> refreshSession(String refreshToken) async {
    await _smallDelay();
    if (!refreshToken.startsWith('demo-refresh-')) {
      throw const DemoAuthenticationException('Refresh token is invalid');
    }
    return _sessionFor(
      const UserDto(
        id: 'demo-user',
        fullName: 'Demo Learner',
        email: demoEmail,
      ),
    );
  }

  Future<AuthSessionDto> verifyOtp(VerifyOtpRequestDto request) async {
    await _smallDelay();
    final registration = _registrations[request.challengeId];
    if (registration == null) {
      throw const DemoAuthenticationException('Unknown OTP challenge');
    }
    if (request.otp != demoOtp) {
      throw const DemoAuthenticationException('Invalid OTP');
    }
    return _sessionFor(
      UserDto(
        id: 'user-${registration.email.hashCode.abs()}',
        fullName: registration.fullName,
        email: registration.email,
      ),
    );
  }

  @override
  Future<UserResponseDto> me() {
    return Future<UserResponseDto>.value(
      UserResponseDto(
        id: 1,
        email: demoEmail,
        fullName: 'Demo Learner',
        role: 'LEARNER',
        provider: 'LOCAL',
        isActive: true,
        createdAt: DateTime.utc(2026, 8, 19),
        updatedAt: DateTime.utc(2026, 8, 19),
      ),
    );
  }

  @override
  Future<void> logout(String refreshToken, {String? accessToken}) async {}

  @override
  Future<void> changePassword(ChangePasswordRequestDto request) async {
    throw UnsupportedError(
      'Change password is unavailable in the demo fixture',
    );
  }

  AuthSessionDto _sessionFor(UserDto user) {
    _tokenCounter += 1;
    return AuthSessionDto(
      user: user,
      tokenPair: TokenPairDto(
        accessToken: 'demo-access-$_tokenCounter',
        refreshToken: 'demo-refresh-$_tokenCounter',
      ),
    );
  }

  Future<void> _smallDelay() {
    return Future<void>.delayed(const Duration(milliseconds: 1));
  }
}

final class _PendingRegistration {
  const _PendingRegistration({required this.fullName, required this.email});

  final String fullName;
  final String email;
}
