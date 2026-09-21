import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/show_logout_confirmation.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/bloc/placement_test_bloc.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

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
  AppFailure? _listeningPlaybackFailure;
  bool _listeningAudioLoading = false;
  bool _dialogOpen = false;
  bool _hasEnteredTest = false;
  bool _exiting = false;
  bool _introFailureDismissed = false;

  @override
  void initState() {
    super.initState();
    _bloc = PlacementTestBloc(
      repository: widget.repository,
      recordingRepository: widget.audioRecordingRepository,
    );
  }

  @override
  void dispose() {
    unawaited(widget.audioPlaybackRepository.stop());
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PlacementTestBloc>.value(
      value: _bloc,
      child: BlocConsumer<PlacementTestBloc, PlacementTestState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.failure != current.failure,
        listener: (context, state) {
          _introFailureDismissed = false;
          if (state.status == PlacementTestStatus.skipSucceeded) {
            widget.onSetupStatusRefreshRequested();
          }
          if (state.question != null) _hasEnteredTest = true;
          if (state.status == PlacementTestStatus.question &&
              state.failure != null &&
              state.failedAction != null) {
            unawaited(_showSubmitFailure());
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
            child: Column(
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
                if (intro &&
                    state.failure != null &&
                    !_introFailureDismissed) ...<Widget>[
                  MaterialBanner(
                    key: const Key('placementIntroErrorBanner'),
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.errorContainer,
                    leading: Icon(
                      Icons.error_outline_rounded,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    content: Text(
                      context.l10n.placementIntroFailureMessage,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    actions: <Widget>[
                      IconButton(
                        key: const Key('placementIntroErrorCloseButton'),
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            setState(() => _introFailureDismissed = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space4),
                ],
                AbsorbPointer(
                  absorbing: _exiting,
                  child: _buildState(context, state),
                ),
              ],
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
      PlacementTestStatus.skipSucceeded => AppLoadingIndicator(
        label: l10n.onboardingLoadingStatus,
      ),
      PlacementTestStatus.failure => AppErrorState(
        title: l10n.placementErrorTitle,
        message: state.failure?.message ?? l10n.errorUnexpected,
        retryLabel: l10n.tryAgain,
        onRetry: () =>
            context.read<PlacementTestBloc>().add(const PlacementTestRetried()),
      ),
      PlacementTestStatus.question ||
      PlacementTestStatus.submitting => _PlacementQuestionCard(
        state: state,
        playbackFailure: _listeningPlaybackFailure,
        isPlaybackLoading: _listeningAudioLoading,
        onPlayAudio: _playListeningAudio,
      ),
      PlacementTestStatus.result => _PlacementResultCard(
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
      final exit = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          key: const Key('placementExitDialog'),
          title: Text(l10n.placementExitTitle),
          content: Text(l10n.placementExitMessage),
          actions: <Widget>[
            TextButton(
              key: const Key('placementExitCancelButton'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.placementLogoutCancel),
            ),
            FilledButton(
              key: const Key('placementExitConfirmButton'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.placementExitAction),
            ),
          ],
        ),
      );
      if (exit == true && mounted) await _exitToIntro();
    } finally {
      _dialogOpen = false;
    }
  }

  Future<void> _showSubmitFailure() async {
    if (_dialogOpen || _exiting) return;
    _dialogOpen = true;
    final l10n = context.l10n;
    try {
      final exit = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          key: const Key('placementSubmitFailureDialog'),
          title: Text(l10n.placementSubmitFailureTitle),
          content: Text(l10n.placementSubmitFailureMessage),
          actions: <Widget>[
            TextButton(
              key: const Key('placementErrorExitButton'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.placementExitLater),
            ),
            FilledButton(
              key: const Key('placementErrorContinueButton'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.placementContinueTest),
            ),
          ],
        ),
      );
      if (exit == true && mounted) await _exitToIntro();
    } finally {
      _dialogOpen = false;
    }
  }

  Future<void> _exitToIntro() async {
    if (_exiting || _bloc.state.isBusy) return;
    setState(() => _exiting = true);
    await widget.audioPlaybackRepository.stop();
    if (!mounted) return;
    _bloc.add(const PlacementTestExited());
    setState(() {
      _exiting = false;
      _listeningPlaybackFailure = null;
      _listeningAudioLoading = false;
    });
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
    return _SurfaceCard(
      key: const Key('placementIntroCard'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _PlacementHeader(
            icon: Icons.psychology_alt_rounded,
            title: l10n.placementIntroTitle,
            subtitle: l10n.placementIntroDescription,
          ),
          const SizedBox(height: AppSpacing.space5),
          FilledButton.icon(
            key: const Key('placementStartSurveyButton'),
            onPressed: isBusy ? null : onStart,
            icon: isBusy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_rounded),
            label: Text(
              isResume ? l10n.placementResumeSurvey : l10n.placementStartTest,
            ),
          ),
          if (allowSkip) ...<Widget>[
            const SizedBox(height: AppSpacing.space3),
            TextButton.icon(
              key: const Key('placementSkipButton'),
              onPressed: isBusy ? null : onSkip,
              icon: const Icon(Icons.skip_next_rounded),
              label: Text(l10n.placementSkip),
            ),
          ],
        ],
      ),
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
    required this.state,
    required this.playbackFailure,
    required this.isPlaybackLoading,
    required this.onPlayAudio,
    super.key,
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
    final isSubmitting = state.isBusy;
    final isPronunciation =
        question.type == PlacementQuestionType.pronunciation;
    final isCompletionRetry =
        state.failedAction == PlacementTestAction.complete ||
        state.failedAction == PlacementTestAction.result;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _PlacementHeader(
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
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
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
          if (state.failure != null && state.failedAction == null) ...<Widget>[
            const SizedBox(height: AppSpacing.space4),
            _FailureBanner(message: l10n.errorUnexpected),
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
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (question.content.ipaTranscription != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space1),
            Text(
              question.content.ipaTranscription!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: _colors(context).muted,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.space4),
          const Divider(),
          const SizedBox(height: AppSpacing.space3),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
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
            fixedSize: const Size.square(56),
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
            const SizedBox(width: 48),
            const SizedBox(width: AppSpacing.space3),
            IconButton.filled(
              key: const Key('placementStopRecordingButton'),
              style: IconButton.styleFrom(
                fixedSize: const Size.square(56),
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
              style: IconButton.styleFrom(fixedSize: const Size.square(48)),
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
          _PlacementHeader(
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
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(l10n.placementContinueGoal),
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

final class _PlacementHeader extends StatelessWidget {
  const _PlacementHeader({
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
          key: const Key('placementHeaderTitle'),
          style: theme.textTheme.titleLarge?.copyWith(
            color: _colors(context).title,
            fontWeight: FontWeight.w700,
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
                context.l10n.errorUnexpected,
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
                const Text('-'),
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
