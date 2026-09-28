import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/logging/boot_trace.dart';
import 'package:nexlingo/core/preferences/app_preferences.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';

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
       super(const SessionState.initial()) {
    on<SessionRestorationRequested>(_onRestorationRequested);
    on<SessionLoginRequested>((event, emit) {
      _invalidateSession();
      emit(const SessionState.unauthenticated());
    });
    on<SessionAppIntroStarted>(_onAppIntroStarted);
    on<SessionAppIntroCompleted>(_onAppIntroCompleted);
    on<SessionAuthenticatedDetected>(_onAuthenticatedDetected);
    on<SessionOnboardingCompleted>(_onOnboardingCompleted);
    on<SessionAccountSetupAcknowledged>(_onAccountSetupAcknowledged);
    on<SessionRoadmapRetryRequested>(_onRoadmapRetryRequested);
    on<SessionAccountSetupRevalidated>(_onAccountSetupRevalidated);
    on<SessionOnboardingStatusRetryRequested>(
      _onOnboardingStatusRetryRequested,
    );
    on<SessionLogoutRequested>(_onLogoutRequested);
    on<SessionExpiredDetected>(_onExpiredDetected);
    on<SessionUserUpdated>(_onUserUpdated);
    on<SessionDestinationMounted>(_onDestinationMounted);

    _expirationSubscription = sessionExpirationNotifier.stream.listen((_) {
      add(const SessionExpiredDetected());
    });
  }

  final AppPreferences _appPreferences;
  final RestoreSessionUseCase _restoreSession;
  final LogoutUseCase _logout;
  final AccountSetupResolver _accountSetupResolver;
  final SessionExpirationNotifier sessionExpirationNotifier;
  late final StreamSubscription<void> _expirationSubscription;
  bool _logoutInProgress = false;
  bool _restorationInProgress = false;
  bool _appIntroCompletionInProgress = false;
  bool _statusRefreshInProgress = false;
  bool _backgroundRefreshInProgress = false;
  int _sessionGeneration = 0;
  bool _reconcileOnMount = false;

  Future<void> _onRestorationRequested(
    SessionRestorationRequested event,
    Emitter<SessionState> emit,
  ) async {
    if (_restorationInProgress) return;
    _restorationInProgress = true;
    final generation = _sessionGeneration;
    try {
      emit(const SessionState.restoring());
      final hasSeenIntro = await _appPreferences.hasSeenAppIntro();
      if (!_isCurrentSession(generation)) return;
      if (!hasSeenIntro) {
        emit(const SessionState.appIntroRequired());
        return;
      }
      await _restoreAuthenticatedSession(emit, generation);
    } finally {
      if (_isCurrentSession(generation)) _restorationInProgress = false;
    }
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
        snapshot: session.tokenPair.snapshot,
        restoring: true,
      );
      return;
    }
    if (result.failureOrNull case final failure?
        when failure.code != AppErrorCode.unauthorized &&
            failure.code != AppErrorCode.sessionExpired) {
      emit(SessionState.restorationFailure(failure: failure));
    } else {
      emit(const SessionState.unauthenticated());
    }
  }

  Future<void> _onAuthenticatedDetected(
    SessionAuthenticatedDetected event,
    Emitter<SessionState> emit,
  ) async {
    _invalidateSession();
    sessionExpirationNotifier.reset();
    await _emitAuthenticatedDestination(
      user: event.user,
      emit: emit,
      generation: _sessionGeneration,
      snapshot: event.snapshot,
    );
  }

  Future<void> _onOnboardingCompleted(
    SessionOnboardingCompleted event,
    Emitter<SessionState> emit,
  ) async {
    await _onOnboardingStatusRetryRequested(
      const SessionOnboardingStatusRetryRequested(),
      emit,
    );
  }

  Future<void> _emitAuthenticatedDestination({
    required AuthenticatedUser user,
    required Emitter<SessionState> emit,
    required int generation,
    SessionSnapshot? snapshot,
    bool restoring = false,
  }) async {
    if (!_isCurrentSession(generation)) return;
    final previousStatus = switch (state) {
      SessionOnboardingRequired(:final destination) => destination.status,
      SessionOnboardingStatusFailure(:final status) => status,
      _ => null,
    };
    emit(SessionState.onboardingResolving(user: user));
    final result = restoring
        ? await _accountSetupResolver.fromStoredSession(user, snapshot)
        : await _accountSetupResolver.fromLogin(user, snapshot);
    if (!_isCurrentSession(generation)) return;
    _emitAccountSetupResult(
      user: user,
      generation: generation,
      result: result,
      emit: emit,
      previousStatus: previousStatus,
    );
  }

  void _emitAccountSetupResult({
    required AuthenticatedUser user,
    required int generation,
    required Result<AccountSetupDestination> result,
    required Emitter<SessionState> emit,
    OnboardingStatus? previousStatus,
  }) {
    BootTrace.mark(BootMarker.routeResolved);
    result.fold(
      onSuccess: (destination) {
        _reconcileOnMount = destination.fromCache;
        if (destination.kind == AccountSetupDestinationKind.mainApp) {
          emit(SessionState.authenticated(user: user));
          return;
        }
        emit(
          SessionState.onboardingRequired(user: user, destination: destination),
        );
      },
      onFailure: (failure) => emit(
        SessionState.onboardingStatusFailure(
          user: user,
          failure: failure,
          status: previousStatus,
        ),
      ),
    );
  }

  void _onDestinationMounted(
    SessionDestinationMounted event,
    Emitter<SessionState> emit,
  ) {
    final user = switch (state) {
      SessionAuthenticated(:final user) => user,
      SessionOnboardingRequired(:final user) => user,
      _ => null,
    };
    if (user == null || !_reconcileOnMount) return;
    _reconcileOnMount = false;
    _revalidateAccountSetup(user, _sessionGeneration);
  }

  void _revalidateAccountSetup(AuthenticatedUser user, int generation) {
    if (_statusRefreshInProgress || _backgroundRefreshInProgress) return;
    _backgroundRefreshInProgress = true;
    BootTrace.mark(BootMarker.backgroundReconcileStart);
    unawaited(
      _accountSetupResolver
          .revalidate(user)
          .then((result) {
            if (isClosed) return;
            BootTrace.mark(BootMarker.backgroundReconcileDone);
            add(
              SessionAccountSetupRevalidated(
                user: user,
                generation: generation,
                result: result,
              ),
            );
          })
          .catchError((Object _) {})
          .whenComplete(() {
            if (_isCurrentSession(generation)) {
              _backgroundRefreshInProgress = false;
            }
          }),
    );
  }

  Future<void> _onAccountSetupRevalidated(
    SessionAccountSetupRevalidated event,
    Emitter<SessionState> emit,
  ) async {
    if (!_isCurrentSession(event.generation)) return;
    final currentState = state;
    final user = switch (currentState) {
      SessionAuthenticated(:final user) => user,
      SessionOnboardingRequired(:final user) => user,
      _ => null,
    };
    if (user?.id != event.user.id) {
      return;
    }
    event.result.fold(
      onSuccess: (destination) {
        if (destination.kind == AccountSetupDestinationKind.mainApp) {
          if (currentState is! SessionAuthenticated) {
            emit(SessionState.authenticated(user: event.user));
          }
          return;
        }
        if (destination.kind == AccountSetupDestinationKind.unsupported) return;
        // Do not remount an active placement task just because its session ID
        // became visible to the background status read.
        const placementKinds = {
          AccountSetupDestinationKind.placementIntro,
          AccountSetupDestinationKind.placementResume,
        };
        if (currentState is SessionOnboardingRequired &&
            placementKinds.contains(currentState.destination.kind) &&
            placementKinds.contains(destination.kind)) {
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
    await _runSetupMutation(
      AccountSetupDestinationKind.completionPending,
      _accountSetupResolver.completeOnboarding,
      emit,
    );
  }

  Future<void> _onRoadmapRetryRequested(
    SessionRoadmapRetryRequested event,
    Emitter<SessionState> emit,
  ) => _runSetupMutation(
    AccountSetupDestinationKind.roadmapFailed,
    _accountSetupResolver.retryRoadmap,
    emit,
  );

  Future<void> _runSetupMutation(
    AccountSetupDestinationKind kind,
    Future<Result<void>> Function() action,
    Emitter<SessionState> emit,
  ) async {
    final currentState = state;
    if (currentState is! SessionOnboardingRequired ||
        currentState.destination.kind != kind ||
        currentState.destination.isBusy ||
        _statusRefreshInProgress) {
      return;
    }
    if (currentState.destination.needsStatusRefresh) {
      await _onOnboardingStatusRetryRequested(
        const SessionOnboardingStatusRetryRequested(),
        emit,
      );
      return;
    }
    _invalidateSession();
    final generation = _sessionGeneration;
    _statusRefreshInProgress = true;
    emit(
      currentState.copyWith(
        destination: currentState.destination.withActivity(mutating: true),
      ),
    );
    try {
      final mutation = await action();
      if (!_isCurrentSession(generation) || emit.isDone) return;
      if (!mutation.isSuccess) {
        emit(
          currentState.copyWith(
            destination: currentState.destination.withActivity(
              failure: mutation.failureOrNull,
            ),
          ),
        );
        return;
      }
      await _refreshSetup(
        currentState.user,
        currentState.destination.withActivity(needsStatusRefresh: true),
        generation,
        emit,
      );
    } finally {
      if (_isCurrentSession(generation)) _statusRefreshInProgress = false;
    }
  }

  Future<void> _onOnboardingStatusRetryRequested(
    SessionOnboardingStatusRetryRequested event,
    Emitter<SessionState> emit,
  ) async {
    final currentState = state;
    if (_statusRefreshInProgress ||
        currentState is SessionOnboardingResolving) {
      return;
    }
    final user = switch (currentState) {
      SessionOnboardingStatusFailure(:final user) => user,
      SessionOnboardingRequired(:final user) => user,
      SessionAuthenticated(:final user) => user,
      _ => null,
    };
    if (user == null) return;
    final recoveryDestination = switch (currentState) {
      SessionOnboardingRequired(:final destination) => destination,
      SessionOnboardingStatusFailure(:final status, :final failure) =>
        AccountSetupDestination(
          kind: AccountSetupDestinationKind.unsupported,
          status: status,
          failure: failure,
        ),
      _ => null,
    };
    if (recoveryDestination != null) {
      _invalidateSession();
      final generation = _sessionGeneration;
      _statusRefreshInProgress = true;
      try {
        await _refreshSetup(user, recoveryDestination, generation, emit);
      } finally {
        if (_isCurrentSession(generation)) _statusRefreshInProgress = false;
      }
      return;
    }
    _revalidateAccountSetup(user, _sessionGeneration);
  }

  Future<void> _refreshSetup(
    AuthenticatedUser user,
    AccountSetupDestination previous,
    int generation,
    Emitter<SessionState> emit,
  ) async {
    emit(
      SessionState.onboardingRequired(
        user: user,
        destination: previous.withActivity(
          refreshing: true,
          failure: previous.failure,
        ),
      ),
    );
    final result = await _accountSetupResolver.revalidate(user);
    if (!_isCurrentSession(generation) || emit.isDone) return;
    final destination = result.dataOrNull;
    if (destination == null) {
      emit(
        SessionState.onboardingRequired(
          user: user,
          destination: previous.withActivity(failure: result.failureOrNull),
        ),
      );
      return;
    }
    _emitAccountSetupResult(
      user: user,
      generation: generation,
      result: Result.success(
        destination.kind == previous.kind && previous.needsStatusRefresh
            ? destination.withActivity(needsStatusRefresh: true)
            : destination,
      ),
      emit: emit,
    );
  }

  Future<void> _onLogoutRequested(
    SessionLogoutRequested event,
    Emitter<SessionState> emit,
  ) async {
    if (_logoutInProgress) {
      return;
    }
    final user = _currentUser;
    _invalidateSession();
    _logoutInProgress = true;
    try {
      await _clearHint(user);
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
    final user = _currentUser;
    _invalidateSession();
    unawaited(_clearHint(user));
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

  AuthenticatedUser? get _currentUser => switch (state) {
    SessionAuthenticated(:final user) => user,
    SessionOnboardingRequired(:final user) => user,
    SessionOnboardingResolving(:final user) => user,
    SessionOnboardingStatusFailure(:final user) => user,
    _ => null,
  };

  Future<void> _clearHint(AuthenticatedUser? user) async {
    final key = user == null ? null : AccountSetupCache.accountKeyFor(user);
    if (key != null) {
      await _accountSetupResolver.clearHint(key);
    }
  }

  bool _isCurrentSession(int generation) =>
      !isClosed && generation == _sessionGeneration;

  void _invalidateSession() {
    _sessionGeneration += 1;
    _restorationInProgress = false;
    _reconcileOnMount = false;
    _statusRefreshInProgress = false;
    _backgroundRefreshInProgress = false;
    _accountSetupResolver.invalidate();
  }

  @override
  Future<void> close() async {
    _invalidateSession();
    await _expirationSubscription.cancel();
    return super.close();
  }
}
