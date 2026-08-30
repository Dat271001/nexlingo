import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/bloc/placement_test_bloc.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

final class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    required this.destination,
    required this.onboardingRepository,
    required this.audioPlaybackRepository,
    required this.audioRecordingRepository,
    super.key,
  });

  final OnboardingDestination destination;
  final OnboardingRepository onboardingRepository;
  final AudioPlaybackRepository audioPlaybackRepository;
  final AudioRecordingRepository audioRecordingRepository;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

enum _OnboardingStep {
  placementIntro,
  placementQuestion,
  goalSurvey,
  settings,
  completing,
  unsupported,
}

final class _OnboardingPageState extends State<OnboardingPage> {
  late final PlacementTestBloc _placementBloc;
  final TextEditingController _learningPurposeController =
      TextEditingController();
  final TextEditingController _focusSkillsController = TextEditingController();
  final TextEditingController _environmentController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _dailyMinutesController = TextEditingController();

  late _OnboardingStep _step;
  AppFailure? _formFailure;
  AppFailure? _listeningPlaybackFailure;
  bool _goalWasSubmitted = false;
  bool _formSubmitting = false;
  bool _listeningAudioLoading = false;
  int _dailyGoalXp = 20;

  @override
  void initState() {
    super.initState();
    _placementBloc = PlacementTestBloc(
      repository: _LegacyPlacementTestRepository(widget.onboardingRepository),
      recordingRepository: widget.audioRecordingRepository,
    );
    _step = _stepFor(widget.destination.kind);
    if (_step == _OnboardingStep.completing) {
      unawaited(_completeOnboarding());
    }
  }

  _OnboardingStep _stepFor(OnboardingDestinationKind kind) {
    return switch (kind) {
      OnboardingDestinationKind.placementIntro =>
        _OnboardingStep.placementIntro,
      OnboardingDestinationKind.placementResume =>
        _OnboardingStep.placementIntro,
      OnboardingDestinationKind.goalSurvey => _OnboardingStep.goalSurvey,
      OnboardingDestinationKind.settings => _OnboardingStep.settings,
      OnboardingDestinationKind.completionPending => _OnboardingStep.completing,
      OnboardingDestinationKind.unsupported => _OnboardingStep.unsupported,
      OnboardingDestinationKind.mainApp => _OnboardingStep.completing,
    };
  }

