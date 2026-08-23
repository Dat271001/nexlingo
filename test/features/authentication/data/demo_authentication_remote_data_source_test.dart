import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';

void main() {
  group('DemoAuthenticationRemoteDataSource', () {
    test(
      'implements the production contract only as a transitional fixture',
      () {
        final dataSource = DemoAuthenticationRemoteDataSource();

        expect(dataSource, isA<AuthenticationRemoteDataSource>());
      },
    );

    test('logs in demo user with deterministic credentials', () async {
      final dataSource = DemoAuthenticationRemoteDataSource();

      final response = await dataSource.login(
        const LoginRequestDto(
          email: DemoAuthenticationRemoteDataSource.demoEmail,
          password: DemoAuthenticationRemoteDataSource.demoPassword,
        ),
      );

      expect(response.user.email, DemoAuthenticationRemoteDataSource.demoEmail);
      expect(response.tokenPair.accessToken, isNotEmpty);
      expect(response.tokenPair.refreshToken, isNotEmpty);
    });

    test('rejects invalid login credentials', () async {
      final dataSource = DemoAuthenticationRemoteDataSource();

      await expectLater(
        dataSource.login(
          const LoginRequestDto(email: 'bad@example.com', password: 'Wrong123'),
        ),
        throwsA(isA<DemoAuthenticationException>()),
      );
    });

    test('registers a user and verifies OTP into a session', () async {
      final dataSource = DemoAuthenticationRemoteDataSource();
      final challenge = await dataSource.register(
        const RegisterRequestDto(
          fullName: 'New Learner',
          email: 'new@example.com',
          password: 'English1',
        ),
      );

      final session = await dataSource.verifyOtp(
        VerifyOtpRequestDto(
          challengeId: challenge.challengeId,
          otp: DemoAuthenticationRemoteDataSource.demoOtp,
        ),
      );

      expect(session.user.email, 'new@example.com');
      expect(session.tokenPair.accessToken, isNotEmpty);
    });
  });
}
