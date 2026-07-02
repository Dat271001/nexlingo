import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';

sealed class RegisterEvent {
  const RegisterEvent();
}

final class RegisterSubmitted extends RegisterEvent {
  const RegisterSubmitted({
    required this.fullName,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.acceptedTerms,
  });

  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;
  final bool acceptedTerms;
}

enum RegisterStatus { initial, loading, success, failure }

final class RegisterState {
  const RegisterState({
    required this.status,
    required this.wasSubmitted,
    this.failure,
    this.challenge,
  });

  const RegisterState.initial()
    : status = RegisterStatus.initial,
      wasSubmitted = false,
      failure = null,
      challenge = null;

  final RegisterStatus status;
  final bool wasSubmitted;
  final AppFailure? failure;
  final OtpChallenge? challenge;

  RegisterState copyWith({
    RegisterStatus? status,
    bool? wasSubmitted,
    AppFailure? failure,
    OtpChallenge? challenge,
    bool clearFailure = false,
    bool clearChallenge = false,
  }) {
    return RegisterState(
      status: status ?? this.status,
      wasSubmitted: wasSubmitted ?? this.wasSubmitted,
      failure: clearFailure ? null : failure ?? this.failure,
      challenge: clearChallenge ? null : challenge ?? this.challenge,
    );
  }
}

final class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc({required RegisterUseCase register})
    : _register = register,
      super(const RegisterState.initial()) {
    on<RegisterSubmitted>(_onSubmitted, transformer: droppable());
  }

  final RegisterUseCase _register;

  Future<void> _onSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    if (event.password != event.confirmPassword) {
      emit(
        state.copyWith(
          status: RegisterStatus.failure,
          wasSubmitted: true,
          clearChallenge: true,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: RegisterStatus.loading,
        wasSubmitted: true,
        clearFailure: true,
        clearChallenge: true,
      ),
    );
    final result = await _register(
      RegisterCommand(
        fullName: event.fullName,
        email: event.email,
        password: event.password,
        acceptedTerms: event.acceptedTerms,
      ),
    );
    result.fold(
      onSuccess: (challenge) {
        emit(
          state.copyWith(status: RegisterStatus.success, challenge: challenge),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: RegisterStatus.failure,
            failure: failure,
            clearChallenge: true,
          ),
        );
      },
    );
  }
}
