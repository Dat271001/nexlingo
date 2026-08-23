import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/change_password_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/change_password/change_password_bloc.dart';

import '../../../../helpers/fakes/fake_authentication_repository.dart';

void main() {
  group('ChangePasswordBloc', () {
    blocTest<ChangePasswordBloc, ChangePasswordState>(
      'ChangePasswordValidationActivated sets wasSubmitted only',
      build: () => ChangePasswordBloc(
        changePassword: ChangePasswordUseCase(FakeAuthenticationRepository()),
      ),
      act: (bloc) => bloc.add(const ChangePasswordValidationActivated()),
      expect: () => <Matcher>[
        isA<ChangePasswordState>()
            .having(
              (state) => state.status,
              'status',
              ChangePasswordStatus.initial,
            )
            .having((state) => state.wasSubmitted, 'wasSubmitted', isTrue)
            .having(
              (state) => state.obscureCurrentPassword,
              'obscureCurrentPassword',
              isTrue,
            )
            .having(
              (state) => state.obscureNewPassword,
              'obscureNewPassword',
              isTrue,
            )
            .having(
              (state) => state.obscureConfirmPassword,
              'obscureConfirmPassword',
              isTrue,
            )
            .having((state) => state.failure, 'failure', isNull),
      ],
    );

    blocTest<ChangePasswordBloc, ChangePasswordState>(
      'ChangePasswordFailureCleared clears failure and preserves presentation state',
      build: () => ChangePasswordBloc(
        changePassword: ChangePasswordUseCase(FakeAuthenticationRepository()),
      ),
      seed: () => const ChangePasswordState.initial().copyWith(
        status: ChangePasswordStatus.failure,
        wasSubmitted: true,
        obscureCurrentPassword: false,
        obscureNewPassword: false,
        obscureConfirmPassword: false,
        failure: const AppFailure(
          code: AppErrorCode.unauthorized,
          message: 'Old password is incorrect',
        ),
      ),
      act: (bloc) => bloc.add(const ChangePasswordFailureCleared()),
      expect: () => <Matcher>[
        isA<ChangePasswordState>()
            .having(
              (state) => state.status,
              'status',
              ChangePasswordStatus.initial,
            )
            .having((state) => state.wasSubmitted, 'wasSubmitted', isTrue)
            .having(
              (state) => state.obscureCurrentPassword,
              'obscureCurrentPassword',
              isFalse,
            )
            .having(
              (state) => state.obscureNewPassword,
              'obscureNewPassword',
              isFalse,
            )
            .having(
              (state) => state.obscureConfirmPassword,
              'obscureConfirmPassword',
              isFalse,
            )
            .having((state) => state.failure, 'failure', isNull),
      ],
    );

    blocTest<ChangePasswordBloc, ChangePasswordState>(
      'ChangePasswordSubmitted succeeds through ChangePasswordUseCase',
      build: () => ChangePasswordBloc(
        changePassword: ChangePasswordUseCase(
          FakeAuthenticationRepository(
            changePasswordResult: const Result<void>.success(null),
          ),
        ),
      ),
      act: (bloc) => bloc.add(
        const ChangePasswordSubmitted(
          oldPassword: 'Current1!',
          newPassword: 'Password1!',
          confirmPassword: 'Password1!',
        ),
      ),
      expect: () => <Matcher>[
        isA<ChangePasswordState>()
            .having(
              (state) => state.status,
              'status',
              ChangePasswordStatus.loading,
            )
            .having((state) => state.wasSubmitted, 'wasSubmitted', isTrue),
        isA<ChangePasswordState>().having(
          (state) => state.status,
          'status',
          ChangePasswordStatus.success,
        ),
      ],
    );

    blocTest<ChangePasswordBloc, ChangePasswordState>(
      'ChangePasswordSubmitted preserves repository AppFailure details',
      build: () => ChangePasswordBloc(
        changePassword: ChangePasswordUseCase(
          FakeAuthenticationRepository(
            changePasswordResult: const Result<void>.failure(
              AppFailure(
                code: AppErrorCode.unauthorized,
                message: 'Old password is incorrect',
              ),
            ),
          ),
        ),
      ),
      act: (bloc) => bloc.add(
        const ChangePasswordSubmitted(
          oldPassword: 'Current1!',
          newPassword: 'Password1!',
          confirmPassword: 'Password1!',
        ),
      ),
      expect: () => <Matcher>[
        isA<ChangePasswordState>().having(
          (state) => state.status,
          'status',
          ChangePasswordStatus.loading,
        ),
        isA<ChangePasswordState>()
            .having(
              (state) => state.status,
              'status',
              ChangePasswordStatus.failure,
            )
            .having(
              (state) => state.failure?.code,
              'failure.code',
              AppErrorCode.unauthorized,
            )
            .having(
              (state) => state.failure?.message,
              'failure.message',
              'Old password is incorrect',
            ),
      ],
    );
  });
}
