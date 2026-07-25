import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/assessment_result_card.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/recording_controls.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/recoverable_error_panel.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/upload_progress_panel.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

final class PronunciationPracticeScreen extends StatelessWidget {
  const PronunciationPracticeScreen({required this.exerciseId, super.key});

  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PronunciationPracticeBloc>(
      create: (_) =>
          getIt<PronunciationPracticeBloc>()..add(LoadExercise(exerciseId)),
      child: _PracticeScreenContent(exerciseId: exerciseId),
    );
  }
}

final class _PracticeScreenContent extends StatelessWidget {
  const _PracticeScreenContent({required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.pronunciationPractice)),
      body: BlocConsumer<PronunciationPracticeBloc, PronunciationPracticeState>(
        listenWhen: (previous, current) =>
            (previous.status == PronunciationPracticeStatus.uploadCancelling &&
                current.status == PronunciationPracticeStatus.recorded) ||
            (previous.status == PronunciationPracticeStatus.uploading &&
                current.status == PronunciationPracticeStatus.recorded &&
                current.uploadProgress == 0),
        listener: (context, state) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.uploadCancelled)));
        },
        builder: (context, state) {
          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: _PracticeBody(exerciseId: exerciseId, state: state),
              ),
            ),
          );
        },
      ),
    );
  }
}

final class _PracticeBody extends StatelessWidget {
  const _PracticeBody({required this.exerciseId, required this.state});

  final String exerciseId;
  final PronunciationPracticeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (state.status == PronunciationPracticeStatus.initial ||
        state.status == PronunciationPracticeStatus.loadingExercise) {
      return AppLoadingIndicator(label: l10n.loadingExercise);
    }

    final exercise = state.exercise;
    if (exercise == null) {
      final failure = state.failure;
      return AppErrorState(
        title: l10n.errorUnexpected,
        message: failure?.message ?? l10n.errorUnexpected,
        onRetry: () => context.read<PronunciationPracticeBloc>().add(
          LoadExercise(exerciseId),
        ),
        retryLabel: l10n.tryAgain,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        _TargetSentencePanel(exercise: exercise),
        if (exercise.referenceAudioUrl != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          _ReferenceAudioPanel(state: state),
        ],
        const SizedBox(height: AppSpacing.lg),
        _StateContent(state: state),
      ],
    );
  }
}

final class _TargetSentencePanel extends StatelessWidget {
  const _TargetSentencePanel({required this.exercise});

  final PronunciationExercise exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              context.l10n.targetSentence,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(exercise.targetText, style: theme.textTheme.headlineSmall),
            if (exercise.translation case final translation?) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Text(
                translation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _ReferenceAudioPanel extends StatelessWidget {
  const _ReferenceAudioPanel({required this.state});

  final PronunciationPracticeState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PronunciationPracticeBloc>();
    final isPlaying =
        state.status == PronunciationPracticeStatus.playingReference;
    final disabled =
        state.status == PronunciationPracticeStatus.recording ||
        state.status == PronunciationPracticeStatus.uploading;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      leading: const Icon(Icons.hearing),
      title: Text(context.l10n.listenToReference),
      trailing: IconButton.filledTonal(
        onPressed: disabled
            ? null
            : () => bloc.add(
                isPlaying ? const StopAudio() : const PlayReferenceAudio(),
              ),
        icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
        tooltip: isPlaying
            ? context.l10n.stopAudio
            : context.l10n.playReference,
      ),
    );
  }
}

final class _StateContent extends StatelessWidget {
  const _StateContent({required this.state});

  final PronunciationPracticeState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PronunciationPracticeBloc>();
    final l10n = context.l10n;

    return switch (state.status) {
      PronunciationPracticeStatus.ready ||
      PronunciationPracticeStatus.playingReference => RecordingControls(
        status: state.status,
        recordingDuration: state.recordingDuration,
        amplitude: state.amplitude,
        onStartRecording: () => bloc.add(const StartRecording()),
        onStopRecording: () => bloc.add(const StopRecording()),
        onCancelRecording: () => bloc.add(const CancelRecording()),
      ),
      PronunciationPracticeStatus.requestingPermission => AppLoadingIndicator(
        label: l10n.requestPermission,
      ),
      PronunciationPracticeStatus.permissionDenied ||
      PronunciationPracticeStatus.permissionPermanentlyDenied =>
        _PermissionPanel(status: state.status),
      PronunciationPracticeStatus.recording => RecordingControls(
        status: state.status,
        recordingDuration: state.recordingDuration,
        amplitude: state.amplitude,
        onStartRecording: () => bloc.add(const StartRecording()),
        onStopRecording: () => bloc.add(const StopRecording()),
        onCancelRecording: () => bloc.add(const CancelRecording()),
      ),
      PronunciationPracticeStatus.recorded ||
      PronunciationPracticeStatus.playingRecording => _RecordedActions(
        state: state,
      ),
      PronunciationPracticeStatus.uploading => UploadProgressPanel(
        progress: state.uploadProgress ?? 0,
        canCancel: state.uploadCanBeCancelled,
        onCancel: () => bloc.add(const CancelUpload()),
      ),
      PronunciationPracticeStatus.uploadCancelling => AppLoadingIndicator(
        label: l10n.uploadCancelled,
      ),
      PronunciationPracticeStatus.assessmentSuccess => _AssessmentSuccess(
        state: state,
      ),
      PronunciationPracticeStatus.recoverableError => _RecoverableFailure(
        state: state,
      ),
      PronunciationPracticeStatus.modelNotReady => RecoverableErrorPanel(
        title: l10n.servicePreparing,
        message: state.failureDetails?.message ?? l10n.modelNotReadyMessage,
        onRetrySameRecording: () => bloc.add(const RetryUpload()),
        onRetake: () => bloc.add(const RetakeRecording()),
      ),
      PronunciationPracticeStatus.requestInProgress => RecoverableErrorPanel(
        title: l10n.requestInProgress,
        message: state.failureDetails?.message ?? l10n.requestInProgress,
        onRetrySameRecording: () => bloc.add(const RetryUpload()),
        onRetake: () => bloc.add(const RetakeRecording()),
      ),
      PronunciationPracticeStatus.terminalError => RecoverableErrorPanel(
        title: l10n.assessmentUnavailable,
        message: state.failure?.message ?? l10n.assessmentUnavailable,
        onRetrySameRecording: () => bloc.add(const RetryUpload()),
        onRetake: () => bloc.add(const RetakeRecording()),
        onStartNewAssessment: () =>
            bloc.add(const StartNewAssessmentAfterFailure()),
      ),
      PronunciationPracticeStatus.initial ||
      PronunciationPracticeStatus.loadingExercise => AppLoadingIndicator(
        label: l10n.loadingExercise,
      ),
    };
  }
}

