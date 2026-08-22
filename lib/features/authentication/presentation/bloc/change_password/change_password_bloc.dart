import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/change_password_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/change_password/change_password_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/change_password/change_password_state.dart';

export 'change_password_event.dart';
export 'change_password_state.dart';

final class ChangePasswordBloc
    extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  ChangePasswordBloc({required ChangePasswordUseCase changePassword})
    : _changePassword = changePassword,
      super(const ChangePasswordState.initial()) {
    on<ChangePasswordValidationActivated>(_onValidationActivated);
    on<ChangePasswordFailureCleared>(_onFailureCleared);
    on<ChangePasswordCurrentVisibilityToggled>(_onCurrentVisibilityToggled);
    on<ChangePasswordNewVisibilityToggled>(_onNewVisibilityToggled);
    on<ChangePasswordConfirmVisibilityToggled>(_onConfirmVisibilityToggled);
    on<ChangePasswordSubmitted>(_onSubmitted, transformer: droppable());
  }

  final ChangePasswordUseCase _changePassword;

  void _onValidationActivated(
    ChangePasswordValidationActivated event,
    Emitter<ChangePasswordState> emit,
  ) {
    if (state.wasSubmitted) {
      return;
    }
    emit(state.copyWith(wasSubmitted: true));
  }

  void _onFailureCleared(
    ChangePasswordFailureCleared event,
    Emitter<ChangePasswordState> emit,
  ) {
    if (state.status != ChangePasswordStatus.failure && state.failure == null) {
      return;
    }
    emit(
      state.copyWith(status: ChangePasswordStatus.initial, clearFailure: true),
    );
  }

  void _onCurrentVisibilityToggled(
    ChangePasswordCurrentVisibilityToggled event,
    Emitter<ChangePasswordState> emit,
  ) {
    emit(state.copyWith(obscureCurrentPassword: !state.obscureCurrentPassword));
  }

  void _onNewVisibilityToggled(
    ChangePasswordNewVisibilityToggled event,
    Emitter<ChangePasswordState> emit,
  ) {
    emit(state.copyWith(obscureNewPassword: !state.obscureNewPassword));
  }

  void _onConfirmVisibilityToggled(
    ChangePasswordConfirmVisibilityToggled event,
    Emitter<ChangePasswordState> emit,
  ) {
    emit(state.copyWith(obscureConfirmPassword: !state.obscureConfirmPassword));
  }

  Future<void> _onSubmitted(
    ChangePasswordSubmitted event,
    Emitter<ChangePasswordState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ChangePasswordStatus.loading,
        wasSubmitted: true,
        clearFailure: true,
      ),
    );
    final result = await _changePassword(
      oldPassword: event.oldPassword,
      newPassword: event.newPassword,
      confirmPassword: event.confirmPassword,
    );
    result.fold(
      onSuccess: (_) {
        emit(state.copyWith(status: ChangePasswordStatus.success));
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: ChangePasswordStatus.failure,
            failure: failure,
          ),
        );
      },
    );
  }
}
