import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_state.dart';

export 'login_event.dart';
export 'login_state.dart';

final class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required LoginUseCase login})
    : _login = login,
      super(const LoginState.initial()) {
    on<LoginValidationActivated>(_onValidationActivated);
    on<LoginFailureCleared>(_onFailureCleared);
    on<LoginPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<LoginSubmitted>(_onSubmitted, transformer: droppable());
  }

  final LoginUseCase _login;

  void _onValidationActivated(
    LoginValidationActivated event,
    Emitter<LoginState> emit,
  ) {
    if (state.wasSubmitted) {
      return;
    }
    emit(state.copyWith(wasSubmitted: true));
  }

  void _onFailureCleared(LoginFailureCleared event, Emitter<LoginState> emit) {
    if (state.status != LoginStatus.failure && state.failure == null) {
      return;
    }
    emit(state.copyWith(status: LoginStatus.initial, clearFailure: true));
  }

  void _onPasswordVisibilityToggled(
    LoginPasswordVisibilityToggled event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(
      state.copyWith(
        status: LoginStatus.loading,
        wasSubmitted: true,
        clearFailure: true,
        clearUser: true,
      ),
    );
    final result = await _login(
      LoginCommand(email: event.email, password: event.password),
    );
    result.fold(
      onSuccess: (session) {
        emit(state.copyWith(status: LoginStatus.success, user: session.user));
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: LoginStatus.failure,
            failure: failure,
            clearUser: true,
          ),
        );
      },
    );
  }
}