final class _PermissionPanel extends StatelessWidget {
  const _PermissionPanel({required this.status});

  final PronunciationPracticeStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PronunciationPracticeBloc>();
    final permanentlyDenied =
        status == PronunciationPracticeStatus.permissionPermanentlyDenied;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: <Widget>[
            const Icon(Icons.mic_off_outlined, size: 40),
            const SizedBox(height: AppSpacing.md),
            Text(
              permanentlyDenied
                  ? l10n.microphonePermissionPermanentlyDenied
                  : l10n.microphonePermissionDenied,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              permanentlyDenied
                  ? l10n.microphonePermissionPermanentlyDeniedExplanation
                  : l10n.microphonePermissionDeniedExplanation,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () => bloc.add(
                permanentlyDenied
                    ? const OpenAppSettings()
                    : const RequestMicrophonePermission(),
              ),
              icon: Icon(permanentlyDenied ? Icons.settings : Icons.mic),
              label: Text(
                permanentlyDenied ? l10n.openSettings : l10n.requestPermission,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _RecordedActions extends StatelessWidget {
  const _RecordedActions({required this.state});

  final PronunciationPracticeState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PronunciationPracticeBloc>();
    final l10n = context.l10n;
    final playing =
        state.status == PronunciationPracticeStatus.playingRecording;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          onPressed: state.canSubmit
              ? () => bloc.add(const SubmitAssessment())
              : null,
          icon: const Icon(Icons.send_rounded),
          label: Text(l10n.submitAssessment),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: <Widget>[
            Tooltip(
              message: l10n.discardRecording,
              child: IconButton.filledTonal(
                onPressed: () => bloc.add(const DiscardRecording()),
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(48),
                  backgroundColor: colorScheme.errorContainer,
                  foregroundColor: colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _RecordedSecondaryActionButton(
                onPressed: () => bloc.add(
                  playing ? const StopAudio() : const PlayRecording(),
                ),
                icon: playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                label: l10n.playRecording,
                foregroundColor: playing
                    ? colorScheme.error
                    : colorScheme.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _RecordedSecondaryActionButton(
                onPressed: () => bloc.add(const RetakeRecording()),
                icon: Icons.mic_rounded,
                label: l10n.reRecord,
                foregroundColor: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

final class _RecordedSecondaryActionButton extends StatelessWidget {
  const _RecordedSecondaryActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.foregroundColor,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: foregroundColor,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        textStyle: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 20),
            const SizedBox(width: AppSpacing.xs),
            Text(label, maxLines: 1, softWrap: false),
          ],
        ),
      ),
    );
  }
}

final class _AssessmentSuccess extends StatelessWidget {
  const _AssessmentSuccess({required this.state});

  final PronunciationPracticeState state;

  @override
  Widget build(BuildContext context) {
    final result = state.assessmentResult;
    if (result == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AssessmentResultCard(
          result: result,
          onRetry: () => context.read<PronunciationPracticeBloc>().add(
            LoadExercise(state.exercise!.id),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            FilledButton.icon(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                }
              },
              icon: const Icon(Icons.arrow_forward),
              label: Text(context.l10n.continueToNext),
            ),
          ],
        ),
      ],
    );
  }
}

final class _RecoverableFailure extends StatelessWidget {
  const _RecoverableFailure({required this.state});

  final PronunciationPracticeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PronunciationPracticeBloc>();
    final hasPreservedRecording =
        state.submissionSession != null || state.recordedAudio != null;
    if (!hasPreservedRecording) {
      final failure = state.failure;
      return AppErrorState(
        title: l10n.errorUnexpected,
        message: failure?.message ?? l10n.errorUnexpected,
        onRetry: () => bloc.add(LoadExercise(state.exercise!.id)),
        retryLabel: l10n.tryAgain,
      );
    }
    return RecoverableErrorPanel(
      title: l10n.assessmentUnavailable,
      message: state.failure?.message ?? l10n.assessmentUnavailable,
      onRetrySameRecording: () => bloc.add(const RetryUpload()),
      onRetake: () => bloc.add(const RetakeRecording()),
    );
  }
}
