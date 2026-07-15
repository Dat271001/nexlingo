import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/device_class.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/core/responsive/responsive_info.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/assessment_result_card.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/recording_controls.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/reference_audio_player.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

/// Screen for pronunciation practice with recording and assessment.
final class PronunciationPracticeScreen extends StatelessWidget {
  const PronunciationPracticeScreen({
    required this.exerciseId,
    super.key,
  });

  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<PronunciationPracticeBloc>()..add(LoadExercise(exerciseId)),
      child: const _PracticeScreenContent(),
    );
  }
}

class _PracticeScreenContent extends StatelessWidget {
  const _PracticeScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.pronunciationPractice),
      ),
      body: BlocListener<PronunciationPracticeBloc, PronunciationPracticeState>(
        listener: _handleStateChanges,
        child: ResponsiveBuilder(
          builder: (context, info) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(
                info.deviceClass == DeviceClass.compact
                    ? AppSpacing.md
                    : AppSpacing.lg,
              ),
              child: BlocBuilder<PronunciationPracticeBloc,
                  PronunciationPracticeState>(
                builder: (context, state) {
                  return _buildContent(context, state, info);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void _handleStateChanges(
    BuildContext context,
    PronunciationPracticeState state,
  ) {
    // Show snackbars for certain state changes
    if (state.status == PronunciationPracticeStatus.error &&
        state.failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.failure!.message)),
      );
    }
  }

  Widget _buildContent(
    BuildContext context,
    PronunciationPracticeState state,
    ResponsiveInfo info,
  ) {
    final l10n = context.l10n;

    // Loading exercise
    if (state.status == PronunciationPracticeStatus.loadingExercise) {
      return AppLoadingIndicator(label: l10n.loadingExercise);
    }

    // Error state
    if (state.status == PronunciationPracticeStatus.error) {
      return AppErrorState(
        title: l10n.errorUnexpected,
        message: state.failure?.message ?? l10n.errorUnexpected,
        onRetry: () {
          final exercise = state.exercise;
          if (exercise != null) {
            context.read<PronunciationPracticeBloc>().add(
                  LoadExercise(exercise.id),
                );
          }
        },
      );
    }

    final exercise = state.exercise;
    if (exercise == null) {
      return AppErrorState(
        title: l10n.errorUnexpected,
        message: l10n.errorUnexpected,
        onRetry: () {},
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Target sentence and translation
        _TargetSentenceSection(
          targetText: exercise.targetText,
          translation: exercise.translation,
        ),
        const SizedBox(height: AppSpacing.lg),

        // Reference audio player
        ReferenceAudioPlayer(
          exercise: exercise,
          status: state.status,
          onPlay: () => context
              .read<PronunciationPracticeBloc>()
              .add(PlayReferenceAudio()),
          onStop: () =>
              context.read<PronunciationPracticeBloc>().add(StopAudio()),
        ),
        const SizedBox(height: AppSpacing.xl),

        // State-specific content
        _buildStateSpecificContent(context, state),
      ],
    );
  }

  Widget _buildStateSpecificContent(
    BuildContext context,
    PronunciationPracticeState state,
  ) {
    return switch (state.status) {
      PronunciationPracticeStatus.permissionRequired ||
      PronunciationPracticeStatus.permissionDenied ||
      PronunciationPracticeStatus.permissionPermanentlyDenied =>
        _PermissionSection(status: state.status),
      PronunciationPracticeStatus.exerciseLoaded ||
      PronunciationPracticeStatus.recording =>
        _RecordingSection(
          status: state.status,
          recordingDuration: state.recordingDuration,
          amplitude: state.amplitude,
        ),
      PronunciationPracticeStatus.recorded => _RecordedSection(state: state),
      PronunciationPracticeStatus.uploading => _UploadingSection(
          progress: state.uploadProgress,
        ),
      PronunciationPracticeStatus.assessmentSuccess =>
        _AssessmentSuccessSection(state: state),
      PronunciationPracticeStatus.modelNotReady =>
        _ModelNotReadySection(state: state),
      _ => const SizedBox.shrink(),
    };
  }
}

// Target sentence display
class _TargetSentenceSection extends StatelessWidget {
  const _TargetSentenceSection({
    required this.targetText,
    this.translation,
  });

