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
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';

final class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({
    required AppPreferences appPreferences,
    required RestoreSessionUseCase restoreSession,
    required LogoutUseCase logout,
    required DeleteAccountUseCase deleteAccount,
    required AccountSetupResolver accountSetupResolver,
    required this.sessionExpirationNotifier,
    this.beforeLogout,
  }) : _appPreferences = appPreferences,
       _restoreSession = restoreSession,
       _logout = logout,
       _deleteAccount = deleteAccount,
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
    on<SessionOnboardingStatusRetryRequested>(
      _onOnboardingStatusRetryRequested,
    );
    on<SessionLogoutRequested>(_onLogoutRequested);
    on<SessionAccountDeletionRequested>(_onAccountDeletionRequested);
    on<SessionExpiredDetected>(_onExpiredDetected);
    on<SessionUserUpdated>(_onUserUpdated);

    _expirationSubscription = sessionExpirationNotifier.stream.listen((_) {
      add(const SessionExpiredDetected());
    });
  }

  final AppPreferences _appPreferences;
  final RestoreSessionUseCase _restoreSession;
  final LogoutUseCase _logout;
  final DeleteAccountUseCase _deleteAccount;
  final AccountSetupResolver _accountSetupResolver;
  final SessionExpirationNotifier sessionExpirationNotifier;
  final Future<void> Function()? beforeLogout;
  late final StreamSubscription<void> _expirationSubscription;
  bool _logoutInProgress = false;
  bool _restorationInProgress = false;
  bool _appIntroCompletionInProgress = false;
  bool _statusRefreshInProgress = false;
  int _sessionGeneration = 0;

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

    _appIntroCompletionInProgress = true;
    // Intro completion is a public navigation action, not a session restore.
    // Invalidate older work before exposing Login so it cannot redirect later.
    _invalidateSession();
    emit(const SessionState.unauthenticated());
    try {
      if (!currentState.hasStarted) {
        await _appPreferences.markAppIntroSeen();
      }
    } catch (error, stackTrace) {
      // A local preference failure must not eject the user from Login.
      addError(error, stackTrace);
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
  }) async {
    if (!_isCurrentSession(generation)) return;
    final previousStatus = switch (state) {
      SessionOnboardingRequired(:final destination) => destination.status,
      SessionOnboardingStatusFailure(:final status) => status,
      _ => null,
    };
    emit(SessionState.onboardingResolving(user: user));
    final result = await _accountSetupResolver.resolveAfterAuthentication(
      user,
      snapshot,
    );
    if (!_isCurrentSession(generation)) return;
    _emitAccountSetupResult(
      user: user,
      result: result,
      emit: emit,
      previousStatus: previousStatus,
    );
  }

  void _emitAccountSetupResult({
    required AuthenticatedUser user,
    required Result<AccountSetupDestination> result,
    required Emitter<SessionState> emit,
    OnboardingStatus? previousStatus,
  }) {
    BootTrace.mark(BootMarker.routeResolved);
    result.fold(
      onSuccess: (destination) {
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
        if (const {
          OnboardingFailure.incompleteTest,
          OnboardingFailure.goalRequired,
          OnboardingFailure.goalLocked,
          OnboardingFailure.roadmapGenerating,
          OnboardingFailure.roadmapFailed,
        }.contains(mutation.failureOrNull?.cause)) {
          await _refreshSetup(
            currentState.user,
            currentState.destination.withActivity(needsStatusRefresh: true),
            generation,
            emit,
          );
          return;
        }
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
        currentState is SessionOnboardingResolving ||
        currentState is SessionAuthenticated) {
      return;
    }
    final user = switch (currentState) {
      SessionOnboardingStatusFailure(:final user) => user,
      SessionOnboardingRequired(:final user) => user,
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
    final result =
        previous.kind == AccountSetupDestinationKind.roadmapWaiting &&
            !previous.needsStatusRefresh
        ? await _accountSetupResolver.pollRoadmap(user, previous)
        : await _accountSetupResolver.revalidate(user);
    if (!_isCurrentSession(generation) || emit.isDone) return;
    final destination = result.dataOrNull;
    if (destination == null) {
      emit(
        SessionState.onboardingRequired(
          user: user,
          destination: result.failureOrNull?.code == AppErrorCode.parsing
              ? AccountSetupDestination(
                  kind: AccountSetupDestinationKind.unsupported,
                  failure: result.failureOrNull,
                  status: previous.status,
                )
              : previous.withActivity(failure: result.failureOrNull),
        ),
      );
      return;
    }
    _emitAccountSetupResult(
      user: user,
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
    if (_logoutInProgress ||
        state is SessionUnauthenticated ||
        state is SessionAuthenticated &&
            (state as SessionAuthenticated).isDeletingAccount) {
      return;
    }
    final user = _currentUser;
    _invalidateSession();
    _logoutInProgress = true;
    final generation = _sessionGeneration;
    try {
      if (beforeLogout != null) {
        try {
          await beforeLogout!().timeout(const Duration(seconds: 3));
        } catch (_) {
          // Token removal is best-effort; local sign-out must still succeed.
        }
        if (!_isCurrentSession(generation) || emit.isDone) return;
      }
      // Credentials are revoked before Login can establish a replacement.
      final cleanup = _logout();
      unawaited(_clearHint(user));
      emit(const SessionState.unauthenticated());
      await cleanup;
    } finally {
      _logoutInProgress = false;
    }
  }

  Future<void> _onAccountDeletionRequested(
    SessionAccountDeletionRequested event,
    Emitter<SessionState> emit,
  ) async {
    final current = state;
    if (_logoutInProgress ||
        current is! SessionAuthenticated ||
        current.isDeletingAccount ||
        current.user.id != event.userId) {
      return;
    }
    _invalidateSession();
    final generation = _sessionGeneration;
    emit(
      current.copyWith(isDeletingAccount: true, accountDeletionFailure: null),
    );
    final result = await _deleteAccount();
    if (!_isCurrentSession(generation) || emit.isDone) return;
    if (!result.isSuccess) {
      emit(current.copyWith(accountDeletionFailure: result.failureOrNull));
      return;
    }
    try {
      await _clearHint(current.user);
    } finally {
      // Keep the existing sign-out after an accepted deletion request, even
      // when clearing the local setup hint fails.
      if (_isCurrentSession(generation) && !emit.isDone) {
        emit(const SessionState.unauthenticated());
      }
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
        current.isDeletingAccount ||
        current.user.id != event.user.id ||
        current.user == event.user) {
      return;
    }
    emit(current.copyWith(user: event.user));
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
    _statusRefreshInProgress = false;
    _accountSetupResolver.invalidate();
  }

  @override
  Future<void> close() async {
    _invalidateSession();
    await _expirationSubscription.cancel();
    return super.close();
  }
}
