import 'package:flutter/material.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/app/account_setup/account_setup_recovery_view.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/show_logout_confirmation.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/goal_survey/presentation/goal_survey_view.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/onboarding/presentation/onboarding_ready_view.dart';
import 'package:nexlingo/features/onboarding/presentation/onboarding_settings_view.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_result_view.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_test_view.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/setup_stage.dart';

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
  final VoidCallback onRetry;
  final VoidCallback onCompleted;
  final VoidCallback? onRoadmapRetry;
  final bool isCompleting;

  @override
  State<AccountSetupPage> createState() => _AccountSetupPageState();
}

final class _AccountSetupPageState extends State<AccountSetupPage> {
  final _goalKey = GlobalKey<GoalSurveyViewState>();
  final _settingsKey = GlobalKey<OnboardingSettingsViewState>();
  final _reviewSettingsKey = GlobalKey<OnboardingSettingsViewState>();
  final List<_SetupReview> _reviews = [];

  @override
  void didUpdateWidget(AccountSetupPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.destination.kind != widget.destination.kind) _reviews.clear();
  }

  Future<void> _logout() => showLogoutConfirmation(context);

  void _back() {
    if (widget.destination.isBusy || widget.isCompleting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (_reviews.isNotEmpty) {
      if (_reviews.last == _SetupReview.settings &&
          !(_reviewSettingsKey.currentState?.goBack() ?? false)) {
        setState(() => _reviews.add(_SetupReview.result));
      }
      // A submitted test is never reopened from its read-only result.
      return;
    }
    switch (widget.destination.kind) {
      case AccountSetupDestinationKind.goalSurvey:
        _goalKey.currentState?.goBack();
      case AccountSetupDestinationKind.settings:
        if (!(_settingsKey.currentState?.goBack() ?? false)) {
          setState(() => _reviews.add(_SetupReview.result));
        }
      case AccountSetupDestinationKind.completionPending:
        setState(() => _reviews.add(_SetupReview.settings));
      case AccountSetupDestinationKind.roadmapWaiting:
      case AccountSetupDestinationKind.roadmapFailed:
        setState(() => _reviews.add(_SetupReview.result));
      default:
        break;
    }
  }

  void _returnFromReview() => setState(() => _reviews.removeLast());

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Offstage(
        offstage: _reviews.isNotEmpty,
        child: TickerMode(
          enabled: _reviews.isEmpty,
          child: _destinationView(context),
        ),
      ),
      for (var i = 0; i < _reviews.length; i++)
        Offstage(
          offstage: i != _reviews.length - 1,
          child: TickerMode(
            enabled: i == _reviews.length - 1,
            child: PopScope<void>(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop && i == _reviews.length - 1) _back();
              },
              child: Scaffold(
                appBar: AppBar(
                  automaticallyImplyLeading: false,
                  leading: _reviews[i] == _SetupReview.settings
                      ? BackButton(onPressed: _back)
                      : null,
                ),
                body: SafeArea(
                  child: _reviews[i] == _SetupReview.settings
                      ? OnboardingSettingsView(
                          key: _reviewSettingsKey,
                          repository: widget.onboardingRepository,
                          initialDailyGoalXp:
                              widget.destination.status?.dailyGoalXp,
                          readOnly: true,
                          startOnDailyGoal: true,
                          onSaved: _returnFromReview,
                        )
                      : _PlacementResultReview(
                          repository: widget.placementTestRepository,
                          onContinue: _returnFromReview,
                        ),
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _destinationView(BuildContext context) {
    final destination = widget.destination;
    final l10n = context.l10n;
    final kind = destination.kind;
    if (kind == AccountSetupDestinationKind.unsupported ||
        kind == AccountSetupDestinationKind.mainApp) {
      return AccountSetupRecoveryHub(
        destination: destination,
        onRetry: widget.onRetry,
        onLogout: _logout,
      );
    }
    if (kind == AccountSetupDestinationKind.roadmapWaiting ||
        kind == AccountSetupDestinationKind.roadmapFailed) {
      return AccountSetupRecoveryView(
        destination: destination,
        onRetry: widget.onRetry,
        onRoadmapRetry: widget.onRoadmapRetry,
        onBack: _back,
        visible: _reviews.isEmpty,
        onLogout: _logout,
      );
    }
    final placement =
        kind == AccountSetupDestinationKind.placementIntro ||
        kind == AccountSetupDestinationKind.placementResume;
    final child = switch (kind) {
      AccountSetupDestinationKind.placementIntro ||
      AccountSetupDestinationKind.placementResume => PlacementTestView(
        key: ValueKey(kind),
        repository: widget.placementTestRepository,
        audioPlaybackRepository: widget.audioPlaybackRepository,
        audioRecordingRepository: widget.audioRecordingRepository,
        onSetupStatusRefreshRequested: widget.onRetry,
        isResume: kind == AccountSetupDestinationKind.placementResume,
        allowSkip: kind == AccountSetupDestinationKind.placementIntro,
      ),
      AccountSetupDestinationKind.goalSurvey => GoalSurveyView(
        key: _goalKey,
        repository: widget.goalSurveyRepository,
        onSetupStatusRefreshRequested: widget.onRetry,
      ),
      AccountSetupDestinationKind.settings => OnboardingSettingsView(
        key: _settingsKey,
        repository: widget.onboardingRepository,
        initialDailyGoalXp: destination.status?.dailyGoalXp,
        onSaved: widget.onRetry,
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
      canPop: placement,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !placement && _reviews.isEmpty) _back();
      },
      child: Scaffold(
        appBar: placement
            ? null
            : AppBar(
                automaticallyImplyLeading: false,
                leading: kind == AccountSetupDestinationKind.goalSurvey
                    ? null
                    : BackButton(onPressed: _back),
                actions: kind == AccountSetupDestinationKind.goalSurvey
                    ? [
                        IconButton(
                          onPressed: destination.isBusy ? null : _logout,
                          icon: const Icon(Icons.logout),
                          tooltip: l10n.logoutButton,
                        ),
                      ]
                    : null,
              ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (destination.failure != null)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: NexLingoNotice(
                    message: l10n.onboardingRecoveryNetworkBody,
                    action: TextButton.icon(
                      onPressed: destination.isBusy ? null : widget.onRetry,
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.onboardingRecoveryCheckAgain),
                    ),
                  ),
                ),
              // Keep feature state mounted while a status read is in flight.
              Expanded(
                child: AbsorbPointer(
                  absorbing: destination.isBusy,
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _SetupReview { result, settings }

final class _PlacementResultReview extends StatefulWidget {
  const _PlacementResultReview({
    required this.repository,
    required this.onContinue,
  });
  final PlacementTestRepository repository;
  final VoidCallback onContinue;

  @override
  State<_PlacementResultReview> createState() => _PlacementResultReviewState();
}

final class _PlacementResultReviewState extends State<_PlacementResultReview> {
  late Future<Result<PlacementResult>> _result;
  @override
  void initState() {
    super.initState();
    _result = widget.repository.getPlacementResult();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Result<PlacementResult>>(
    future: _result,
    builder: (context, snapshot) {
      if (snapshot.data?.dataOrNull case final value?) {
        return PlacementResultView(
          result: value,
          onContinue: widget.onContinue,
        );
      }
      final l10n = context.l10n;
      return SetupStage(
        header: const OnboardingStepHeader(step: 2),
        footer: TextButton(
          onPressed: widget.onContinue,
          child: Text(l10n.continueToNext),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: snapshot.connectionState != ConnectionState.done
              ? NexLingoSkeleton(label: l10n.placementLoading, rows: 2)
              : NexLingoNotice(
                  message: l10n.errorUnexpected,
                  action: TextButton.icon(
                    onPressed: () => setState(
                      () => _result = widget.repository.getPlacementResult(),
                    ),
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.tryAgain),
                  ),
                ),
        ),
      );
    },
  );
}
