import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_practice_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_practice_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_practice_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_practice_result_panel.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_practice_wave.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/recording_controls.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_button_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';

final class IpaPracticeScreen extends StatelessWidget {
  const IpaPracticeScreen({
    required this.phonemeId,
    required this.exampleWordId,
    this.repository,
    this.recordingRepository,
    this.playbackRepository,
    this.permissionRepository,
    this.onAssignmentResult,
    super.key,
  });

  final int? phonemeId;
  final int? exampleWordId;
  final PronunciationLearningRepository? repository;
  final AudioRecordingRepository? recordingRepository;
  final AudioPlaybackRepository? playbackRepository;
  final PermissionRepository? permissionRepository;
  final Future<Result<void>> Function(int resultRefId)? onAssignmentResult;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<IpaPracticeBloc>(
      create: (_) =>
          IpaPracticeBloc(
            repository: repository ?? getIt<PronunciationLearningRepository>(),
            recordingRepository:
                recordingRepository ?? getIt<AudioRecordingRepository>(),
            playbackRepository:
                playbackRepository ?? getIt<AudioPlaybackRepository>(),
            permissionRepository:
                permissionRepository ?? getIt<PermissionRepository>(),
          )..add(
            IpaPracticeStarted(
              phonemeId: phonemeId ?? -1,
              exampleWordId: exampleWordId ?? -1,
            ),
          ),
      child: _IpaPracticeView(onAssignmentResult: onAssignmentResult),
    );
  }
}

final class _IpaPracticeView extends StatefulWidget {
  const _IpaPracticeView({this.onAssignmentResult});
  final Future<Result<void>> Function(int resultRefId)? onAssignmentResult;

  @override
  State<_IpaPracticeView> createState() => _IpaPracticeViewState();
}

final class _IpaPracticeViewState extends State<_IpaPracticeView> {
  bool _leaveConfirmed = false;
  bool _assignmentSubmitStarted = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<IpaPracticeBloc, IpaPracticeState>(
      listenWhen: (previous, current) =>
          current.status == IpaPracticeStatus.result &&
          previous.result?.practiceId != current.result?.practiceId,
      listener: (context, state) {
        final submit = widget.onAssignmentResult;
        final resultId = state.result?.practiceId;
        if (submit == null || _assignmentSubmitStarted) return;
        _assignmentSubmitStarted = true;
        if (resultId == null || resultId <= 0) {
          AppNotification.showError(message: context.l10n.roundSubmitFailure);
          return;
        }
        unawaited(
          submit(resultId).then((result) {
            if (context.mounted && result.isFailure) {
              AppNotification.showError(
                message:
                    result.failureOrNull?.message ??
                    context.l10n.roundSubmitFailure,
              );
            }
          }),
        );
      },
      child: BlocBuilder<IpaPracticeBloc, IpaPracticeState>(
        // High-frequency microphone updates belong to the controls only.
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.target != current.target ||
            previous.failure != current.failure ||
            previous.result != current.result,
        builder: (context, state) {
          final confirmLeave = _shouldConfirmLeave(state);
          final blockLeave = _shouldBlockLeave(state);
          return PopScope<void>(
            canPop: _leaveConfirmed || (!confirmLeave && !blockLeave),
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop || blockLeave || !confirmLeave || _leaveConfirmed) {
                return;
              }
              final leave = await _confirmDiscard(context);
              if (!mounted || !leave) {
                return;
              }
              setState(() => _leaveConfirmed = true);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && context.canPop()) {
                  context.pop();
                }
              });
            },
            child: Scaffold(
              backgroundColor: _colors(context).background,
              appBar: nexLingoAppBar(
                context,
                title: Text(context.l10n.ipaPracticeTitle),
              ),
              body: SafeArea(top: false, child: _IpaPracticeBody(state: state)),
            ),
          );
        },
      ),
    );
  }

  bool _shouldConfirmLeave(IpaPracticeState state) {
    return switch (state.status) {
      IpaPracticeStatus.recording ||
      IpaPracticeStatus.recorded ||
      IpaPracticeStatus.playingRecording => true,
      _ => false,
    };
  }

  bool _shouldBlockLeave(IpaPracticeState state) {
    return state.status == IpaPracticeStatus.submitting;
  }

  Future<bool> _confirmDiscard(BuildContext context) async {
    final l10n = context.l10n;
    final result = await showNexLingoDialog(
      context: context,
      dialogKey: const Key('ipaPracticeDiscardDialog'),
      title: l10n.ipaPracticeDiscardDialogTitle,
      message: l10n.ipaPracticeDiscardDialogMessage,
      primaryLabel: l10n.ipaPracticeDiscardDialogDiscard,
      primaryKey: const Key('ipaPracticeDiscardConfirmButton'),
      secondaryLabel: l10n.ipaPracticeDiscardDialogKeep,
      secondaryKey: const Key('ipaPracticeKeepPracticingButton'),
      destructive: true,
    );
    return result == NexLingoDialogResult.primary;
  }
}

