import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/logging/boot_trace.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

final class AccountSetupResolver {
  AccountSetupResolver({
    required OnboardingRepository repository,
    required AccountSetupCache cache,
  }) : _repository = repository,
       _cache = cache;

  final OnboardingRepository _repository;
  final AccountSetupCache _cache;
  int _generation = 0;
  final _reads = <String, Future<Result<AccountSetupDestination>>>{};
  Future<void> _writeTail = Future<void>.value();

  Future<void> clearHint(String key) {
    return _writeTail = _writeTail.then((_) async {
      try {
        await _cache.clear(key);
      } catch (_) {
        /* Optional cache. */
      }
    });
  }

  void invalidate() {
    _generation++;
    _reads.clear();
  }

  Future<Result<AccountSetupDestination>> fromLogin(
    AuthenticatedUser user,
    SessionSnapshot? snapshot,
  ) async {
    if (snapshot == null || snapshot.userId != user.id) return revalidate(user);
    final destination = _route(
      snapshot.onboardingCompleted == true,
      OnboardingStep.fromRaw(snapshot.nextStep),
    );
    await _saveHint(
      user,
      snapshot.onboardingCompleted,
      snapshot.nextStep,
      snapshot.updatedAt,
    );
    if (destination.kind == AccountSetupDestinationKind.unsupported) {
      return revalidate(user);
    }
    return Result.success(destination);
  }

  Future<Result<AccountSetupDestination>> fromStoredSession(
    AuthenticatedUser user,
    SessionSnapshot? snapshot,
  ) async {
    final key = AccountSetupCache.accountKeyFor(user);
    AccountSetupSnapshot? hint;
    try {
      if (key != null) hint = await _cache.read(key);
    } catch (_) {
      /* optional */
    }
    BootTrace.mark(BootMarker.bootSnapshotReady);
    final newerLogin =
        snapshot != null &&
        snapshot.userId == user.id &&
        (snapshot.onboardingCompleted != null || snapshot.nextStep != null) &&
        (hint == null || snapshot.updatedAt.isAfter(hint.cachedAt));
    final completed = newerLogin
        ? snapshot.onboardingCompleted == true
        : hint?.backendOnboardingCompleted == true;
    final step = newerLogin ? snapshot.nextStep : hint?.nextStep;
    final destination = _route(
      completed,
      OnboardingStep.fromRaw(step),
      activeSession: newerLogin ? null : hint?.activePlacementSessionId,
      fromCache: true,
    );
    if (destination.kind == AccountSetupDestinationKind.unsupported) {
      return revalidate(user);
    }
    return Result.success(destination);
  }

  Future<void> _saveHint(
    AuthenticatedUser user,
    bool? completed,
    String? step,
    DateTime updatedAt, {
    OnboardingStatus? status,
  }) {
    final key = AccountSetupCache.accountKeyFor(user);
    if (key == null) return Future<void>.value();
    final generation = _generation;
    return _writeTail = _writeTail.then((_) async {
      if (generation != _generation) return;
      try {
        await _cache.write(
          key,
          AccountSetupSnapshot(
            backendOnboardingCompleted: completed,
            placementCompleted: status?.placementTestCompleted,
            goalCompleted: status?.goalSurveyCompleted,
            settingsCompleted: status?.settingsCompleted,
            completionAcknowledged: false,
            cachedAt: updatedAt,
            nextStep: step,
            activePlacementSessionId: status?.activePlacementSessionId,
          ),
        );
      } catch (_) {
        /* Optional routing cache never blocks an authoritative route. */
      }
    });
  }

  Future<Result<AccountSetupDestination>> resolve(AuthenticatedUser user) =>
      revalidate(user);

  Future<Result<void>> retryRoadmap() => _repository.retryRoadmap();

  Future<Result<void>> completeOnboarding() => _repository.completeOnboarding();

  Future<Result<AccountSetupDestination>> revalidate(AuthenticatedUser user) {
    final key = user.id;
    final generation = _generation;
    return _reads[key] ??= _read(user, generation).whenComplete(() {
      if (generation == _generation) _reads.remove(key);
    });
  }

  Future<Result<AccountSetupDestination>> _read(
    AuthenticatedUser user,
    int generation,
  ) async {
    final result = await _repository.getStatus();
    if (generation != _generation) {
      return const Result.failure(
        AppFailure(code: AppErrorCode.unknown, message: 'Session changed.'),
      );
    }
    switch (result) {
      case Success<OnboardingStatus>(:final data):
        final status = data;
        if (kDebugMode) {
          debugPrint(
            '[Nexlingo][DEBUG] onboarding status ${jsonEncode({'nextStep': status.nextStep.rawValue, 'roadmapStatus': status.roadmapStatus, 'stepNumber': status.stepNumber, 'roadmapGenerated': status.roadmapGenerated})}',
          );
        }
        await _writeStatusEvidence(user, status);
        return Result<AccountSetupDestination>.success(_destinationFor(status));
      case Failure<OnboardingStatus>(:final failure):
        return Result<AccountSetupDestination>.failure(failure);
    }
  }

  Future<void> _writeStatusEvidence(
    AuthenticatedUser user,
    OnboardingStatus status,
  ) async {
    final accountKey = AccountSetupCache.accountKeyFor(user);
    if (accountKey == null) return;
    await _saveHint(
      user,
      status.onboardingCompleted,
      status.nextStep.rawValue,
      DateTime.now().toUtc(),
      status: status,
    );
  }

  AccountSetupDestination _destinationFor(OnboardingStatus status) {
    return _route(
      status.onboardingCompleted,
      status.nextStep,
      activeSession: status.activePlacementSessionId,
      status: status,
    );
  }

  AccountSetupDestination _route(
    bool completed,
    OnboardingStep step, {
    int? activeSession,
    OnboardingStatus? status,
    bool fromCache = false,
  }) {
    if (completed || step.kind == OnboardingStepKind.completed) {
      return AccountSetupDestination(
        kind: AccountSetupDestinationKind.mainApp,
        status: status,
        fromCache: fromCache,
      );
    }
    final kind = switch (step.kind) {
      OnboardingStepKind.goalSurvey => AccountSetupDestinationKind.goalSurvey,
      OnboardingStepKind.placementTest =>
        (activeSession ?? 0) > 0
            ? AccountSetupDestinationKind.placementResume
            : AccountSetupDestinationKind.placementIntro,
      OnboardingStepKind.roadmapGenerating =>
        AccountSetupDestinationKind.roadmapWaiting,
      OnboardingStepKind.roadmapFailed =>
        AccountSetupDestinationKind.roadmapFailed,
      OnboardingStepKind.settings => AccountSetupDestinationKind.settings,
      OnboardingStepKind.complete =>
        AccountSetupDestinationKind.completionPending,
      OnboardingStepKind.completed => AccountSetupDestinationKind.mainApp,
      OnboardingStepKind.unknown => AccountSetupDestinationKind.unsupported,
    };
    return kind == AccountSetupDestinationKind.unsupported && status != null
        ? _unsupported(status, 'Unsupported onboarding next step.')
        : AccountSetupDestination(
            kind: kind,
            status: status,
            fromCache: fromCache,
          );
  }

  AccountSetupDestination _unsupported(
    OnboardingStatus status,
    String message,
  ) {
    return AccountSetupDestination(
      kind: AccountSetupDestinationKind.unsupported,
      status: status,
      failure: AppFailure(
        code: AppErrorCode.parsing,
        message: message,
        cause: status,
      ),
    );
  }
}