  @override
  void dispose() {
    _placementBloc.close();
    _learningPurposeController.dispose();
    _focusSkillsController.dispose();
    _environmentController.dispose();
    _experienceController.dispose();
    _dailyMinutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StatusBarRegion(
      backgroundColor: _colors(context).background,
      child: PopScope<void>(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop || _step != _OnboardingStep.placementIntro) return;
          await _confirmLeavePlacement(context);
        },
        child: BlocProvider<PlacementTestBloc>.value(
          value: _placementBloc,
          child: BlocListener<PlacementTestBloc, PlacementTestState>(
            listenWhen: (previous, current) =>
                _step == _OnboardingStep.placementIntro &&
                (current.status == PlacementTestStatus.question ||
                    current.status == PlacementTestStatus.result),
            listener: (context, state) {
              setState(() => _step = _OnboardingStep.placementQuestion);
            },
            child: Scaffold(
              backgroundColor: _colors(context).background,
              body: SafeArea(child: _buildBody(context)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = context.l10n;
    if (_step == _OnboardingStep.unsupported) {
      return AppErrorState(
        title: l10n.onboardingUnsupportedTitle,
        message:
            widget.destination.failure?.message ??
            l10n.onboardingUnsupportedMessage,
        details: l10n.onboardingUnsupportedStatusEvidence(
          widget.destination.status.nextStep.rawValue ?? 'null',
          widget.destination.status.placementTestCompleted.toString(),
          widget.destination.status.goalSurveyCompleted.toString(),
          widget.destination.status.settingsCompleted.toString(),
          widget.destination.status.onboardingCompleted.toString(),
        ),
        retryLabel: l10n.onboardingRetry,
        retryButtonKey: const Key('onboardingStatusRetryButton'),
        onRetry: () => context.read<SessionBloc>().add(
          const SessionOnboardingStatusRetryRequested(),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.screenPadding,
        AppSpacing.screenPadding,
        AppSpacing.screenPadding + MediaQuery.paddingOf(context).bottom,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: switch (_step) {
            _OnboardingStep.placementIntro => _PlacementIntroSection(
              isResume:
                  widget.destination.kind ==
                  OnboardingDestinationKind.placementResume,
              onStart: _startPlacement,
            ),
            _OnboardingStep.placementQuestion => _PlacementTestSection(
              playbackFailure: _listeningPlaybackFailure,
              isPlaybackLoading: _listeningAudioLoading,
              onPlayAudio: _playListeningAudio,
              onResultContinue: _showGoalSurvey,
            ),
            _OnboardingStep.goalSurvey => _GoalSurveySection(
              learningPurposeController: _learningPurposeController,
              focusSkillsController: _focusSkillsController,
              environmentController: _environmentController,
              experienceController: _experienceController,
              dailyMinutesController: _dailyMinutesController,
              wasSubmitted: _goalWasSubmitted,
              isSubmitting: _formSubmitting,
              failure: _formFailure,
              onSubmit: _submitGoalSurvey,
              onFieldChanged: _refreshGoalValidation,
            ),
            _OnboardingStep.settings => _SettingsSection(
              selectedDailyGoalXp: _dailyGoalXp,
              isSubmitting: _formSubmitting,
              failure: _formFailure,
              onGoalChanged: (goal) {
                setState(() => _dailyGoalXp = goal);
              },
              onSubmit: _submitSettings,
            ),
            _OnboardingStep.completing => AppLoadingIndicator(
              label: l10n.onboardingCompleting,
            ),
            _OnboardingStep.unsupported => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }

  void _startPlacement() {
    _placementBloc.add(const PlacementTestStarted());
  }

  void _showGoalSurvey() {
    setState(() {
      _step = _OnboardingStep.goalSurvey;
      _formFailure = null;
    });
  }

  void _refreshGoalValidation() {
    if (_goalWasSubmitted) {
      setState(() {});
    }
  }

  Future<void> _submitGoalSurvey() async {
    final l10n = context.l10n;
    setState(() {
      _goalWasSubmitted = true;
      _formFailure = null;
    });
    if (!_goalFormValid) return;
    setState(() => _formSubmitting = true);
    final result = await widget.onboardingRepository.submitGoalSurvey(
      GoalSurveySubmission(
        learningPurpose: _learningPurposeController.text.trim(),
        focusSkills: _focusSkillsController.text
            .split(',')
            .map((skill) => skill.trim())
            .where((skill) => skill.isNotEmpty)
            .toList(growable: false),
        dailyStudyMinutes: int.tryParse(_dailyMinutesController.text.trim()),
        preferredEnvironment: _environmentController.text.trim(),
        previousExperience: _experienceController.text.trim(),
      ),
    );
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.onboardingGoalSaved)));
        setState(() {
          _step = _OnboardingStep.settings;
          _formSubmitting = false;
          _formFailure = null;
        });
      },
      onFailure: (failure) {
        setState(() {
          _formSubmitting = false;
          _formFailure = failure;
        });
      },
    );
  }

  Future<void> _submitSettings() async {
    final l10n = context.l10n;
    setState(() {
      _formSubmitting = true;
      _formFailure = null;
    });
    final result = await widget.onboardingRepository.saveSettings(
      OnboardingSettingsSubmission(dailyGoalXp: _dailyGoalXp),
    );
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.onboardingSettingsSaved)));
        setState(() {
          _formSubmitting = false;
        });
        unawaited(_completeOnboarding());
      },
      onFailure: (failure) {
        setState(() {
          _formSubmitting = false;
          _formFailure = failure;
        });
      },
    );
  }

  Future<void> _completeOnboarding() async {
    setState(() {
      _step = _OnboardingStep.completing;
      _formFailure = null;
      _formSubmitting = false;
    });
    final result = await widget.onboardingRepository.completeOnboarding();
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
        context.read<SessionBloc>().add(const SessionRestorationRequested());
      },
      onFailure: (failure) {
        setState(() {
          _step = _OnboardingStep.settings;
          _formFailure = failure;
        });
      },
    );
  }

  Future<void> _playListeningAudio(String url) async {
    if (_listeningAudioLoading) return;
    setState(() {
      _listeningAudioLoading = true;
      _listeningPlaybackFailure = null;
    });
    final result = await widget.audioPlaybackRepository.playFromUrl(url);
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
        setState(() => _listeningAudioLoading = false);
      },
      onFailure: (failure) {
        setState(() {
          _listeningAudioLoading = false;
          _listeningPlaybackFailure = failure;
        });
      },
    );
  }

  bool get _goalFormValid {
    return _learningPurposeController.text.trim().isNotEmpty &&
        _focusSkillsController.text
            .split(',')
            .any((skill) => skill.trim().isNotEmpty) &&
        _environmentController.text.trim().isNotEmpty &&
        _experienceController.text.trim().isNotEmpty;
  }

  Future<void> _confirmLeavePlacement(BuildContext context) async {
    final l10n = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('placementLogoutDialog'),
        title: Text(l10n.placementLogoutTitle),
        content: Text(l10n.placementLogoutMessage),
        actions: <Widget>[
          TextButton(
            key: const Key('placementLogoutCancelButton'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.placementLogoutCancel),
          ),
          FilledButton(
            key: const Key('placementLogoutConfirmButton'),
            onPressed: () {
              Navigator.of(context).pop();
              context.read<SessionBloc>().add(const SessionLogoutRequested());
            },
            child: Text(l10n.placementLogoutConfirm),
          ),
        ],
      ),
    );
  }
}

