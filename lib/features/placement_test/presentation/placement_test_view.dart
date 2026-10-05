import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/show_logout_confirmation.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/bloc/placement_test_bloc.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_result_view.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_selection_option.dart';
import 'package:nexlingo/shared/widgets/setup_stage.dart';

final class PlacementTestView extends StatefulWidget {
  const PlacementTestView({
    required this.repository,
    required this.audioPlaybackRepository,
    required this.audioRecordingRepository,
    required this.onSetupStatusRefreshRequested,
    this.isResume = false,
    this.allowSkip = true,
    super.key,
  });

  final PlacementTestRepository repository;
  final AudioPlaybackRepository audioPlaybackRepository;
  final AudioRecordingRepository audioRecordingRepository;
  final VoidCallback onSetupStatusRefreshRequested;
  final bool isResume;
  final bool allowSkip;

  @override
  State<PlacementTestView> createState() => _PlacementTestViewState();
}

final class _PlacementTestViewState extends State<PlacementTestView> {
  late final PlacementTestBloc _bloc;
  StreamSubscription<PlaybackState>? _playbackSubscription;
  bool _playing = false;
  String? _activeAudioUrl;
  int _audioGeneration = 0;
  int? _audioQuestionId;
  AppFailure? _listeningPlaybackFailure;
  bool _listeningAudioLoading = false;
  bool _dialogOpen = false;
  bool _hasEnteredTest = false;
  bool _exiting = false;
  AppNotificationData? _failureNotification;

  @override
  void initState() {
    super.initState();
    _bloc = PlacementTestBloc(
      repository: widget.repository,
      recordingRepository: widget.audioRecordingRepository,
    );
    _playbackSubscription = widget.audioPlaybackRepository.playbackState.listen(
      (value) {
        if (!mounted || _activeAudioUrl == null) return;
        setState(() {
          _playing = value == PlaybackState.playing;
          _listeningAudioLoading = value == PlaybackState.loading;
        });
      },
    );
    if (widget.isResume) {
      _bloc.add(const PlacementTestStarted());
    }
  }

  @override
  void dispose() {
    _audioGeneration++;
    // The overlay host may still be mounted while this subtree is locked.
    scheduleMicrotask(_dismissFailureNotification);
    unawaited(_playbackSubscription?.cancel());
    unawaited(widget.audioPlaybackRepository.stop());
    _bloc.close();
    super.dispose();
  }

