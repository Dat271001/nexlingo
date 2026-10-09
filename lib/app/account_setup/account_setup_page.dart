import 'package:flutter/material.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_recovery_view.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/authentication/presentation/show_logout_confirmation.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/goal_survey/presentation/goal_survey_view.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/onboarding/presentation/onboarding_ready_view.dart';
import 'package:nexlingo/features/onboarding/presentation/onboarding_settings_view.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_test_view.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

final class AccountSetupPage extends StatefulWidget {
  const AccountSetupPage({
    required this.destination,
    required this.onboardingRepository,
    required this.goalSurveyRepository,
    required this.placementTestRepository,
    required this.audioPlaybackRepository,
    required this.audioRecordingRepository,
    required this.onRetry,
    required this.onCompleted,
    this.onRoadmapRetry,
    this.isCompleting = false,
    super.key,
  });

  final AccountSetupDestination destination;
  final OnboardingRepository onboardingRepository;
  final GoalSurveyRepository goalSurveyRepository;
  final PlacementTestRepository placementTestRepository;
  final AudioPlaybackRepository audioPlaybackRepository;
  final AudioRecordingRepository audioRecordingRepository;
  final VoidCallback onRetry, onCompleted;
  final VoidCallback? onRoadmapRetry;
  final bool isCompleting;

  @override
  State<AccountSetupPage> createState() => _AccountSetupPageState();
}

final class _AccountSetupPageState extends State<AccountSetupPage> {
  final _goalKey = GlobalKey<GoalSurveyViewState>();
  final _settingsKey = GlobalKey<OnboardingSettingsViewState>();

  Future<void> _logout() => showLogoutConfirmation(context);

  void _back() {
    if (widget.destination.isBusy || widget.isCompleting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    switch (widget.destination.kind) {
      case AccountSetupDestinationKind.goalSurvey:
        _goalKey.currentState?.goBack();
      case AccountSetupDestinationKind.settings:
        _settingsKey.currentState?.goBack();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    final kind = destination.kind;
    final l10n = context.l10n;
    final placement =
        kind == AccountSetupDestinationKind.placementIntro ||
        kind == AccountSetupDestinationKind.placementResume;
    final child = switch (kind) {
      AccountSetupDestinationKind.placementIntro ||
      AccountSetupDestinationKind.placementResume => PlacementTestView(
        key: const ValueKey('placementSetup'),
        repository: widget.placementTestRepository,
        audioPlaybackRepository: widget.audioPlaybackRepository,
        audioRecordingRepository: widget.audioRecordingRepository,
        onSetupStatusRefreshRequested: widget.onRetry,
        isRefreshing: destination.isBusy,
        isResume: kind == AccountSetupDestinationKind.placementResume,
        allowSkip: kind == AccountSetupDestinationKind.placementIntro,
      ),
      AccountSetupDestinationKind.goalSurvey => GoalSurveyView(
        key: _goalKey,
        repository: widget.goalSurveyRepository,
        onSetupStatusRefreshRequested: widget.onRetry,
        isRefreshing: destination.isBusy,
      ),
      AccountSetupDestinationKind.settings => OnboardingSettingsView(
        key: _settingsKey,
        repository: widget.onboardingRepository,
        initialRoadmap: destination.roadmap,
        initialDailyGoalXp: destination.status?.dailyGoalXp,
        onSaved: widget.onRetry,
        isRefreshing: destination.isBusy,
      ),
      AccountSetupDestinationKind.completionPending => OnboardingReadyView(
        loading: destination.isBusy || widget.isCompleting,
        needsStatusRefresh: destination.needsStatusRefresh,
        cefrLevel: destination.status?.placementCefrLevel,
        dailyGoalXp: destination.status?.dailyGoalXp,
        onContinue: destination.needsStatusRefresh
            ? widget.onRetry
            : widget.onCompleted,
      ),
      _ => const SizedBox.shrink(),
    };
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !placement) _back();
      },
      child: switch (kind) {
        AccountSetupDestinationKind.unsupported ||
        AccountSetupDestinationKind.mainApp => AccountSetupRecoveryHub(
          destination: destination,
          onRetry: widget.onRetry,
          onLogout: _logout,
        ),
        AccountSetupDestinationKind.roadmapWaiting ||
        AccountSetupDestinationKind.roadmapFailed => AccountSetupRecoveryView(
          destination: destination,
          onRetry: widget.onRetry,
          onRoadmapRetry: widget.onRoadmapRetry,
          onBack: _back,
          onLogout: _logout,
        ),
        _ => Scaffold(
          appBar: placement
              ? null
              : nexLingoAppBar(
                  context,
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      onPressed: destination.isBusy ? null : _logout,
                      icon: const Icon(Icons.logout),
                      tooltip: l10n.logoutButton,
                    ),
                  ],
                ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (destination.failure != null)
                  AppErrorFeedback(
                    message: l10n.onboardingRecoveryNetworkBody,
                    errorIdentity: destination.failure,
                    onRetry: destination.isBusy ? null : widget.onRetry,
                    retryLabel: l10n.onboardingRecoveryCheckAgain,
                  ),
                Expanded(
                  key: const ValueKey('setupContent'),
                  child: AbsorbPointer(
                    absorbing: destination.isBusy,
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      },
    );
  }
}
