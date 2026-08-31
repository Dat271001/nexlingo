import 'package:flutter/material.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/goal_survey/presentation/goal_survey_view.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_destination.dart'
    as legacy;
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/onboarding/presentation/onboarding_page.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_test_view.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/shared/constraints/shared_constraints.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';

final class AccountSetupPage extends StatelessWidget {
  const AccountSetupPage({
    required this.destination,
    required this.onboardingRepository,
    required this.goalSurveyRepository,
    required this.placementTestRepository,
    required this.audioPlaybackRepository,
    required this.audioRecordingRepository,
    required this.onRetry,
    required this.onCompleted,
    this.isCompleting = false,
    super.key,
  });

  final AccountSetupDestination destination;
  final OnboardingRepository onboardingRepository;
  final GoalSurveyRepository goalSurveyRepository;
  final PlacementTestRepository placementTestRepository;
  final AudioPlaybackRepository audioPlaybackRepository;
  final AudioRecordingRepository audioRecordingRepository;
  final VoidCallback onRetry;
  final VoidCallback onCompleted;
  final bool isCompleting;

  @override
  Widget build(BuildContext context) {
    return switch (destination.kind) {
      AccountSetupDestinationKind.completionPending => _SetupScaffold(
        child: _CongratulationsView(
          isCompleting: isCompleting,
          onCompleted: onCompleted,
        ),
      ),
      AccountSetupDestinationKind.unsupported ||
      AccountSetupDestinationKind.mainApp => _SetupScaffold(
        child: _UnsupportedSetupView(
          destination: destination,
          onRetry: onRetry,
        ),
      ),
      AccountSetupDestinationKind.placementIntro => _SetupScaffold(
        child: PlacementTestView(
          repository: placementTestRepository,
          audioPlaybackRepository: audioPlaybackRepository,
          audioRecordingRepository: audioRecordingRepository,
          onSetupStatusRefreshRequested: onRetry,
        ),
      ),
      AccountSetupDestinationKind.placementResume => _SetupScaffold(
        child: PlacementTestView(
          repository: placementTestRepository,
          audioPlaybackRepository: audioPlaybackRepository,
          audioRecordingRepository: audioRecordingRepository,
          onSetupStatusRefreshRequested: onRetry,
          isResume: true,
          allowSkip: false,
        ),
      ),
      AccountSetupDestinationKind.goalSurvey => _SetupScaffold(
        child: GoalSurveyView(
          repository: goalSurveyRepository,
          onSetupStatusRefreshRequested: onRetry,
        ),
      ),
      AccountSetupDestinationKind.settings => OnboardingPage(
        destination: _legacyOnboardingDestination(destination),
        onboardingRepository: onboardingRepository,
        audioPlaybackRepository: audioPlaybackRepository,
        audioRecordingRepository: audioRecordingRepository,
      ),
    };
  }
}

final class _SetupScaffold extends StatelessWidget {
  const _SetupScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(context);
    return StatusBarRegion(
      backgroundColor: colors.background,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.screenPadding,
              AppSpacing.screenPadding,
              AppSpacing.screenPadding + MediaQuery.paddingOf(context).bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: SharedConstraints.dialogMaxWidth,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _CongratulationsView extends StatelessWidget {
  const _CongratulationsView({
    required this.isCompleting,
    required this.onCompleted,
  });

  final bool isCompleting;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = _colors(context);
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      key: const Key('accountSetupCongratulations'),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Icon(Icons.verified_rounded, size: 56, color: colors.success),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.accountSetupCongratulationsTitle,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                color: colors.title,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.accountSetupCongratulationsDescription,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: colors.body),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              key: const Key('accountSetupStartLearningButton'),
              onPressed: isCompleting ? null : onCompleted,
              icon: isCompleting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.arrow_forward_rounded),
              label: Text(l10n.accountSetupStartLearning),
            ),
          ],
        ),
      ),
    );
  }
}

final class _UnsupportedSetupView extends StatelessWidget {
  const _UnsupportedSetupView({
    required this.destination,
    required this.onRetry,
  });

  final AccountSetupDestination destination;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = destination.status ?? _unknownOnboardingStatus();
    return AppErrorState(
      title: l10n.onboardingUnsupportedTitle,
      message:
          destination.failure?.message ?? l10n.onboardingUnsupportedMessage,
      details: l10n.onboardingUnsupportedStatusEvidence(
        status.nextStep.rawValue ?? 'null',
        status.placementTestCompleted.toString(),
        status.goalSurveyCompleted.toString(),
        status.settingsCompleted.toString(),
        status.onboardingCompleted.toString(),
      ),
      retryLabel: l10n.onboardingRetry,
      retryButtonKey: const Key('onboardingStatusRetryButton'),
      onRetry: onRetry,
    );
  }
}

legacy.OnboardingDestination _legacyOnboardingDestination(
  AccountSetupDestination destination,
) {
  final legacyKind = switch (destination.kind) {
    AccountSetupDestinationKind.placementIntro =>
      legacy.OnboardingDestinationKind.placementIntro,
    AccountSetupDestinationKind.placementResume =>
      legacy.OnboardingDestinationKind.placementResume,
    AccountSetupDestinationKind.goalSurvey =>
      legacy.OnboardingDestinationKind.goalSurvey,
    AccountSetupDestinationKind.settings =>
      legacy.OnboardingDestinationKind.settings,
    AccountSetupDestinationKind.completionPending =>
      legacy.OnboardingDestinationKind.completionPending,
    AccountSetupDestinationKind.mainApp =>
      legacy.OnboardingDestinationKind.mainApp,
    AccountSetupDestinationKind.unsupported =>
      legacy.OnboardingDestinationKind.unsupported,
  };
  return legacy.OnboardingDestination(
    kind: legacyKind,
    status: destination.status ?? _unknownOnboardingStatus(),
    failure: destination.failure,
  );
}

AppColorScheme _colors(BuildContext context) {
  return Theme.of(context).extension<AppColorScheme>() ??
      (Theme.of(context).brightness == Brightness.dark
          ? AppColorScheme.dark()
          : AppColorScheme.light());
}

OnboardingStatus _unknownOnboardingStatus() {
  return OnboardingStatus(
    placementTestCompleted: false,
    goalSurveyCompleted: false,
    settingsCompleted: false,
    onboardingCompleted: false,
    nextStep: OnboardingStep.fromRaw('UNKNOWN'),
    stepNumber: 0,
    totalSteps: 0,
    userName: null,
    placementCefrLevel: null,
    dailyGoalXp: null,
    roadmapGenerated: false,
  );
}