final class _PlacementIntroSection extends StatelessWidget {
  const _PlacementIntroSection({required this.isResume, required this.onStart});

  final bool isResume;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlacementTestBloc, PlacementTestState>(
      builder: (context, state) => _PlacementIntroCard(
        isResume: isResume,
        isStarting: state.status == PlacementTestStatus.loading,
        failure: state.status == PlacementTestStatus.failure
            ? state.failure
            : null,
        onStart: onStart,
      ),
    );
  }
}

final class _PlacementIntroCard extends StatelessWidget {
  const _PlacementIntroCard({
    required this.isResume,
    required this.isStarting,
    required this.failure,
    required this.onStart,
  });

  final bool isResume;
  final bool isStarting;
  final AppFailure? failure;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SurfaceCard(
      key: const Key('placementIntroCard'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _OnboardingHeader(
            icon: Icons.psychology_alt_rounded,
            title: l10n.placementIntroTitle,
            subtitle: l10n.placementIntroDescription,
          ),
          if (failure != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space4),
            _FailureBanner(message: failure!.message),
          ],
          const SizedBox(height: AppSpacing.space5),
          FilledButton.icon(
            key: const Key('placementStartSurveyButton'),
            onPressed: isStarting ? null : onStart,
            icon: isStarting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_rounded),
            label: Text(
              isResume ? l10n.placementResumeSurvey : l10n.placementStartSurvey,
            ),
          ),
        ],
      ),
    );
  }
}

final class _PlacementTestSection extends StatelessWidget {
  const _PlacementTestSection({
    required this.playbackFailure,
    required this.isPlaybackLoading,
    required this.onPlayAudio,
    required this.onResultContinue,
  });

  final AppFailure? playbackFailure;
  final bool isPlaybackLoading;
  final ValueChanged<String> onPlayAudio;
  final VoidCallback onResultContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PlacementTestBloc, PlacementTestState>(
      builder: (context, state) {
        return switch (state.status) {
          PlacementTestStatus.initial || PlacementTestStatus.loading =>
            AppLoadingIndicator(label: l10n.placementLoading),
          PlacementTestStatus.skipSucceeded => AppLoadingIndicator(
            label: l10n.onboardingLoadingStatus,
          ),
          PlacementTestStatus.failure => AppErrorState(
            title: l10n.placementErrorTitle,
            message: state.failure?.message ?? l10n.errorUnexpected,
            retryLabel: l10n.tryAgain,
            onRetry: () => context.read<PlacementTestBloc>().add(
              const PlacementTestRetried(),
            ),
          ),
          PlacementTestStatus.question ||
          PlacementTestStatus.submitting => _PlacementQuestionCard(
            state: state,
            playbackFailure: playbackFailure,
            isPlaybackLoading: isPlaybackLoading,
            onPlayAudio: onPlayAudio,
          ),
          PlacementTestStatus.result => _PlacementResultCard(
            result: state.result,
            onContinue: onResultContinue,
          ),
        };
      },
    );
  }
}

