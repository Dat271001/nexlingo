import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_callback.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';
import 'package:nexlingo/features/authentication/domain/repositories/oauth_browser.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/exchange_oauth_code_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_state.dart';

export 'login_event.dart';
export 'login_state.dart';

final class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({
    required LoginUseCase login,
    ExchangeOAuthCodeUseCase? exchangeOAuthCode,
    OAuthBrowser? oauthBrowser,
  }) : _login = login,
       _exchangeOAuthCode = exchangeOAuthCode,
       _oauthBrowser = oauthBrowser,
       super(const LoginState.initial()) {
    on<LoginValidationActivated>(_onValidationActivated);
    on<LoginFailureCleared>(_onFailureCleared);
    on<LoginPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<LoginFlowResetRequested>((event, emit) {
      if (!state.isBusy || state.status == LoginStatus.success) {
        emit(const LoginState.initial());
      }
    });
    on<LoginSubmitted>(_onSubmitted, transformer: droppable());
    on<LoginGoogleRequested>((event, emit) => _google(emit, resume: false));
    on<LoginOAuthCallbackResumed>((event, emit) => _google(emit, resume: true));
  }

  final LoginUseCase _login;
  final ExchangeOAuthCodeUseCase? _exchangeOAuthCode;
  final OAuthBrowser? _oauthBrowser;
  final Set<String> _handledCodes = {};

  static bool get googleEnabled => defaultTargetPlatform != TargetPlatform.iOS;

  Future<void> _google(Emitter<LoginState> emit, {required bool resume}) async {
    if (!googleEnabled ||
        state.isBusy ||
        _oauthBrowser == null ||
        _exchangeOAuthCode == null) {
      return;
    }
    emit(
      state.copyWith(
        oauthPhase: OAuthPhase.openingBrowser,
        status: LoginStatus.initial,
        clearFailure: true,
        clearUser: true,
      ),
    );
    try {
      final pending = resume
          ? _oauthBrowser.takePendingCallback()
          : _oauthBrowser.open();
      emit(state.copyWith(oauthPhase: OAuthPhase.waitingForCallback));
      final callback = await pending;
      if (emit.isDone) return;
      if (callback == null) {
        emit(state.copyWith(oauthPhase: OAuthPhase.cancelled));
        return;
      }
      final parsed = OAuthCallback.parse(callback);
      if (parsed.failure case final failure?) throw failure;
      final code = parsed.code!;
      if (!_handledCodes.add(code)) {
        emit(state.copyWith(oauthPhase: OAuthPhase.cancelled));
        return;
      }
      emit(state.copyWith(oauthPhase: OAuthPhase.exchangingCode));
      final result = await _exchangeOAuthCode(code);
      if (!emit.isDone) _completeAuthentication(result, emit, google: true);
    } catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          oauthPhase: OAuthPhase.failure,
          failure: AppFailure(
            code: AppErrorCode.unknown,
            message: 'Google sign-in failed.',
            cause: error is OAuthFailure ? error : OAuthFailure.unavailable,
          ),
        ),
      );
    }
  }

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
    if (state.isBusy) return;
    emit(
      state.copyWith(
        status: LoginStatus.loading,
        wasSubmitted: true,
        clearFailure: true,
        clearUser: true,
        oauthPhase: OAuthPhase.idle,
      ),
    );
    final result = await _login(
      LoginCommand(email: event.email, password: event.password),
    );
    if (!emit.isDone) _completeAuthentication(result, emit);
  }

  void _completeAuthentication(
    Result<AuthSession> result,
    Emitter<LoginState> emit, {
    bool google = false,
  }) {
    result.fold(
      onSuccess: (session) {
        emit(
          state.copyWith(
            status: LoginStatus.success,
            user: session.user,
            snapshot: session.tokenPair.snapshot,
            oauthPhase: google ? OAuthPhase.authenticated : OAuthPhase.idle,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: LoginStatus.failure,
            failure: failure,
            clearUser: true,
            oauthPhase: google ? OAuthPhase.failure : OAuthPhase.idle,
          ),
        );
      },
    );
  }
}
