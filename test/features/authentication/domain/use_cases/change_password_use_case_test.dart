import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/change_password_use_case.dart';

import '../../../../helpers/fakes/fake_authentication_repository.dart';

void main() {
  group('ChangePasswordUseCase', () {
    test(
      'rejects an empty old password before calling the repository',
      () async {
        final repository = FakeAuthenticationRepository();
        final useCase = ChangePasswordUseCase(repository);

        final result = await useCase(
          oldPassword: '',
          newPassword: 'Password1!',
          confirmPassword: 'Password1!',
        );

        expect(result.failureOrNull?.code, AppErrorCode.validation);
        expect(repository.changePasswordCallCount, 0);
      },
    );

    test(
      'rejects a new password outside the backend creation policy',
      () async {
        final repository = FakeAuthenticationRepository();
        final useCase = ChangePasswordUseCase(repository);

        final result = await useCase(
          oldPassword: 'old',
          newPassword: 'Password1',
          confirmPassword: 'Password1',
        );

        expect(result.failureOrNull?.code, AppErrorCode.validation);
        expect(repository.changePasswordCallCount, 0);
      },
    );

    test(
      'rejects a confirmation mismatch before calling the repository',
      () async {
        final repository = FakeAuthenticationRepository();
        final useCase = ChangePasswordUseCase(repository);

        final result = await useCase(
          oldPassword: 'old',
          newPassword: 'Password1!',
          confirmPassword: 'Password2!',
        );

        expect(result.failureOrNull?.code, AppErrorCode.validation);
        expect(repository.changePasswordCallCount, 0);
      },
    );

    test('calls the repository once with valid input', () async {
      final repository = FakeAuthenticationRepository(
        changePasswordResult: const Result<void>.success(null),
      );
      final useCase = ChangePasswordUseCase(repository);

      final result = await useCase(
        oldPassword: 'old',
        newPassword: 'Password1!',
        confirmPassword: 'Password1!',
      );

      expect(result.isSuccess, isTrue);
      expect(repository.changePasswordCallCount, 1);
      expect(repository.lastOldPassword, 'old');
      expect(repository.lastNewPassword, 'Password1!');
      expect(repository.lastConfirmPassword, 'Password1!');
    });
  });
}