  void _dismissFailureNotification() {
    if (_failureNotification != null &&
        identical(AppNotification.listenable.value, _failureNotification)) {
      AppNotification.dismissCurrent();
    }
    _failureNotification = null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PlacementTestBloc>.value(
      value: _bloc,
      child: BlocConsumer<PlacementTestBloc, PlacementTestState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.failure != current.failure ||
            previous.question?.id != current.question?.id,
        listener: (context, state) {
          if (_activeAudioUrl != null &&
              (_audioQuestionId != state.question?.id ||
                  state.status == PlacementTestStatus.result)) {
            unawaited(_stopListeningAudio());
          }
          if (state.failure == null) {
            _dismissFailureNotification();
          }
          if (state.status == PlacementTestStatus.failure &&
              state.question == null &&
              state.failure != null) {
            AppNotification.showError(
              message: context.l10n.placementIntroFailureMessage,
            );
            _failureNotification = AppNotification.listenable.value;
          }
          if (state.status == PlacementTestStatus.skipSucceeded ||
              state.status == PlacementTestStatus.syncRequired ||
              state.status == PlacementTestStatus.result) {
            widget.onSetupStatusRefreshRequested();
          }
          if (state.question != null) _hasEnteredTest = true;
          if (state.status == PlacementTestStatus.question &&
              state.failure != null &&
              state.failedAction != null) {
            _showSubmitFailure();
          }
        },
        builder: (context, state) {
          final active =
              state.status == PlacementTestStatus.question ||
              state.status == PlacementTestStatus.submitting;
          final intro =
              state.status == PlacementTestStatus.initial ||
              state.status == PlacementTestStatus.loading ||
              (state.status == PlacementTestStatus.failure &&
                  state.question == null);
          return PopScope<void>(
            canPop: !active,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && active) unawaited(_confirmExit());
            },
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (active || intro)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: IconButton(
                        key: Key(
                          active
                              ? 'placementCloseButton'
                              : 'placementLogoutButton',
                        ),
                        tooltip: active
                            ? context.l10n.placementExitAction
                            : context.l10n.logoutButton,
                        icon: Icon(active ? Icons.close : Icons.logout),
                        onPressed: state.isBusy || _exiting
                            ? null
                            : () {
                                if (active) {
                                  unawaited(_confirmExit());
                                } else {
                                  unawaited(showLogoutConfirmation(context));
                                }
                              },
                      ),
                    ),
                  if (constraints.hasBoundedHeight)
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: _exiting,
                        child: _buildState(context, state),
                      ),
                    )
                  else
                    AbsorbPointer(
                      absorbing: _exiting,
                      child: _buildState(context, state),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildState(BuildContext context, PlacementTestState state) {
    final l10n = context.l10n;
    return switch (state.status) {
      PlacementTestStatus.initial ||
      PlacementTestStatus.loading => _PlacementIntroCard(
        isResume: widget.isResume,
        allowSkip: widget.allowSkip && !widget.isResume && !_hasEnteredTest,
        isBusy: state.status == PlacementTestStatus.loading,
        onStart: () =>
            context.read<PlacementTestBloc>().add(const PlacementTestStarted()),
        onSkip: () =>
            context.read<PlacementTestBloc>().add(const PlacementTestSkipped()),
      ),
      PlacementTestStatus.failure when state.question == null =>
        _PlacementIntroCard(
          isResume: widget.isResume,
          allowSkip: widget.allowSkip && !widget.isResume && !_hasEnteredTest,
          isBusy: false,
          onStart: () => context.read<PlacementTestBloc>().add(
            const PlacementTestStarted(),
          ),
          onSkip: () => context.read<PlacementTestBloc>().add(
            const PlacementTestSkipped(),
          ),
        ),
      PlacementTestStatus.skipSucceeded ||
      PlacementTestStatus.syncRequired => SetupStage(
        header: const OnboardingStepHeader(step: 2),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: NexLingoNotice(message: l10n.onboardingRecoverySaved),
        ),
      ),
      PlacementTestStatus.failure => AppErrorState(
        title: l10n.placementErrorTitle,
        message: l10n.errorUnexpected,
        retryLabel: l10n.tryAgain,
        onRetry: () =>
            context.read<PlacementTestBloc>().add(const PlacementTestRetried()),
      ),
      PlacementTestStatus.question ||
      PlacementTestStatus.submitting => _PlacementQuestionCard(
        state: state,
        playbackFailure: _listeningPlaybackFailure,
        isPlaybackLoading: _listeningAudioLoading,
        isPlaying:
            _playing && _activeAudioUrl == state.question?.content.audioUrl,
        onPlayAudio: _playListeningAudio,
      ),
      PlacementTestStatus.result => PlacementResultView(
        result: state.result,
        onContinue: widget.onSetupStatusRefreshRequested,
      ),
    };
  }

  Future<void> _confirmExit() async {
    if (_dialogOpen || _exiting || _bloc.state.isBusy) return;
    _dialogOpen = true;
    final l10n = context.l10n;
    try {
      final exit = await showNexLingoDialog(
        context: context,
        dialogKey: const Key('placementExitDialog'),
        title: l10n.placementExitTitle,
        message: l10n.placementExitMessage,
        primaryLabel: l10n.placementExitAction,
        primaryKey: const Key('placementExitConfirmButton'),
        secondaryLabel: l10n.placementContinueTest,
        secondaryKey: const Key('placementExitCancelButton'),
        destructive: true,
      );
      if (exit == NexLingoDialogResult.primary && mounted) await _exitToIntro();
    } finally {
      _dialogOpen = false;
    }
  }

  void _showSubmitFailure() {
    if (_dialogOpen || _exiting) return;
    final l10n = context.l10n;
    AppNotification.showError(
      title: l10n.placementSubmitFailureTitle,
      message: switch (_bloc.state.failure?.cause) {
        OnboardingFailure.invalidAudio => l10n.placementInvalidAudio,
        OnboardingFailure.pronunciationUnavailable =>
          l10n.placementServiceUnavailable,
        OnboardingFailure.submissionProcessing =>
          l10n.placementSubmissionProcessing,
        OnboardingFailure.submissionConflict =>
          l10n.placementSubmissionConflict,
        OnboardingFailure.invalidPayload => l10n.placementInvalidPayload,
        _ => l10n.placementSubmitFailureMessage,
      },
    );
    _failureNotification = AppNotification.listenable.value;
  }

  Future<void> _exitToIntro() async {
    if (_exiting || _bloc.state.isBusy) return;
    setState(() => _exiting = true);
    await _stopListeningAudio();
    if (!mounted) return;
    _bloc.add(const PlacementTestExited());
    setState(() {
      _exiting = false;
      _listeningPlaybackFailure = null;
      _listeningAudioLoading = false;
    });
  }

  Future<void> _playListeningAudio(String url) async {
    if (_activeAudioUrl == url && (_playing || _listeningAudioLoading)) {
      await _stopListeningAudio();
      return;
    }
    final generation = ++_audioGeneration;
    setState(() {
      _activeAudioUrl = url;
      _audioQuestionId = _bloc.state.question?.id;
      _listeningAudioLoading = true;
      _listeningPlaybackFailure = null;
    });
    final result = await widget.audioPlaybackRepository.playFromUrl(url);
    if (!mounted || generation != _audioGeneration) return;
    result.fold(
      onSuccess: (_) {
        setState(() => _listeningAudioLoading = false);
      },
      onFailure: (failure) {
        setState(() {
          _playing = false;
          _listeningAudioLoading = false;
          _listeningPlaybackFailure = failure;
        });
      },
    );
  }

  Future<void> _stopListeningAudio() async {
    _audioGeneration++;
    setState(() {
      _activeAudioUrl = null;
      _audioQuestionId = null;
      _playing = false;
      _listeningAudioLoading = false;
      _listeningPlaybackFailure = null;
    });
    await widget.audioPlaybackRepository.stop();
  }
}

