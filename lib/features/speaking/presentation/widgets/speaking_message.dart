import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';

import '../../domain/entities/speaking_models.dart';
import '../bloc/speaking_audio_cubit.dart';
import '../bloc/speaking_recorder_cubit.dart';
import '../bloc/speaking_session_cubit.dart';
import '../bloc/speaking_translation_cubit.dart';
import 'speaking_chat_primitives.dart';

final class SpeakingTurnView extends StatelessWidget {
  const SpeakingTurnView({
    required this.turnId,
    this.aiAvatarUrl,
    this.studentAvatarUrl,
    this.studentName = '',
    super.key,
  });
  final int turnId;
  final String? aiAvatarUrl, studentAvatarUrl;
  final String studentName;
  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        SpeakingSessionCubit,
        SpeakingSessionState,
        (SpeakingTurn?, bool, bool, bool)
      >(
        selector: (state) {
          final turns = state.session?.turns.where((t) => t.id == turnId);
          return (
            turns == null || turns.isEmpty ? null : turns.first,
            state.finalTextIds.contains(turnId),
            state.audioReadyIds.contains(turnId),
            state.phase == SpeakingPhase.failure ||
                state.failure != null ||
                state.showsReport,
          );
        },
        builder: (context, value) {
          final turn = value.$1;
          if (turn == null) return const SizedBox.shrink();
          final owner = context.read<SpeakingSessionCubit>();
          final student = turn.speaker == SpeakingRole.student;
          final failed =
              turn.status == SpeakingTurnStatus.failed || turn.hasNoSpeech;
          final interrupted =
              value.$4 && turn.status != SpeakingTurnStatus.completed;
          final failureText = turn.hasNoSpeech
              ? context.l10n.speakingSilence
              : failed
              ? context.l10n.speakingTurnFailed
              : context.l10n.speakingResponseDelayed;
          final colors = Theme.of(context).colorScheme;
          final foreground = student ? colors.onPrimary : colors.onSurface;
          final text = turn.transcriptText;
          final hasAudio =
              turn.speaker == SpeakingRole.ai &&
              !failed &&
              (value.$3 || turn.audioStatus == SpeakingAudioStatus.ready);
          final typing =
              !student &&
              !failed &&
              !value.$4 &&
              !value.$2 &&
              turn.status != SpeakingTurnStatus.completed;
          return SpeakingMessageShell(
            student: student,
            avatar: SpeakingAvatar(
              ai: !student,
              url: student ? studentAvatarUrl : aiAvatarUrl,
              name: studentName,
            ),
            action: text.isEmpty
                ? null
                : SpeakingTranslationButton(
                    sessionId: owner.state.session!.id,
                    turnId: turnId,
                    text: text,
                  ),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: foreground),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (text.isNotEmpty)
                    Text.rich(
                      TextSpan(
                        children: [
                          if (hasAudio)
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: _MessageAudio(turnId: turnId),
                            ),
                          TextSpan(text: text),
                        ],
                      ),
                      key: ValueKey('speakingText-$turnId'),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: foreground),
                    ),
                  if (typing)
                    SpeakingTypingDots(
                      key: ValueKey('speakingTyping-$turnId'),
                      label: context.l10n.speakingWaiting,
                    ),
                  if (text.isEmpty && !typing)
                    Text(
                      failed || interrupted
                          ? failureText
                          : context.l10n.speakingRecognizing,
                    ),
                  if ((failed || interrupted) && text.isNotEmpty)
                    Text(failureText),
                  if (text.isNotEmpty)
                    SpeakingMessageTranslation(
                      sessionId: owner.state.session!.id,
                      turnId: turnId,
                      text: text,
                      foreground: foreground,
                    ),
                  if (student)
                    Theme(
                      data: Theme.of(
                        context,
                      ).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        textColor: foreground,
                        collapsedTextColor: foreground,
                        iconColor: foreground,
                        collapsedIconColor: foreground,
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: EdgeInsets.zero,
                        title: Text(
                          context.l10n.speakingCorrections,
                          style: Theme.of(
                            context,
                          ).textTheme.labelMedium?.copyWith(color: foreground),
                        ),
                        children: [
                          if (turn.evaluationStatus ==
                              SpeakingEvaluationStatus.pending)
                            Text(context.l10n.speakingEvaluationPending)
                          else if (turn.evaluationStatus ==
                              SpeakingEvaluationStatus.failed)
                            Text(context.l10n.speakingTurnFailed)
                          else if (turn.evaluationStatus ==
                              SpeakingEvaluationStatus.completed) ...[
                            for (final correction in turn.grammarErrors)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                textColor: foreground,
                                title: Text(
                                  '${correction.original ?? ''} \u2192 ${correction.correction ?? ''}',
                                ),
                                subtitle: correction.explanation == null
                                    ? null
                                    : Text(correction.explanation!),
                              ),
                            for (final suggestion in turn.vocabularySuggestions)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                textColor: foreground,
                                title: Text(
                                  '${suggestion.original ?? ''} \u2192 ${suggestion.suggestion ?? ''}',
                                ),
                                subtitle: suggestion.reason == null
                                    ? null
                                    : Text(suggestion.reason!),
                              ),
                          ],
                        ],
                      ),
                    ),
                  BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
                    builder: (context, state) {
                      final hasFailure =
                          failed ||
                          turn.audioStatus == SpeakingAudioStatus.failed ||
                          turn.evaluationStatus ==
                              SpeakingEvaluationStatus.failed;
                      final greeting = turn.id == state.session?.greetingTurnId;
                      if (!hasFailure &&
                          !(greeting &&
                              state.phase == SpeakingPhase.retrying)) {
                        return const SizedBox.shrink();
                      }
                      return TextButton.icon(
                        key: greeting
                            ? const Key('speakingRetryProcessing')
                            : ValueKey('speakingRetryTurn-$turnId'),
                        style: TextButton.styleFrom(
                          foregroundColor: foreground,
                        ),
                        onPressed: owner.canRetryTurn(turnId)
                            ? () => owner.retryProcessing(turnId: turnId)
                            : null,
                        icon: const Icon(Icons.replay),
                        label: Text(context.l10n.speakingRetryProcessing),
                      );
                    },
                  ),
                  if (!student &&
                      value.$2 &&
                      !failed &&
                      !value.$4 &&
                      !value.$3 &&
                      turn.audioStatus == SpeakingAudioStatus.pending)
                    Text(
                      context.l10n.speakingAudioPending,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (!student &&
                      turn.audioStatus == SpeakingAudioStatus.failed)
                    Text(context.l10n.speakingAudioUnavailable),
                ],
              ),
            ),
          );
        },
      );
}