final class _PlacementQuestionCard extends StatelessWidget {
  const _PlacementQuestionCard({
    required this.state,
    required this.playbackFailure,
    required this.isPlaybackLoading,
    required this.onPlayAudio,
  });

  final PlacementTestState state;
  final AppFailure? playbackFailure;
  final bool isPlaybackLoading;
  final ValueChanged<String> onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final question = state.question;
    if (question == null) {
      return AppLoadingIndicator(label: context.l10n.placementLoading);
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeOutCubic,
      child: _PlacementQuestionCardContent(
        key: ValueKey<int>(question.id),
        state: state,
        playbackFailure: playbackFailure,
        isPlaybackLoading: isPlaybackLoading,
        onPlayAudio: onPlayAudio,
      ),
    );
  }
}

final class _PlacementQuestionCardContent extends StatelessWidget {
  const _PlacementQuestionCardContent({
    super.key,
    required this.state,
    required this.playbackFailure,
    required this.isPlaybackLoading,
    required this.onPlayAudio,
  });

  final PlacementTestState state;
  final AppFailure? playbackFailure;
  final bool isPlaybackLoading;
  final ValueChanged<String> onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final question = state.question!;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isSubmitting = state.status == PlacementTestStatus.submitting;
    final isPronunciation =
        question.type == PlacementQuestionType.pronunciation;
    final isCompletionRetry =
        state.failedAction == PlacementTestAction.complete;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _OnboardingHeader(
            icon: Icons.psychology_alt_rounded,
            title: l10n.placementTitle,
            subtitle: l10n.placementProgress(
              question.progress.current,
              question.progress.total,
            ),
          ),
          const SizedBox(height: AppSpacing.space5),
          if (question.content.passage != null) ...<Widget>[
            _InfoPanel(text: question.content.passage!),
            const SizedBox(height: AppSpacing.space4),
          ],
          if (question.content.audioUrl case final audioUrl?) ...<Widget>[
            _ListeningAudioPanel(
              audioUrl: audioUrl,
              failure: playbackFailure,
              isLoading: isPlaybackLoading,
              enabled: !isSubmitting,
              onPlay: onPlayAudio,
            ),
            const SizedBox(height: AppSpacing.space4),
          ],
          Text(
            question.content.prompt,
            key: const Key('placementQuestionPrompt'),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          if (isPronunciation)
            _PlacementPronunciationControls(state: state)
          else if (question.answers.isEmpty)
            TextField(
              key: const Key('placementFreeTextAnswerField'),
              enabled: !isSubmitting,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.placementAnswerLabel,
                errorText: state.answerRequiredVisible
                    ? l10n.placementAnswerRequired
                    : null,
              ),
              onChanged: (value) => context.read<PlacementTestBloc>().add(
                PlacementAnswerChanged(value),
              ),
            )
          else
            Column(
              children: <Widget>[
                for (final answer in question.answers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                    child: _AnswerOption(
                      answer: answer,
                      selected: answer.value == state.selectedAnswer,
                      enabled: !isSubmitting,
                      onTap: () => context.read<PlacementTestBloc>().add(
                        PlacementAnswerChanged(answer.value),
                      ),
                    ),
                  ),
                if (state.answerRequiredVisible)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.placementAnswerRequired,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          if (state.failure != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space4),
            _FailureBanner(message: state.failure!.message),
          ],
          const SizedBox(height: AppSpacing.space5),
          FilledButton.icon(
            key: const Key('placementSubmitAnswerButton'),
            onPressed:
                isSubmitting ||
                    state.isRecording ||
                    (isPronunciation && state.recordedAudio == null)
                ? null
                : () => context.read<PlacementTestBloc>().add(
                    isCompletionRetry
                        ? const PlacementTestRetried()
                        : const PlacementAnswerSubmitted(),
                  ),
            icon: isSubmitting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_rounded),
            label: Text(
              isSubmitting
                  ? l10n.placementSubmitting
                  : isCompletionRetry
                  ? l10n.tryAgain
                  : isPronunciation
                  ? l10n.placementSubmitRecording
                  : l10n.placementSubmit,
            ),
          ),
        ],
      ),
    );
  }
}

