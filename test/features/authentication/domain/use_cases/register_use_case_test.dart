import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';

import '../../../../helpers/fakes/fake_authentication_repository.dart';

void main() {
  group('RegisterUseCase', () {
    test(
      'returns void success through the final backend register boundary',
      () async {
        final repository = FakeAuthenticationRepository(
          registerResult: const Result<void>.success(null),
        );
        final useCase = RegisterUseCase(repository);

        final Future<Result<void>> result = useCase(
          const RegisterCommand(
            fullName: ' Person Example ',
            email: 'PERSON@EXAMPLE.COM ',
            password: 'Password1!',
            acceptedTerms: true,
          ),
        );

        expect((await result).isSuccess, isTrue);
        expect(repository.registerCallCount, 1);
        expect(repository.lastRegisterFullName, 'Person Example');
        expect(repository.lastRegisterEmail, 'person@example.com');
        expect(repository.lastRegisterPassword, 'Password1!');
      },
    );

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

    test('does not expose transitional OTP registration members', () {
      final source = Uri.file(
        'lib/features/authentication/domain/repositories/'
        'authentication_repository.dart',
      ).toFilePath();
      final repositoryInterface = String.fromCharCodes(
        File(source).readAsBytesSync(),
      );

      expect(repositoryInterface, isNot(contains('registerBackend')));
      expect(repositoryInterface, isNot(contains('verifyOtp')));
      expect(repositoryInterface, isNot(contains('resendOtp')));
      expect(repositoryInterface, contains('Future<Result<void>> register'));
    });
  });
}