final class SpeakingConversationTail extends StatelessWidget {
  const SpeakingConversationTail({
    this.showHints = false,
    this.aiAvatarUrl,
    this.studentAvatarUrl,
    this.studentName = '',
    super.key,
  });
  final String? aiAvatarUrl, studentAvatarUrl;
  final String studentName;
  final bool showHints;
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
    builder: (context, state) {
      final local = state.localMessage;
      final owner = context.read<SpeakingSessionCubit>();
      final waiting = {
        SpeakingPhase.waiting,
        SpeakingPhase.recovering,
        SpeakingPhase.retrying,
      }.contains(state.phase);
      final foreground = Theme.of(context).colorScheme.onPrimary;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (local != null)
            SpeakingMessageShell(
              key: ValueKey('speakingPending-${local.key}'),
              student: true,
              avatar: SpeakingAvatar(url: studentAvatarUrl, name: studentName),
              action: local.turnId != null && local.text?.isNotEmpty == true
                  ? SpeakingTranslationButton(
                      sessionId: state.session!.id,
                      turnId: local.turnId!,
                      text: local.text!,
                    )
                  : null,
              child: DefaultTextStyle.merge(
                style: TextStyle(color: foreground),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      local.text ??
                          (state.phase == SpeakingPhase.failure
                              ? context.l10n.speakingTurnFailed
                              : context.l10n.speakingRecognizing),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: foreground),
                    ),
                    if (local.text != null ||
                        state.phase != SpeakingPhase.failure) ...[
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        state.phase == SpeakingPhase.failure
                            ? context.l10n.speakingTurnFailed
                            : local.turnId == null
                            ? context.l10n.speakingUploading
                            : context.l10n.speakingAccepted,
                        style: Theme.of(
                          context,
                        ).textTheme.labelSmall?.copyWith(color: foreground),
                      ),
                    ],
                    if (local.turnId != null && local.text?.isNotEmpty == true)
                      SpeakingMessageTranslation(
                        sessionId: state.session!.id,
                        turnId: local.turnId!,
                        text: local.text!,
                        foreground: foreground,
                      ),
                    if (state.phase == SpeakingPhase.failure)
                      TextButton(
                        onPressed: owner.retryMutation,
                        style: TextButton.styleFrom(
                          foregroundColor: foreground,
                        ),
                        child: Text(context.l10n.speakingRetry),
                      ),
                  ],
                ),
              ),
            ),
          if (waiting &&
              state.failure == null &&
              !state.showsReport &&
              owner.targetAi == null)
            SpeakingMessageShell(
              student: false,
              avatar: SpeakingAvatar(ai: true, url: aiAvatarUrl),
              child: SpeakingTypingDots(
                key: const Key('speakingTyping'),
                label: context.l10n.speakingWaiting,
              ),
            ),
          if (showHints &&
              state.phase == SpeakingPhase.ready &&
              !state.pendingInput &&
              !state.endRequested)
            SpeakingMessageShell(
              key: const Key('speakingHintMessage'),
              student: true,
              avatar: SpeakingAvatar(url: studentAvatarUrl, name: studentName),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: AppMetrics.iconSmall,
                        color: foreground,
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Flexible(
                        child: Text(
                          context.l10n.speakingHints,
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge?.copyWith(color: foreground),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  if (state.hintsLoading)
                    SpeakingTypingDots(
                      label: context.l10n.speakingWaiting,
                      color: foreground,
                    )
                  else ...[
                    for (var i = 0; i < state.hints.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.space2),
                      Text(
                        state.hints[i],
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(color: foreground),
                      ),
                    ],
                    if (state.hintsLoaded && state.hints.isEmpty)
                      Text(
                        context.l10n.speakingHintsEmpty,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(color: foreground),
                      ),
                    if (state.hintsFailure != null)
                      TextButton.icon(
                        onPressed: owner.requestHints,
                        style: TextButton.styleFrom(
                          foregroundColor: foreground,
                        ),
                        icon: const Icon(Icons.refresh),
                        label: Text(context.l10n.speakingRetry),
                      ),
                  ],
                ],
              ),
            ),
        ],
      );
    },
  );
}