final class _PlacementPronunciationControls extends StatelessWidget {
  const _PlacementPronunciationControls({required this.state});

  final PlacementTestState state;

  @override
  Widget build(BuildContext context) {
    final question = state.question!;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final word = question.content.word;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.placementPronunciationPrompt,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (word != null) ...<Widget>[
              const SizedBox(height: AppSpacing.space2),
              Text(
                word,
                key: const Key('placementPronunciationWord'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
            if (question.content.ipaTranscription != null) ...<Widget>[
              const SizedBox(height: AppSpacing.space1),
              Text(
                question.content.ipaTranscription!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: _colors(context).muted,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space4),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: state.isRecording
                  ? _RecordingActiveControls(duration: state.recordingDuration)
                  : state.recordedAudio == null
                  ? const _RecordingStartControls()
                  : _RecordingReadyControls(duration: state.recordingDuration),
            ),
            if (state.answerRequiredVisible) ...<Widget>[
              const SizedBox(height: AppSpacing.space3),
              Text(
                l10n.placementRecordingRequired,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _RecordingStartControls extends StatelessWidget {
  const _RecordingStartControls();

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      key: const Key('placementStartRecordingButton'),
      onPressed: () => context.read<PlacementTestBloc>().add(
        const PlacementRecordingStarted(),
      ),
      icon: const Icon(Icons.mic_rounded),
      label: Text(context.l10n.placementStartRecording),
    );
  }
}

final class _RecordingActiveControls extends StatelessWidget {
  const _RecordingActiveControls({required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          _formatDuration(duration),
          key: const Key('placementRecordingDurationText'),
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSpacing.space3),
        Row(
          children: <Widget>[
            Expanded(
              child: FilledButton.icon(
                key: const Key('placementStopRecordingButton'),
                onPressed: () => context.read<PlacementTestBloc>().add(
                  const PlacementRecordingStopped(),
                ),
                icon: const Icon(Icons.stop_rounded),
                label: Text(l10n.placementStopRecording),
              ),
            ),
            const SizedBox(width: AppSpacing.space2),
            IconButton.outlined(
              key: const Key('placementCancelRecordingButton'),
              onPressed: () => context.read<PlacementTestBloc>().add(
                const PlacementRecordingCancelled(),
              ),
              tooltip: l10n.discardRecording,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

final class _RecordingReadyControls extends StatelessWidget {
  const _RecordingReadyControls({required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            l10n.placementRecordingReady(_formatDuration(duration)),
            key: const Key('placementRecordingReadyText'),
          ),
        ),
        TextButton.icon(
          key: const Key('placementRetakeRecordingButton'),
          onPressed: () => context.read<PlacementTestBloc>().add(
            const PlacementRecordingStarted(),
          ),
          icon: const Icon(Icons.refresh_rounded),
          label: Text(l10n.placementRetakeRecording),
        ),
      ],
    );
  }
}

final class _PlacementResultCard extends StatelessWidget {
  const _PlacementResultCard({required this.result, required this.onContinue});

  final PlacementResult? result;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final result = this.result;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _OnboardingHeader(
            icon: Icons.workspace_premium_rounded,
            title: l10n.placementResultTitle,
            subtitle: result?.message ?? l10n.placementResultSubtitle,
          ),
          const SizedBox(height: AppSpacing.space5),
          Text(
            result?.cefrLevel ?? l10n.statusUnknown,
            key: const Key('placementCefrLevelText'),
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (result?.totalQuestions != null &&
              result?.correctAnswers != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space2),
            Text(
              l10n.placementScoreSummary(
                result!.correctAnswers!,
                result.totalQuestions!,
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ],
          const SizedBox(height: AppSpacing.space5),
          _ResultList(title: l10n.placementStrengths, items: result?.strengths),
          const SizedBox(height: AppSpacing.space3),
          _ResultList(
            title: l10n.placementWeaknesses,
            items: result?.weaknesses,
          ),
          const SizedBox(height: AppSpacing.space5),
          FilledButton.icon(
            key: const Key('placementContinueToGoalButton'),
            onPressed: onContinue,
            icon: const Icon(Icons.tune_rounded),
            label: Text(l10n.placementContinueGoal),
          ),
        ],
      ),
    );
  }
}

final class _GoalSurveySection extends StatelessWidget {
  const _GoalSurveySection({
    required this.learningPurposeController,
    required this.focusSkillsController,
    required this.environmentController,
    required this.experienceController,
    required this.dailyMinutesController,
    required this.wasSubmitted,
    required this.isSubmitting,
    required this.failure,
    required this.onSubmit,
    required this.onFieldChanged,
  });

  final TextEditingController learningPurposeController;
  final TextEditingController focusSkillsController;
  final TextEditingController environmentController;
  final TextEditingController experienceController;
  final TextEditingController dailyMinutesController;
  final bool wasSubmitted;
  final bool isSubmitting;
  final AppFailure? failure;
  final VoidCallback onSubmit;
  final VoidCallback onFieldChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _OnboardingHeader(
            icon: Icons.flag_rounded,
            title: l10n.onboardingGoalTitle,
            subtitle: l10n.onboardingGoalDescription,
          ),
          const SizedBox(height: AppSpacing.space5),
          _SurveyField(
            key: const Key('goalLearningPurposeField'),
            controller: learningPurposeController,
            label: l10n.goalLearningPurposeLabel,
            wasSubmitted: wasSubmitted,
            enabled: !isSubmitting,
            onChanged: onFieldChanged,
          ),
          const SizedBox(height: AppSpacing.space3),
          _SurveyField(
            key: const Key('goalFocusSkillsField'),
            controller: focusSkillsController,
            label: l10n.goalFocusSkillsLabel,
            wasSubmitted: wasSubmitted,
            enabled: !isSubmitting,
            onChanged: onFieldChanged,
          ),
          const SizedBox(height: AppSpacing.space3),
          _SurveyField(
            key: const Key('goalEnvironmentField'),
            controller: environmentController,
            label: l10n.goalEnvironmentLabel,
            wasSubmitted: wasSubmitted,
            enabled: !isSubmitting,
            onChanged: onFieldChanged,
          ),
          const SizedBox(height: AppSpacing.space3),
          _SurveyField(
            key: const Key('goalExperienceField'),
            controller: experienceController,
            label: l10n.goalExperienceLabel,
            wasSubmitted: wasSubmitted,
            enabled: !isSubmitting,
            onChanged: onFieldChanged,
          ),
          const SizedBox(height: AppSpacing.space3),
          TextField(
            key: const Key('goalDailyMinutesField'),
            controller: dailyMinutesController,
            enabled: !isSubmitting,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.goalDailyMinutesLabel),
          ),
          if (failure != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space4),
            _FailureBanner(message: failure!.message),
          ],
          const SizedBox(height: AppSpacing.space5),
          FilledButton.icon(
            key: const Key('goalSurveySubmitButton'),
            onPressed: isSubmitting ? null : onSubmit,
            icon: isSubmitting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_rounded),
            label: Text(
              isSubmitting ? l10n.placementSubmitting : l10n.goalSurveySubmit,
            ),
          ),
        ],
      ),
    );
  }
}

