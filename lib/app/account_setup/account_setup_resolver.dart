import 'package:flutter/foundation.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

/// The sole auth -> onboarding coordinator. The router only renders its state.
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

  Future<void> clearHint(String key) async {
    try {
      await _cache.clear(key);
    } catch (_) {
      // Old route hints are migration cleanup, never route authority.
    }
  }

  void invalidate() {
    _generation++;
    _reads.clear();
  }

  Future<Result<AccountSetupDestination>> resolveAfterAuthentication(
    AuthenticatedUser user,
    SessionSnapshot? snapshot,
  ) {
    if (snapshot == null ||
        snapshot.userId != user.id ||
        !snapshot.hasOnboardingStatus) {
      return revalidate(user);
    }
    return switch (snapshot.onboardingCompleted) {
      false => revalidate(user),
      // Explicit null is not applicable, not incomplete. Preserve auth access.
      true || null => Future.value(
        const Result.success(
          AccountSetupDestination(kind: AccountSetupDestinationKind.mainApp),
        ),
      ),
    };
  }

  Future<Result<AccountSetupDestination>> resolve(AuthenticatedUser user) =>
      revalidate(user);

  Future<Result<void>> retryRoadmap() => _repository.retryRoadmap();
  Future<Result<void>> completeOnboarding() => _repository.completeOnboarding();

  Future<Result<AccountSetupDestination>> revalidate(AuthenticatedUser user) =>
      _singleFlight(user, () => _readStatus());

  Future<Result<AccountSetupDestination>> _readStatus({
    OnboardingRoadmap? roadmap,
  }) async {
    final result = await _repository.getStatus();
    return result.fold(
      onSuccess: (status) =>
          Result.success(routeForNextStep(status, roadmap: roadmap)),
      onFailure: Result<AccountSetupDestination>.failure,
    );
  }

  Future<Result<AccountSetupDestination>> pollRoadmap(
    AuthenticatedUser user,
    AccountSetupDestination current,
  ) => _singleFlight(user, () async {
    final generation = _generation;
    final result = await _repository.getRoadmapStatus();
    final progress = result.dataOrNull;
    if (progress == null) {
      if (result.failureOrNull?.cause == OnboardingFailure.roadmapFailed) {
        return _readTerminalRoadmapStatus();
      }
      return Result.failure(result.failureOrNull!);
    }
    if (generation != _generation) return const Result.failure(_sessionChanged);
    switch (progress.kind) {
      case RoadmapGenerationKind.pending:
      case RoadmapGenerationKind.processing:
        return Result.success(
          AccountSetupDestination(
            kind: current.kind,
            status: current.status,
            roadmapRetryAfterMs: progress.retryAfterMs,
          ),
        );
      case RoadmapGenerationKind.ready:
        final roadmap = await _repository.getRoadmap();
        if (generation != _generation) {
          return const Result.failure(_sessionChanged);
        }
        if (roadmap.isFailure) {
          return Result.success(
            AccountSetupDestination(
              kind: AccountSetupDestinationKind.unsupported,
              failure: roadmap.failureOrNull,
            ),
          );
        }
        return _readTerminalRoadmapStatus(roadmap: roadmap.dataOrNull);
      case RoadmapGenerationKind.failed:
        return _readTerminalRoadmapStatus();
      case RoadmapGenerationKind.unknown:
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.parsing,
            message: 'Unknown roadmap status.',
          ),
        );
    }
  });

  static const _sessionChanged = AppFailure(
    code: AppErrorCode.unknown,
    message: 'Session changed.',
  );

  Future<Result<AccountSetupDestination>> _readTerminalRoadmapStatus({
    OnboardingRoadmap? roadmap,
  }) async {
    final result = await _readStatus(roadmap: roadmap);
    if (result.isFailure) {
      return Result.success(
        AccountSetupDestination(
          kind: AccountSetupDestinationKind.unsupported,
          failure: result.failureOrNull,
        ),
      );
    }
    if (result.dataOrNull?.kind == AccountSetupDestinationKind.roadmapWaiting) {
      return const Result.success(
        AccountSetupDestination(
          kind: AccountSetupDestinationKind.unsupported,
          failure: AppFailure(
            code: AppErrorCode.parsing,
            message: 'Roadmap status is inconsistent.',
          ),
        ),
      );
    }
    return result;
  }

  Future<Result<AccountSetupDestination>> _singleFlight(
    AuthenticatedUser user,
    Future<Result<AccountSetupDestination>> Function() read,
  ) {
    final generation = _generation;
    return _reads[user.id] ??=
        (() async {
          final result = await read();
          if (generation != _generation) {
            return const Result<AccountSetupDestination>.failure(
              _sessionChanged,
            );
          }
          return result;
        })().whenComplete(() {
          if (generation == _generation) _reads.remove(user.id);
        });
  }

  AccountSetupDestination routeForNextStep(
    OnboardingStatus status, {
    OnboardingRoadmap? roadmap,
  }) {
    final kind = switch (status.nextStep.kind) {
      OnboardingStepKind.goalSurvey => AccountSetupDestinationKind.goalSurvey,
      OnboardingStepKind.placementTest =>
        (status.activePlacementSessionId ?? 0) > 0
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
    if (kind == AccountSetupDestinationKind.unsupported && kDebugMode) {
      debugPrint('[Nexlingo][DEBUG] Unsupported onboarding nextStep.');
    }
    return AccountSetupDestination(
      kind: kind,
      status: status,
      roadmap: roadmap,
      failure: kind == AccountSetupDestinationKind.unsupported
          ? const AppFailure(
              code: AppErrorCode.parsing,
              message: 'Unknown onboarding step.',
            )
          : null,
    );
  }
}
