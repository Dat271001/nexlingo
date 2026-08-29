import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/preferences/app_preferences.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

final class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({
    required AppPreferences appPreferences,
    required RestoreSessionUseCase restoreSession,
    required LogoutUseCase logout,
    required OnboardingRepository onboardingRepository,
    required this.sessionExpirationNotifier,
  }) : _appPreferences = appPreferences,
       _restoreSession = restoreSession,
       _logout = logout,
       _onboardingRepository = onboardingRepository,
       super(const SessionState.initial()) {
    on<SessionRestorationRequested>(_onRestorationRequested);
    on<SessionAppIntroCompleted>(_onAppIntroCompleted);
    on<SessionAuthenticatedDetected>(_onAuthenticatedDetected);
    on<SessionOnboardingCompleted>(_onOnboardingCompleted);
    on<SessionLogoutRequested>(_onLogoutRequested);
    on<SessionExpiredDetected>(_onExpiredDetected);
    on<SessionUserUpdated>(_onUserUpdated);

    _expirationSubscription = sessionExpirationNotifier.stream.listen((_) {
      add(const SessionExpiredDetected());
    });
  }

  final AppPreferences _appPreferences;
  final RestoreSessionUseCase _restoreSession;
  final LogoutUseCase _logout;
  final OnboardingRepository _onboardingRepository;
  final SessionExpirationNotifier sessionExpirationNotifier;
  late final StreamSubscription<void> _expirationSubscription;
  bool _logoutInProgress = false;

  Future<void> _onRestorationRequested(
    SessionRestorationRequested event,
    Emitter<SessionState> emit,
  ) async {
    emit(const SessionState.restoring());
    final hasSeenIntro = await _appPreferences.hasSeenAppIntro();
    if (!hasSeenIntro) {
      emit(const SessionState.appIntroRequired());
      return;
    }
    await _restoreAuthenticatedSession(emit);
  }

  Future<void> _onAppIntroCompleted(
    SessionAppIntroCompleted event,
    Emitter<SessionState> emit,
  ) async {
    await _appPreferences.markAppIntroSeen();
    emit(const SessionState.restoring());
    await _restoreAuthenticatedSession(emit);
  }

  Future<void> _restoreAuthenticatedSession(Emitter<SessionState> emit) async {
    final result = await _restoreSession();
    final session = result.dataOrNull;
    if (result.isSuccess && session != null) {
      await _emitAuthenticatedDestination(user: session.user, emit: emit);
      return;
    }
    emit(const SessionState.unauthenticated());
  }

  Future<void> _onAuthenticatedDetected(
    SessionAuthenticatedDetected event,
    Emitter<SessionState> emit,
  ) async {
    sessionExpirationNotifier.reset();
    await _emitAuthenticatedDestination(user: event.user, emit: emit);
  }

  Future<void> _onOnboardingCompleted(
    SessionOnboardingCompleted event,
    Emitter<SessionState> emit,
  ) async {
    final currentState = state;
    if (currentState is SessionOnboardingRequired &&
        currentState.isCompleting) {
      return;
    }

    emit(const SessionState.onboardingRequired(isCompleting: true));
    final result = await _onboardingRepository.completeOnboarding();
    if (result.isFailure) {
      emit(const SessionState.onboardingRequired());
      return;
    }
    emit(const SessionState.restoring());
    await _restoreAuthenticatedSession(emit);
  }

  Future<void> _emitAuthenticatedDestination({
    required AuthenticatedUser user,
    required Emitter<SessionState> emit,
  }) async {
    final status = await _onboardingRepository.getStatus();
    if (status.dataOrNull?.onboardingCompleted ?? false) {
      emit(SessionState.authenticated(user: user));
      return;
    }
    emit(const SessionState.onboardingRequired());
  }

  Future<void> _onLogoutRequested(
    SessionLogoutRequested event,
    Emitter<SessionState> emit,
  ) async {
    if (_logoutInProgress) {
      return;
    }
    _logoutInProgress = true;
    try {
      await _logout();
      emit(const SessionState.unauthenticated());
    } finally {
      _logoutInProgress = false;
    }
  }

  void _onExpiredDetected(
    SessionExpiredDetected event,
    Emitter<SessionState> emit,
  ) {
    emit(const SessionState.expired());
  }

  void _onUserUpdated(SessionUserUpdated event, Emitter<SessionState> emit) {
    emit(SessionState.authenticated(user: event.user));
  }

  @override
  Future<void> close() async {
    await _expirationSubscription.cancel();
    return super.close();
  }
}