final class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.selectedDailyGoalXp,
    required this.isSubmitting,
    required this.failure,
    required this.onGoalChanged,
    required this.onSubmit,
  });

  final int selectedDailyGoalXp;
  final bool isSubmitting;
  final AppFailure? failure;
  final ValueChanged<int> onGoalChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _OnboardingHeader(
            icon: Icons.track_changes_rounded,
            title: l10n.onboardingSettingsTitle,
            subtitle: l10n.onboardingSettingsDescription,
          ),
          const SizedBox(height: AppSpacing.space5),
          Text(
            l10n.settingsDailyGoalLabel,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.space3),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: <Widget>[
              for (final goal in const <int>[10, 20, 30, 50])
                ChoiceChip(
                  key: Key('dailyGoalChip-$goal'),
                  label: Text(l10n.dailyGoalXpOption(goal)),
                  selected: selectedDailyGoalXp == goal,
                  onSelected: isSubmitting ? null : (_) => onGoalChanged(goal),
                ),
            ],
          ),
          if (failure != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space4),
            _FailureBanner(message: failure!.message),
          ],
          const SizedBox(height: AppSpacing.space5),
          FilledButton.icon(
            key: const Key('settingsSubmitButton'),
            onPressed: isSubmitting ? null : onSubmit,
            icon: isSubmitting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(
              isSubmitting ? l10n.placementSubmitting : l10n.settingsSubmit,
            ),
          ),
        ],
      ),
    );
  }
}