final class _PlacementIntroCard extends StatelessWidget {
  const _PlacementIntroCard({
    required this.isResume,
    required this.allowSkip,
    required this.isBusy,
    required this.onStart,
    required this.onSkip,
  });

  final bool isResume;
  final bool allowSkip;
  final bool isBusy;
  final VoidCallback onStart;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SetupStage(
      key: const Key('placementIntroCard'),
      header: const OnboardingStepHeader(step: 2),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NexLingoPrimaryButton(
            buttonKey: const Key('placementStartSurveyButton'),
            onPressed: onStart,
            loading: isBusy,
            icon: Icons.arrow_forward,
            label: isResume
                ? l10n.placementResumeSurvey
                : l10n.placementStartTest,
          ),
          if (allowSkip)
            TextButton(
              key: const Key('placementSkipButton'),
              onPressed: isBusy ? null : onSkip,
              child: Text(l10n.placementSkip),
            ),
        ],
      ),
      child: NexLingoLayeredContent(
        brandedHeader: true,
        header: SetupHero(
          titleKey: const Key('placementHeaderTitle'),
          title: l10n.setupAssessmentTitle,
          subtitle: l10n.setupAssessmentBody,
          mascot: isBusy
              ? NexLingoMascotState.thinking
              : NexLingoMascotState.greeting,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final info in [
              (Icons.timer_outlined, l10n.setupAssessmentShort),
              (Icons.school_outlined, l10n.setupAssessmentSkills),
              (Icons.route_outlined, l10n.setupAssessmentPersonal),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.space2,
                ),
                child: Row(
                  children: [
                    Icon(info.$1),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(child: Text(info.$2)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class _PlacementQuestionCard extends StatefulWidget {
  const _PlacementQuestionCard({
    required this.state,
    required this.playbackFailure,
    required this.isPlaybackLoading,
    required this.isPlaying,
    required this.onPlayAudio,
  });
  final PlacementTestState state;
  final AppFailure? playbackFailure;
  final bool isPlaybackLoading, isPlaying;
  final ValueChanged<String> onPlayAudio;

  @override
  State<_PlacementQuestionCard> createState() => _PlacementQuestionCardState();
}

final class _PlacementQuestionCardState extends State<_PlacementQuestionCard> {
  final _scrollController = ScrollController();

  @override
  void didUpdateWidget(_PlacementQuestionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.question?.id != widget.state.question?.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scrollController.hasClients) {
          _scrollController.jumpTo(0);
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final question = state.question;
    final l10n = context.l10n;
    if (question == null) {
      return AppLoadingIndicator(label: l10n.placementLoading);
    }
    final theme = Theme.of(context);
    final isPronunciation =
        question.type == PlacementQuestionType.pronunciation;
    final completing = state.failedAction == PlacementTestAction.start;
    final coach = state.coach;
    final coachText = switch (coach.correct) {
      true when coach.correctStreak >= 3 => l10n.setupCoachStreak(
        coach.correctStreak,
      ),
      true => l10n.setupCoachCorrect,
      false when coach.wrongStreak >= 2 => l10n.setupCoachSupport,
      false => l10n.setupCoachEncourage,
      null => l10n.setupCoachReady,
    };
    return SetupStage(
      scrollKey: const Key('placementQuestionScroll'),
      scrollController: _scrollController,
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.placementTitle,
              key: const Key('placementHeaderTitle'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              l10n.placementProgress(
                question.progress.current,
                question.progress.total,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            TweenAnimationBuilder<double>(
              tween: Tween(
                end: question.progress.total > 0
                    ? (question.progress.current / question.progress.total)
                          .clamp(0.0, 1.0)
                    : 0,
              ),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppMetrics.questionChange,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                semanticsLabel: l10n.placementProgress(
                  question.progress.current,
                  question.progress.total,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            Row(
              children: [
                NexLingoMascot(
                  key: const Key('placementCoachMascot'),
                  size: AppMetrics.coachMascot,
                  state: state.isRecording
                      ? NexLingoMascotState.listening
                      : state.isBusy
                      ? NexLingoMascotState.thinking
                      : coach.mascot,
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      coachText,
                      key: const Key('placementCoachMessage'),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
                if (coach.correct != null)
                  Icon(
                    coach.correct!
                        ? Icons.check_circle_outline
                        : Icons.lightbulb_outline,
                    color: coach.correct!
                        ? _colors(context).success
                        : theme.colorScheme.primary,
                  ),
              ],
            ),
            if (coach.explanation?.trim().isNotEmpty ?? false)
              ExpansionTile(
                key: ValueKey('placementExplanation-${question.id}'),
                tilePadding: EdgeInsets.zero,
                title: Text(
                  l10n.setupPreviousAnswer,
                  style: theme.textTheme.labelMedium,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                    child: Text(
                      coach.explanation!,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      footer: NexLingoPrimaryButton(
        buttonKey: const Key('placementSubmitAnswerButton'),
        loading: state.isBusy,
        onPressed:
            state.isRecording ||
                (isPronunciation && state.recordedAudio == null)
            ? null
            : () => context.read<PlacementTestBloc>().add(
                completing
                    ? const PlacementTestRetried()
                    : const PlacementAnswerSubmitted(),
              ),
        icon: Icons.arrow_forward,
        label: state.isBusy
            ? l10n.placementSubmitting
            : completing
            ? l10n.tryAgain
            : isPronunciation
            ? l10n.placementSubmitRecording
            : l10n.placementSubmit,
      ),
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMetrics.questionChange,
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, animation) {
          final outgoing = child.key != ValueKey(question.id);
          return FadeTransition(
            opacity: animation,
            child: IgnorePointer(
              ignoring: outgoing,
              child: ExcludeSemantics(excluding: outgoing, child: child),
            ),
          );
        },
        child: Padding(
          key: ValueKey(question.id),
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (question.content.passage != null) ...[
                _InfoPanel(text: question.content.passage!),
                const SizedBox(height: AppSpacing.space5),
              ],
              if (question.content.audioUrl case final url?) ...[
                _ListeningAudioPanel(
                  audioUrl: url,
                  failure: widget.playbackFailure,
                  isLoading: widget.isPlaybackLoading,
                  isPlaying: widget.isPlaying,
                  enabled: !state.isBusy,
                  onPlay: widget.onPlayAudio,
                ),
                const SizedBox(height: AppSpacing.space4),
              ],
              Text(
                question.content.prompt,
                key: const Key('placementQuestionPrompt'),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.space4),
              if (isPronunciation)
                _PlacementPronunciationControls(state: state)
              else if (question.answers.isEmpty)
                TextFormField(
                  key: const Key('placementFreeTextAnswerField'),
                  initialValue: state.selectedAnswer,
                  enabled: !state.isBusy,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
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
              else ...[
                for (final answer in question.answers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                    child: _AnswerOption(
                      answer: answer,
                      selected: answer.value == state.selectedAnswer,
                      enabled: !state.isBusy,
                      onTap: () => context.read<PlacementTestBloc>().add(
                        PlacementAnswerChanged(answer.value),
                      ),
                    ),
                  ),
                if (state.answerRequiredVisible)
                  Text(
                    l10n.placementAnswerRequired,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
              ],
              if (state.failure != null && state.failedAction == null)
                AppErrorFeedback(
                  message: l10n.errorUnexpected,
                  errorIdentity: state.failure,
                ),
            ],
          ),
        ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.placementPronunciationPrompt,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (word != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space2),
            Text(
              word,
              key: const Key('placementPronunciationWord'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (question.content.ipaTranscription != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space1),
            Text(
              question.content.ipaTranscription!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: _colors(context).muted,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.space4),
          const Divider(),
          const SizedBox(height: AppSpacing.space3),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMetrics.questionChange,
            child: state.isRecording
                ? _RecordingActiveControls(
                    duration: state.recordingDuration,
                    enabled: !state.isBusy,
                  )
                : state.recordedAudio == null
                ? _RecordingStartControls(enabled: !state.isBusy)
                : _RecordingReadyControls(
                    duration: state.recordingDuration,
                    enabled: !state.isBusy,
                  ),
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
    );
  }
}

final class _RecordingStartControls extends StatelessWidget {
  const _RecordingStartControls({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        IconButton.filled(
          key: const Key('placementStartRecordingButton'),
          style: IconButton.styleFrom(
            fixedSize: const Size.square(AppMetrics.coachMascot),
            shape: const CircleBorder(),
          ),
          tooltip: context.l10n.placementStartRecording,
          onPressed: enabled
              ? () => context.read<PlacementTestBloc>().add(
                  const PlacementRecordingStarted(),
                )
              : null,
          icon: const Icon(Icons.mic_rounded),
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          context.l10n.placementStartRecording,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

final class _RecordingActiveControls extends StatelessWidget {
  const _RecordingActiveControls({
    required this.duration,
    required this.enabled,
  });

  final Duration duration;
  final bool enabled;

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
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.space3),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const SizedBox(width: AppMetrics.touchTarget),
            const SizedBox(width: AppSpacing.space3),
            IconButton.filled(
              key: const Key('placementStopRecordingButton'),
              style: IconButton.styleFrom(
                fixedSize: const Size.square(AppMetrics.coachMascot),
                shape: const CircleBorder(),
              ),
              onPressed: enabled
                  ? () => context.read<PlacementTestBloc>().add(
                      const PlacementRecordingStopped(),
                    )
                  : null,
              icon: const Icon(Icons.stop_rounded),
              tooltip: l10n.placementStopRecording,
            ),
            const SizedBox(width: AppSpacing.space3),
            IconButton(
              key: const Key('placementCancelRecordingButton'),
              style: IconButton.styleFrom(
                fixedSize: const Size.square(AppMetrics.touchTarget),
              ),
              onPressed: enabled
                  ? () => context.read<PlacementTestBloc>().add(
                      const PlacementRecordingCancelled(),
                    )
                  : null,
              tooltip: l10n.discardRecording,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          l10n.placementStopRecording,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

final class _RecordingReadyControls extends StatelessWidget {
  const _RecordingReadyControls({
    required this.duration,
    required this.enabled,
  });

  final Duration duration;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: <Widget>[
        ExcludeSemantics(
          child: Icon(
            Icons.check_circle_outline_rounded,
            color: _colors(context).success,
            size: 20,
          ),
        ),
        const SizedBox(width: AppSpacing.space2),
        Expanded(
          child: Text(
            l10n.placementRecordingReady(_formatDuration(duration)),
            key: const Key('placementRecordingReadyText'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: AppSpacing.space3),
        IconButton.filledTonal(
          key: const Key('placementRetakeRecordingButton'),
          style: IconButton.styleFrom(
            fixedSize: const Size.square(48),
            shape: const CircleBorder(),
          ),
          onPressed: enabled
              ? () => context.read<PlacementTestBloc>().add(
                  const PlacementRecordingStarted(),
                )
              : null,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: l10n.placementRetakeRecording,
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
  Widget build(BuildContext context) => NexLingoSelectionOption(
    label: answer.value,
    selected: selected,
    onTap: enabled ? onTap : null,
    leading: Text(answer.label, style: Theme.of(context).textTheme.labelLarge),
  );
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
    required this.isPlaying,
    required this.enabled,
    required this.onPlay,
  });

  final String audioUrl;
  final AppFailure? failure;
  final bool isLoading;
  final bool isPlaying;
  final bool enabled;
  final ValueChanged<String> onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final active = isPlaying || isLoading;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
      child: Row(
        children: [
          IconButton.filledTonal(
            key: const Key('placementPlayListeningAudioButton'),
            tooltip: active ? l10n.setupStopAudio : l10n.listenToReference,
            onPressed: enabled || active ? () => onPlay(audioUrl) : null,
            icon: Icon(active ? Icons.stop_rounded : Icons.play_arrow_rounded),
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active ? l10n.setupStopAudio : l10n.listenToReference,
                  style: theme.textTheme.labelLarge,
                ),
                if (failure != null)
                  AppErrorFeedback(
                    message: l10n.errorUnexpected,
                    errorIdentity: failure,
                  ),
              ],
            ),
          ),
        ],
      ),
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