final class _IpaPracticeBody extends StatelessWidget {
  const _IpaPracticeBody({required this.state});

  final IpaPracticeState state;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      IpaPracticeStatus.initial ||
      IpaPracticeStatus.loadingTarget => AppLoadingIndicator(
        key: const Key('ipaPracticeLoadingTarget'),
        label: context.l10n.ipaPracticeLoadingTarget,
      ),
      IpaPracticeStatus.failure when state.target == null => AppErrorState(
        key: const Key('ipaPracticeFailure'),
        title: context.l10n.ipaPracticeTargetUnavailableTitle,
        message: _ipaPracticeFailureMessage(context, state),
      ),
      _ => _LoadedPracticeBody(state: state),
    };
  }
}

final class _LoadedPracticeBody extends StatelessWidget {
  const _LoadedPracticeBody({required this.state});

  final IpaPracticeState state;

  @override
  Widget build(BuildContext context) {
    final target = state.target;
    final phoneme = state.phoneme;
    if (target == null || phoneme == null) {
      return AppErrorState(
        key: const Key('ipaPracticeFailure'),
        title: context.l10n.ipaPracticeTargetUnavailableTitle,
        message: _ipaPracticeFailureMessage(context, state),
      );
    }

    return ResponsiveBuilder(
      builder: (context, info) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.readableMaxWidth,
            ),
            child: ListView(
              key: const Key('ipaPracticeLoaded'),
              padding: ContentConstraints.pagePadding(info.width),
              children: <Widget>[
                _TargetPanel(phoneme: phoneme, target: target),
                const IpaPracticeWave(),
                const SizedBox(height: AppSpacing.space4),
                BlocBuilder<IpaPracticeBloc, IpaPracticeState>(
                  builder: (context, current) => _StatePanel(state: current),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

final class _TargetPanel extends StatelessWidget {
  const _TargetPanel({required this.phoneme, required this.target});

  final IpaPhoneme phoneme;
  final IpaPracticeTarget target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(context);
    final example = target.exampleWord;
    final word = _trimmedOrNull(example.word);
    final transcription = _trimmedOrNull(example.ipaTranscription);
    final languageCode = Localizations.localeOf(context).languageCode;
    final phonemeName = _trimmedOrNull(phoneme.name.resolve(languageCode));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width:
                AppSpacing.space20 *
                (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
                  1.0,
                  1.5,
                ),
            constraints: const BoxConstraints(minHeight: AppSpacing.space20),
            padding: const EdgeInsets.all(AppSpacing.space2),
            decoration: BoxDecoration(
              color: colors.primarySubtle,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              phoneme.symbol,
              textAlign: TextAlign.center,
              style: theme.textTheme.displayLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.space4),
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(left: AppSpacing.space4),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: colors.selectedBorder)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.space1,
                    children: [
                      Text(
                        '${context.l10n.ipaPracticePhonemeLabel}:',
                        style: theme.textTheme.titleMedium,
                      ),
                      if (phonemeName != null && phonemeName != phoneme.symbol)
                        Text(phonemeName, style: theme.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    context.l10n.ipaPracticeExampleLabel,
                    style: theme.textTheme.bodyMedium,
                  ),
                  Wrap(
                    spacing: AppSpacing.space3,
                    runSpacing: AppSpacing.space1,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        word ??
                            context.l10n.ipaPracticeExampleFallback(example.id),
                        style: theme.textTheme.headlineLarge,
                      ),
                      if (transcription != null)
                        Text(
                          transcription,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _StatePanel extends StatelessWidget {
  const _StatePanel({required this.state});

  final IpaPracticeState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<IpaPracticeBloc>();
    return switch (state.status) {
      IpaPracticeStatus.permissionNeeded => _PermissionPanel(
        title: context.l10n.microphonePermissionRequired,
        message: context.l10n.microphonePermissionExplanation,
        actionLabel: context.l10n.requestPermission,
        icon: Icons.mic_none_rounded,
        onPressed: () => bloc.add(const IpaPracticeRecordPressed()),
      ),
      IpaPracticeStatus.permissionDenied => _PermissionPanel(
        title: context.l10n.microphonePermissionDenied,
        message: context.l10n.microphonePermissionDeniedExplanation,
        actionLabel: context.l10n.requestPermission,
        icon: Icons.mic_off_outlined,
        onPressed: () => bloc.add(const IpaPracticeRecordPressed()),
      ),
      IpaPracticeStatus.permissionPermanentlyDenied => _PermissionPanel(
        title: context.l10n.microphonePermissionPermanentlyDenied,
        message: context.l10n.microphonePermissionPermanentlyDeniedExplanation,
        actionLabel: context.l10n.openSettings,
        icon: Icons.settings_outlined,
        onPressed: () => unawaited(bloc.openAppSettings()),
      ),
      IpaPracticeStatus.ready => KeyedSubtree(
        key: const Key('ipaPracticeReady'),
        child: RecordingControls(
          isRecording: false,
          canRecord: true,
          recordingDuration: state.recordingDuration,
          amplitude: state.amplitude,
          readyTitle: context.l10n.ipaPracticeReadyTitle,
          readyMessage: context.l10n.ipaPracticeReadyMessage,
          onStartRecording: () => bloc.add(const IpaPracticeRecordPressed()),
          onStopRecording: () =>
              bloc.add(const IpaPracticeStopRecordingPressed()),
          onCancelRecording: () =>
              bloc.add(const IpaPracticeCancelRecordingPressed()),
        ),
      ),
      IpaPracticeStatus.recording => KeyedSubtree(
        key: const Key('ipaPracticeRecording'),
        child: RecordingControls(
          isRecording: true,
          canRecord: false,
          recordingDuration: state.recordingDuration,
          amplitude: state.amplitude,
          onStartRecording: () => bloc.add(const IpaPracticeRecordPressed()),
          onStopRecording: () =>
              bloc.add(const IpaPracticeStopRecordingPressed()),
          onCancelRecording: () =>
              bloc.add(const IpaPracticeCancelRecordingPressed()),
        ),
      ),
      IpaPracticeStatus.recorded ||
      IpaPracticeStatus.playingRecording ||
      IpaPracticeStatus.submitting => _RecordedActions(state: state),
      IpaPracticeStatus.result => _ResultActions(state: state),
      IpaPracticeStatus.failure => AppErrorState(
        key: const Key('ipaPracticeFailure'),
        title: context.l10n.ipaPracticeTargetUnavailableTitle,
        message: _ipaPracticeFailureMessage(context, state),
      ),
      IpaPracticeStatus.initial || IpaPracticeStatus.loadingTarget =>
        AppLoadingIndicator(label: context.l10n.ipaPracticeLoadingTarget),
    };
  }
}

final class _PermissionPanel extends StatelessWidget {
  const _PermissionPanel({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.icon,
    required this.onPressed,
  });

  final String title;
  final String message;
  final String actionLabel;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(context);
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Icon(icon, size: 40, color: theme.colorScheme.primary),
            const SizedBox(height: AppSpacing.space3),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.title,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.body),
            ),
            const SizedBox(height: AppSpacing.space4),
            Align(
              child: FilledButton.icon(
                onPressed: onPressed,
                icon: Icon(icon),
                label: Text(actionLabel),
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

  final IpaPracticeState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<IpaPracticeBloc>();
    final theme = Theme.of(context);
    final colors = _colors(context);
    final recordedAudio = state.recordedAudio;
    final isPlaying = state.status == IpaPracticeStatus.playingRecording;
    final isSubmitting = state.status == IpaPracticeStatus.submitting;

    return Material(
      key: const Key('ipaPracticeRecorded'),
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              context.l10n.ipaPracticeRecordedTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.title,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (recordedAudio != null) ...<Widget>[
              const SizedBox(height: AppSpacing.space1),
              Text(
                context.l10n.ipaPracticeRecordedDuration(
                  _formatDuration(recordedAudio.duration),
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.muted,
                ),
              ),
            ],
            if (state.failure != null)
              AppErrorFeedback(
                message: _recoverableFailure(context, state.failure),
                errorIdentity: state.failure,
              ),
            const SizedBox(height: AppSpacing.space4),
            SizedBox(
              height: math.max(
                AppMetrics.buttonHeight,
                MediaQuery.textScalerOf(context).scale(AppMetrics.buttonHeight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('ipaPracticePlayRecordingButton'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space1,
                        ),
                        textStyle: theme.textTheme.labelMedium,
                      ),
                      onPressed: state.canPlayRecording
                          ? () => bloc.add(
                              const IpaPracticePlayRecordingPressed(),
                            )
                          : null,
                      child: Text(
                        isPlaying
                            ? context.l10n.ipaPracticeStopShort
                            : context.l10n.ipaPracticePlayShort,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('ipaPracticeRecordAgainButton'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space1,
                        ),
                        textStyle: theme.textTheme.labelMedium,
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () =>
                                bloc.add(const IpaPracticeRecordAgainPressed()),
                      child: Text(
                        context.l10n.ipaPracticeRedoShort,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: FilledButton(
                      key: const Key('ipaPracticeSubmitButton'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space1,
                        ),
                        textStyle: theme.textTheme.labelMedium,
                      ),
                      onPressed: state.canSubmit
                          ? () => bloc.add(const IpaPracticeSubmitPressed())
                          : null,
                      child: NexLingoButtonContent(
                        key: isSubmitting
                            ? const Key('ipaPracticeSubmitting')
                            : null,
                        loading: isSubmitting,
                        loadingLabel: context.l10n.ipaPracticeSubmitting,
                        color: theme.colorScheme.primary,
                        child: Text(
                          context.l10n.ipaPracticeSendShort,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _ResultActions extends StatelessWidget {
  const _ResultActions({required this.state});

  final IpaPracticeState state;

  @override
  Widget build(BuildContext context) {
    final result = state.result;
    if (result == null) {
      return AppErrorState(
        key: const Key('ipaPracticeFailure'),
        title: context.l10n.ipaPracticeTargetUnavailableTitle,
        message: context.l10n.ipaPracticeTargetUnavailableMessage,
      );
    }
    final bloc = context.read<IpaPracticeBloc>();
    return IpaPracticeResultPanel(
      result: result,
      onPracticeAgain: () => bloc.add(const IpaPracticeTryAgainPressed()),
      onDone: () {
        bloc.add(const IpaPracticeDonePressed());
        if (context.canPop()) {
          context.pop();
        }
      },
    );
  }
}

AppColorScheme _colors(BuildContext context) {
  return Theme.of(context).extension<AppColorScheme>() ??
      AppColorScheme.light();
}

String _recoverableFailure(BuildContext context, AppFailure? failure) {
  if (failure?.cause case IpaRateLimit(
    :final message,
    :final retryAfterSeconds,
  )) {
    final text = message?.trim().isNotEmpty == true
        ? message!
        : context.l10n.ipaRateLimited;
    return retryAfterSeconds == null
        ? text
        : '$text ${context.l10n.ipaRetryAfter(retryAfterSeconds)}';
  }
  if (failure?.code == AppErrorCode.validation) {
    return context.l10n.ipaPracticeInvalidRecording;
  }
  return context.l10n.ipaPracticeUploadFailed;
}

String _ipaPracticeFailureMessage(
  BuildContext context,
  IpaPracticeState state,
) {
  return switch (state.failureReason) {
    IpaPracticeFailureReason.invalidRoute =>
      context.l10n.ipaPracticeInvalidRouteMessage,
    IpaPracticeFailureReason.targetMismatch =>
      context.l10n.ipaPracticeTargetMismatchMessage,
    IpaPracticeFailureReason.targetUnavailable ||
    null => context.l10n.ipaPracticeTargetUnavailableMessage,
  };
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String? _trimmedOrNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