final class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        border: Border.all(color: colors.outline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink900.withValues(alpha: 0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: child,
      ),
    );
  }
}

final class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.large),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space3),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: _colors(context).title,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          subtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: _colors(context).muted,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

final class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.answer,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final PlacementAnswer answer;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: Ink(
            padding: const EdgeInsets.all(AppSpacing.space4),
            decoration: BoxDecoration(
              color: selected
                  ? theme.colorScheme.primaryContainer
                  : _colors(context).surface,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(
                color: selected
                    ? theme.colorScheme.primary
                    : _colors(context).outline,
              ),
            ),
            child: Row(
              children: <Widget>[
                Text(
                  answer.label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(child: Text(answer.value)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[Expanded(child: Text(text))],
        ),
      ),
    );
  }
}

final class _ListeningAudioPanel extends StatelessWidget {
  const _ListeningAudioPanel({
    required this.audioUrl,
    required this.failure,
    required this.isLoading,
    required this.enabled,
    required this.onPlay,
  });

  final String audioUrl;
  final AppFailure? failure;
  final bool isLoading;
  final bool enabled;
  final ValueChanged<String> onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.volume_up_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(child: Text(l10n.placementListeningCue)),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonalIcon(
                key: const Key('placementPlayListeningAudioButton'),
                onPressed: enabled && !isLoading
                    ? () => onPlay(audioUrl)
                    : null,
                icon: Icon(
                  isLoading ? Icons.hourglass_top_rounded : Icons.play_arrow,
                ),
                label: Text(l10n.listenToReference),
              ),
            ),
            if (failure != null) ...<Widget>[
              const SizedBox(height: AppSpacing.space3),
              Text(
                failure!.message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _SurveyField extends StatelessWidget {
  const _SurveyField({
    required super.key,
    required this.controller,
    required this.label,
    required this.wasSubmitted,
    required this.enabled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final bool wasSubmitted;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final empty = controller.text.trim().isEmpty;
    return TextField(
      controller: controller,
      enabled: enabled,
      minLines: 1,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: label,
        errorText: wasSubmitted && empty ? context.l10n.requiredField : null,
      ),
      onChanged: (_) => onChanged(),
    );
  }
}

final class _FailureBanner extends StatelessWidget {
  const _FailureBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
        ),
      ),
    );
  }
}

final class _ResultList extends StatelessWidget {
  const _ResultList({required this.title, required this.items});

  final String title;
  final List<String>? items;

  @override
  Widget build(BuildContext context) {
    final values = items ?? const <String>[];
    if (values.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSpacing.space2),
        for (final item in values)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space1),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('•'),
                const SizedBox(width: AppSpacing.space2),
                Expanded(child: Text(item)),
              ],
            ),
          ),
      ],
    );
  }
}

AppColorScheme _colors(BuildContext context) {
  return Theme.of(context).extension<AppColorScheme>() ??
      AppColorScheme.light();
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

final class _LegacyPlacementTestRepository implements PlacementTestRepository {
  const _LegacyPlacementTestRepository(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<Result<void>> completePlacementTest(int sessionId) async {
    final result = await _repository.completePlacementTest(sessionId);
    return result.fold(
      onSuccess: (_) => const Result<void>.success(null),
      onFailure: Result<void>.failure,
    );
  }

  @override
  Future<Result<PlacementResult>> getPlacementResult() {
    return _repository.getPlacementResult();
  }

  @override
  Future<Result<void>> skipPlacementTest() async {
    return const Result<void>.failure(
      AppFailure(
        code: AppErrorCode.unknown,
        message: 'Placement skip is not available in legacy onboarding.',
      ),
    );
  }

  @override
  Future<Result<PlacementQuestion>> startPlacementTest() {
    return _repository.startPlacementTest();
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  ) {
    return _repository.submitPlacementAnswer(submission);
  }

  @override
  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  ) {
    return _repository.submitPlacementPronunciationAnswer(submission);
  }
}
