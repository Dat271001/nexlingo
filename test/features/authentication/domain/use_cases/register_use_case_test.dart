import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';

import '../../../../helpers/fakes/fake_authentication_repository.dart';

void main() {
  group('RegisterUseCase', () {
    test('retains the transitional OTP challenge result contract', () async {
      final repository = FakeAuthenticationRepository(
        registerResult: const Result<OtpChallenge>.success(
          OtpChallenge(
            challengeId: 'challenge-1',
            email: 'person@example.com',
            cooldownSeconds: 30,
          ),
        ),
      );
      final useCase = RegisterUseCase(repository);

      final Future<Result<OtpChallenge>> result = useCase(
        const RegisterCommand(
          fullName: 'Person Example',
          email: 'person@example.com',
          password: 'Password1!',
          acceptedTerms: true,
        ),
      );

      expect((await result).isSuccess, isTrue);
      expect(repository.registerCallCount, 1);
    });

    test('uses the backend creation-password policy', () async {
      final repository = FakeAuthenticationRepository();
      final useCase = RegisterUseCase(repository);

      final result = await useCase(
        const RegisterCommand(
          fullName: 'Person Example',
          email: 'person@example.com',
          password: 'Password1',
          acceptedTerms: true,
        ),
      );

      expect(result.failureOrNull?.code, AppErrorCode.validation);
      expect(repository.registerCallCount, 0);
    });

    test(
      'does not call the repository for other invalid local input',
      () async {
        final repository = FakeAuthenticationRepository();
        final useCase = RegisterUseCase(repository);

        await useCase(
          const RegisterCommand(
            fullName: 'Person Example',
            email: 'person@example.com',
            password: 'Password1!',
            acceptedTerms: false,
          ),
        );

        expect(repository.registerCallCount, 0);
      },
    );

    test('exposes the future backend Register result boundary', () async {
      final repository = FakeAuthenticationRepository(
        registerBackendResult: const Result<void>.success(null),
      );
      final AuthenticationRepository boundary = repository;

      final result = await boundary.registerBackend(
        fullName: 'Person Example',
        email: 'person@example.com',
        password: 'Password1!',
      );

      expect(result.isSuccess, isTrue);
      expect(repository.registerBackendCallCount, 1);
    });
  });
}