final class SpeakingTranslationButton extends StatelessWidget {
  const SpeakingTranslationButton({
    required this.sessionId,
    required this.turnId,
    required this.text,
    super.key,
  });
  final int sessionId, turnId;
  final String text;

  @override
  Widget build(BuildContext context) {
    final translationKey = (sessionId: sessionId, turnId: turnId, text: text);
    final colors = Theme.of(context).colorScheme;
    return BlocSelector<
      SpeakingTranslationCubit,
      Map<SpeakingTranslationKey, SpeakingTranslationState>,
      SpeakingTranslationState?
    >(
      selector: (state) => state[translationKey],
      builder: (context, state) => SizedBox.square(
        dimension: AppMetrics.touchTarget,
        child: IconButton(
          key: ValueKey('speakingTranslate-$turnId'),
          color: state?.expanded == true
              ? colors.primary
              : colors.onSurfaceVariant,
          tooltip: state?.failed == true
              ? context.l10n.speakingTranslationFailed
              : state?.expanded == true && state?.text != null
              ? context.l10n.speakingHideTranslation
              : context.l10n.speakingTranslate,
          onPressed: state?.loading == true
              ? null
              : () => context.read<SpeakingTranslationCubit>().toggle(
                  translationKey,
                ),
          icon: state?.loading == true
              ? const SizedBox.square(
                  dimension: AppMetrics.iconSmall,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  state?.failed == true ? Icons.refresh : Icons.translate,
                  size: AppMetrics.iconSmall,
                ),
        ),
      ),
    );
  }
}

final class SpeakingMessageTranslation extends StatelessWidget {
  const SpeakingMessageTranslation({
    required this.sessionId,
    required this.turnId,
    required this.text,
    required this.foreground,
    super.key,
  });
  final int sessionId, turnId;
  final String text;
  final Color foreground;
  @override
  Widget build(BuildContext context) {
    final translationKey = (sessionId: sessionId, turnId: turnId, text: text);
    return BlocSelector<
      SpeakingTranslationCubit,
      Map<SpeakingTranslationKey, SpeakingTranslationState>,
      SpeakingTranslationState?
    >(
      selector: (state) => state[translationKey],
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state?.expanded == true && state?.text != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space3),
              child: Text(
                state!.text!,
                key: ValueKey('speakingTranslation-$turnId'),
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: foreground),
              ),
            ),
          if (state?.loading == true)
            Text(
              context.l10n.speakingTranslating,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: foreground),
            ),
          if (state?.failed == true)
            AppErrorFeedback(message: context.l10n.speakingTranslationFailed),
        ],
      ),
    );
  }
}

final class _MessageAudio extends StatelessWidget {
  const _MessageAudio({required this.turnId});
  final int turnId;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SpeakingAudioCubit, SpeakingAudioState>(
        builder: (context, audio) {
          final blocked = context.select(
            (SpeakingRecorderCubit cubit) => {
              SpeakingRecordPhase.preparing,
              SpeakingRecordPhase.recording,
              SpeakingRecordPhase.stopping,
            }.contains(cubit.state.phase),
          );
          final phase = audio.turnId == turnId
              ? audio.phase
              : SpeakingPlaybackPhase.idle;
          final active =
              phase == SpeakingPlaybackPhase.loading ||
              phase == SpeakingPlaybackPhase.playing;
          return IconButton(
            key: ValueKey('speakingAudio-$turnId'),
            color: Theme.of(context).colorScheme.primary,
            constraints: const BoxConstraints.tightFor(
              width: AppMetrics.touchTarget,
              height: AppMetrics.touchTarget,
            ),
            tooltip: phase == SpeakingPlaybackPhase.failure
                ? context.l10n.speakingAudioUnavailable
                : active
                ? context.l10n.speakingStopAudio
                : context.l10n.speakingReplay,
            onPressed: blocked
                ? null
                : () {
                    final player = context.read<SpeakingAudioCubit>();
                    unawaited(
                      active
                          ? player.stop()
                          : player.play(
                              context
                                  .read<SpeakingSessionCubit>()
                                  .state
                                  .session!
                                  .id,
                              turnId,
                            ),
                    );
                  },
            icon: phase == SpeakingPlaybackPhase.loading
                ? const SizedBox.square(
                    dimension: AppMetrics.iconSmall,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    active
                        ? Icons.stop_circle_outlined
                        : phase == SpeakingPlaybackPhase.failure
                        ? Icons.refresh
                        : Icons.volume_up_outlined,
                    size: AppMetrics.iconSmall,
                  ),
          );
        },
      );
}
