import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/preferences/app_preferences.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';

final class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({
    required AppPreferences appPreferences,
    required RestoreSessionUseCase restoreSession,
    required LogoutUseCase logout,
    required AccountSetupResolver accountSetupResolver,
    required AccountSetupCache accountSetupCache,
    required this.sessionExpirationNotifier,
  }) : _appPreferences = appPreferences,
       _restoreSession = restoreSession,
       _logout = logout,
       _accountSetupResolver = accountSetupResolver,
       _accountSetupCache = accountSetupCache,
       super(const SessionState.initial()) {
    on<SessionRestorationRequested>(_onRestorationRequested);
    on<SessionAppIntroStarted>(_onAppIntroStarted);
    on<SessionAppIntroCompleted>(_onAppIntroCompleted);
    on<SessionAuthenticatedDetected>(_onAuthenticatedDetected);
    on<SessionOnboardingCompleted>(_onOnboardingCompleted);
    on<SessionAccountSetupAcknowledged>(_onAccountSetupAcknowledged);
    on<SessionAccountSetupRevalidated>(_onAccountSetupRevalidated);
    on<SessionOnboardingStatusRetryRequested>(
      _onOnboardingStatusRetryRequested,
    );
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
  final AccountSetupResolver _accountSetupResolver;
  final AccountSetupCache _accountSetupCache;
  final SessionExpirationNotifier sessionExpirationNotifier;
  late final StreamSubscription<void> _expirationSubscription;
  bool _logoutInProgress = false;
  bool _appIntroCompletionInProgress = false;
  int _sessionGeneration = 0;

  Future<void> _onRestorationRequested(
    SessionRestorationRequested event,
    Emitter<SessionState> emit,
  ) async {
    final generation = _sessionGeneration;
    emit(const SessionState.restoring());
    final hasSeenIntro = await _appPreferences.hasSeenAppIntro();
    if (!_isCurrentSession(generation)) return;
    if (!hasSeenIntro) {
      emit(const SessionState.appIntroRequired());
      return;
    }
    await _restoreAuthenticatedSession(emit, generation);
  }

  Future<void> _onAppIntroStarted(
    SessionAppIntroStarted event,
    Emitter<SessionState> emit,
  ) async {
    final currentState = state;
    if (currentState is! SessionAppIntroRequired ||
        currentState.hasStarted ||
        currentState.isStarting ||
        currentState.isCompleting) {
      return;
    }

    final generation = _sessionGeneration;
    emit(currentState.copyWith(isStarting: true));
    await _appPreferences.markAppIntroSeen();
    if (!_isCurrentSession(generation)) return;
    emit(currentState.copyWith(hasStarted: true));
  }

  Future<void> _onAppIntroCompleted(
    SessionAppIntroCompleted event,
    Emitter<SessionState> emit,
  ) async {
    final currentState = state;
    if (currentState is! SessionAppIntroRequired ||
        _appIntroCompletionInProgress) {
      return;
    }

    final generation = _sessionGeneration;
    _appIntroCompletionInProgress = true;
    emit(currentState.copyWith(isCompleting: true));
    try {
      if (!currentState.hasStarted) {
        await _appPreferences.markAppIntroSeen();
      }
      if (!_isCurrentSession(generation)) return;
      emit(const SessionState.restoring());
      await _restoreAuthenticatedSession(emit, generation);
    } finally {
      _appIntroCompletionInProgress = false;
    }
  }

  Future<void> _restoreAuthenticatedSession(
    Emitter<SessionState> emit,
    int generation,
  ) async {
    final result = await _restoreSession();
    if (!_isCurrentSession(generation)) return;
    final session = result.dataOrNull;
    if (result.isSuccess && session != null) {
      await _emitAuthenticatedDestination(
        user: session.user,
        emit: emit,
        generation: generation,
      );
      return;
    }
    emit(const SessionState.unauthenticated());
  }

  Future<void> _onAuthenticatedDetected(
    SessionAuthenticatedDetected event,
    Emitter<SessionState> emit,
  ) async {
    sessionExpirationNotifier.reset();
    await _emitAuthenticatedDestination(
      user: event.user,
      emit: emit,
      generation: _sessionGeneration,
    );
  }

  Future<void> _onOnboardingCompleted(
    SessionOnboardingCompleted event,
    Emitter<SessionState> emit,
  ) async {
    await _acknowledgeAccountSetup(emit);
  }

  Future<void> _emitAuthenticatedDestination({
    required AuthenticatedUser user,
    required Emitter<SessionState> emit,
    required int generation,
    bool continueSetup = false,
  }) async {
    if (!_isCurrentSession(generation)) return;
    emit(SessionState.onboardingResolving(user: user));
    final result = continueSetup
        ? await _accountSetupResolver.revalidate(user)
        : await _accountSetupResolver.resolve(user);
    if (!_isCurrentSession(generation)) return;
    _emitAccountSetupResult(
      user: user,
      generation: generation,
      result: result,
      emit: emit,
    );
  }

  void _emitAccountSetupResult({
    required AuthenticatedUser user,
    required int generation,
    required Result<AccountSetupDestination> result,
    required Emitter<SessionState> emit,
  }) {
    result.fold(
      onSuccess: (destination) {
        if (destination.kind == AccountSetupDestinationKind.mainApp) {
          emit(SessionState.authenticated(user: user));
          if (destination.fromCompleteCache) {
            _revalidateAccountSetup(user, generation);
          }
          return;
        }
        emit(
          SessionState.onboardingRequired(user: user, destination: destination),
        );
      },
      onFailure: (failure) => emit(
        SessionState.onboardingStatusFailure(user: user, failure: failure),
      ),
    );
  }

  void _revalidateAccountSetup(AuthenticatedUser user, int generation) {
    unawaited(
      _accountSetupResolver
          .revalidate(user)
          .then((result) {
            if (isClosed) return;
            add(
              SessionAccountSetupRevalidated(
                user: user,
                generation: generation,
                result: result,
              ),
            );
          })
          .catchError((Object _) {}),
    );
  }

  Future<void> _onAccountSetupRevalidated(
    SessionAccountSetupRevalidated event,
    Emitter<SessionState> emit,
  ) async {
    if (!_isCurrentSession(event.generation)) return;
    final currentState = state;
    if (currentState is! SessionAuthenticated ||
        currentState.user != event.user) {
      return;
    }
    event.result.fold(
      onSuccess: (destination) {
        if (destination.kind == AccountSetupDestinationKind.mainApp ||
            destination.kind == AccountSetupDestinationKind.completionPending) {
          return;
        }
        emit(
          SessionState.onboardingRequired(
            user: event.user,
            destination: destination,
          ),
        );
      },
      onFailure: (_) {},
    );
  }

  Future<void> _onAccountSetupAcknowledged(
    SessionAccountSetupAcknowledged event,
    Emitter<SessionState> emit,
  ) async {
    await _acknowledgeAccountSetup(emit);
  }

  Future<void> _acknowledgeAccountSetup(Emitter<SessionState> emit) async {
    final currentState = state;
    if (currentState is! SessionOnboardingRequired ||
        currentState.destination.kind !=
            AccountSetupDestinationKind.completionPending ||
        currentState.isCompleting) {
      return;
    }

    final generation = _sessionGeneration;
    emit(currentState.copyWith(isCompleting: true));
    final accountKey = AccountSetupCache.accountKeyFor(currentState.user);
    if (accountKey != null) {
      await _accountSetupCache.markCompletionAcknowledged(accountKey);
    }
    if (!_isCurrentSession(generation)) return;
    emit(SessionState.authenticated(user: currentState.user));
  }

  Future<void> _onOnboardingStatusRetryRequested(
    SessionOnboardingStatusRetryRequested event,
    Emitter<SessionState> emit,
  ) async {
    final currentState = state;
    final user = switch (currentState) {
      SessionOnboardingStatusFailure(:final user) => user,
      SessionOnboardingRequired(:final user) => user,
      SessionOnboardingResolving(:final user) => user,
      SessionAuthenticated(:final user) => user,
      _ => null,
    };
    if (user == null) return;
    await _emitAuthenticatedDestination(
      user: user,
      emit: emit,
      generation: _sessionGeneration,
      continueSetup:
          currentState is SessionOnboardingRequired &&
          currentState.destination.kind !=
              AccountSetupDestinationKind.unsupported,
    );
  }

  Future<void> _onLogoutRequested(
    SessionLogoutRequested event,
    Emitter<SessionState> emit,
  ) async {
    if (_logoutInProgress) {
      return;
    }
    _invalidateSession();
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
    _invalidateSession();
    emit(const SessionState.expired());
  }

  void _onUserUpdated(SessionUserUpdated event, Emitter<SessionState> emit) {
    final current = state;
    if (_logoutInProgress ||
        current is! SessionAuthenticated ||
        current.user.id != event.user.id ||
        current.user == event.user) {
      return;
    }
    emit(SessionState.authenticated(user: event.user));
  }

  bool _isCurrentSession(int generation) => generation == _sessionGeneration;

  void _invalidateSession() {
    _sessionGeneration += 1;
  }

  @override
  Future<void> close() async {
    await _expirationSubscription.cancel();
    return super.close();
  }
}