  final String targetText;
  final String? translation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.targetSentence,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              targetText,
              style: theme.textTheme.headlineSmall,
            ),
            if (translation != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                translation!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Permission states
class _PermissionSection extends StatelessWidget {
  const _PermissionSection({required this.status});

  final PronunciationPracticeStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bloc = context.read<PronunciationPracticeBloc>();

    final isPermanentlyDenied =
        status == PronunciationPracticeStatus.permissionPermanentlyDenied;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Icon(
              Icons.mic_off,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              isPermanentlyDenied
                  ? l10n.microphonePermissionPermanentlyDenied
                  : l10n.microphonePermissionRequired,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              isPermanentlyDenied
                  ? l10n.microphonePermissionPermanentlyDeniedExplanation
                  : l10n.microphonePermissionExplanation,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () {
                if (isPermanentlyDenied) {
                  bloc.add(OpenAppSettings());
                } else {
                  bloc.add(RequestMicrophonePermission());
                }
              },
              icon: Icon(isPermanentlyDenied ? Icons.settings : Icons.mic),
              label: Text(
                isPermanentlyDenied
                    ? l10n.openSettings
                    : l10n.requestPermission,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Recording section
class _RecordingSection extends StatelessWidget {
  const _RecordingSection({
    required this.status,
    this.recordingDuration,
    this.amplitude,
  });

  final PronunciationPracticeStatus status;
  final Duration? recordingDuration;
  final double? amplitude;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PronunciationPracticeBloc>();

    return Center(
      child: RecordingControls(
        status: status,
        recordingDuration: recordingDuration,
        amplitude: amplitude,
        onStartRecording: () => bloc.add(StartRecording()),
        onStopRecording: () => bloc.add(StopRecording()),
      ),
    );
  }
}

// Recorded section with playback and submit
class _RecordedSection extends StatelessWidget {
  const _RecordedSection({required this.state});

  final PronunciationPracticeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PronunciationPracticeBloc>();
    final isPlaying =
        state.status == PronunciationPracticeStatus.playingRecording;

    return Column(
      children: [
        // Playback controls
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            OutlinedButton.icon(
              onPressed: () => bloc.add(DiscardRecording()),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.discardRecording),
            ),
            FilledButton.tonalIcon(
              onPressed: isPlaying
                  ? () => bloc.add(StopAudio())
                  : () => bloc.add(PlayRecording()),
              icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
              label: Text(l10n.playRecording),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Submit button
        FilledButton.icon(
          onPressed:
              state.canSubmit ? () => bloc.add(SubmitAssessment()) : null,
          icon: const Icon(Icons.send),
          label: Text(l10n.submitAssessment),
        ),
        const SizedBox(height: AppSpacing.md),

        // Re-record button
        TextButton.icon(
          onPressed: () => bloc.add(DiscardRecording()),
          icon: const Icon(Icons.mic),
          label: Text(l10n.reRecord),
        ),
      ],
    );
  }
}

// Uploading section
class _UploadingSection extends StatelessWidget {
  const _UploadingSection({this.progress});

  final double? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            AppLoadingIndicator(label: l10n.uploading),
            if (progress != null) ...[
              const SizedBox(height: AppSpacing.md),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${(progress! * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Assessment success section
class _AssessmentSuccessSection extends StatelessWidget {
  const _AssessmentSuccessSection({required this.state});

  final PronunciationPracticeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PronunciationPracticeBloc>();
    final result = state.assessmentResult;

    if (result == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        AssessmentResultCard(result: result),
        const SizedBox(height: AppSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            OutlinedButton.icon(
              onPressed: () => bloc.add(RetryExercise()),
              icon: const Icon(Icons.replay),
              label: Text(l10n.retryExercise),
            ),
            FilledButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_forward),
              label: Text(l10n.continueToNext),
            ),
          ],
        ),
      ],
    );
  }
}

// MODEL_NOT_READY section
class _ModelNotReadySection extends StatelessWidget {
  const _ModelNotReadySection({required this.state});

  final PronunciationPracticeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bloc = context.read<PronunciationPracticeBloc>();

    return Card(
      color: theme.colorScheme.surfaceVariant,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Icon(
              Icons.schedule,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.modelNotReadyTitle,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.modelNotReadyMessage,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                OutlinedButton.icon(
                  onPressed: () => bloc.add(DiscardRecording()),
                  icon: const Icon(Icons.mic),
                  label: Text(l10n.reRecord),
                ),
                FilledButton.icon(
                  onPressed: () => bloc.add(RetryUpload()),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retryUpload),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
