import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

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
        (SpeakingTurn?, bool, bool, bool, bool)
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
            state.awaitingStudentTranscript,
          );
        },
        builder: (context, value) {
          final turn = value.$1;
          if (turn == null) return const SizedBox.shrink();
          final owner = context.read<SpeakingSessionCubit>();
          final student = turn.speaker == SpeakingRole.student;
          final failed =
              turn.status == SpeakingTurnStatus.failed || turn.hasNoSpeech;
          final colors = Theme.of(context).colorScheme;
          final foreground = student ? colors.onPrimary : colors.onSurface;
          final text = turn.transcriptText;
          // STT owns the pending student bubble until real transcript arrives.
          if (!student && text.isEmpty && !failed && value.$5) {
            return const SizedBox.shrink();
          }
          final hasAudio =
              turn.speaker == SpeakingRole.ai &&
              !failed &&
              (value.$3 || turn.audioStatus == SpeakingAudioStatus.ready);
          final typing =
              text.isEmpty &&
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
            action:
                text.isEmpty ||
                    (!value.$2 && turn.status != SpeakingTurnStatus.completed)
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
                          if (!student)
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: SizedBox.square(
                                dimension: AppMetrics.touchTarget,
                                child: hasAudio
                                    ? _MessageAudio(turnId: turnId)
                                    : null,
                              ),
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
                    Semantics(
                      label: context.l10n.speakingRecognizing,
                      child: const Icon(Icons.graphic_eq_rounded),
                    ),
                  if (text.isNotEmpty)
                    SpeakingMessageTranslation(
                      sessionId: owner.state.session!.id,
                      turnId: turnId,
                      text: text,
                      foreground: foreground,
                    ),
                  if (student &&
                      turn.evaluationStatus ==
                          SpeakingEvaluationStatus.completed &&
                      (turn.grammarErrors.isNotEmpty ||
                          turn.vocabularySuggestions.isNotEmpty))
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
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
}

final class SpeakingPendingTurnView extends StatelessWidget {
  const SpeakingPendingTurnView({
    required this.message,
    required this.busy,
    this.avatarUrl,
    this.name = '',
    super.key,
  });
  final SpeakingPendingMessage message;
  final bool busy;
  final String? avatarUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    final foreground = Theme.of(context).colorScheme.onPrimary;
    return SpeakingMessageShell(
      student: true,
      avatar: SpeakingAvatar(url: avatarUrl, name: name),
      child: message.text?.isNotEmpty == true
          ? Text(
              message.text!,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: foreground),
            )
          : busy
          ? SpeakingTypingDots(
              label: context.l10n.speakingRecognizing,
              color: foreground,
            )
          : Icon(Icons.graphic_eq_rounded, color: foreground),
    );
  }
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
  Widget build(BuildContext context) =>
      BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
        builder: (context, state) {
          final owner = context.read<SpeakingSessionCubit>();
          final waiting = {
            SpeakingPhase.waiting,
            SpeakingPhase.recovering,
            SpeakingPhase.retrying,
          }.contains(state.phase);
          final foreground = Theme.of(context).colorScheme.onSurface;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (waiting &&
                  state.failure == null &&
                  !state.showsReport &&
                  !state.awaitingStudentTranscript &&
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
                  state.hintsLoaded &&
                  state.phase == SpeakingPhase.ready &&
                  !state.pendingInput &&
                  !state.endRequested)
                SpeakingMessageShell(
                  key: const Key('speakingHintMessage'),
                  student: true,
                  outlined: true,
                  avatar: SpeakingAvatar(
                    url: studentAvatarUrl,
                    name: studentName,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
              : const Icon(Icons.translate, size: AppMetrics.iconSmall),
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
    return BlocConsumer<
      SpeakingTranslationCubit,
      Map<SpeakingTranslationKey, SpeakingTranslationState>
    >(
      buildWhen: (before, after) =>
          before[translationKey] != after[translationKey],
      listenWhen: (before, after) =>
          before[translationKey] != after[translationKey] &&
          after[translationKey]?.expanded == true &&
          after[translationKey]?.text != null,
      listener: (context, states) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          final current = context
              .read<SpeakingTranslationCubit>()
              .state[translationKey];
          if (current?.expanded != true || current?.text == null) return;
          Future<void> reveal(Duration duration) async {
            if (!context.mounted) return;
            final current = context
                .read<SpeakingTranslationCubit>()
                .state[translationKey];
            if (current?.expanded != true || current?.text == null) return;
            await Scrollable.ensureVisible(
              context,
              alignment: 1,
              alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
              duration: duration,
              curve: Curves.easeOutCubic,
            );
          }

          unawaited(
            reveal(
              MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppMetrics.stateChange,
            ).then((_) {
              if (!context.mounted) return;
              // Lazy slivers may refine their extent after the scroll animation.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                unawaited(reveal(Duration.zero));
              });
              WidgetsBinding.instance.scheduleFrame();
            }),
          );
        });
      },
      builder: (context, states) {
        final state = states[translationKey];
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state?.expanded == true && state?.text != null)
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.space3,
                  bottom: AppSpacing.space6,
                ),
                child: Text(
                  state!.text!,
                  key: ValueKey('speakingTranslation-$turnId'),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: foreground),
                ),
              ),
          ],
        );
      },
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
            style: IconButton.styleFrom(
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              backgroundColor: Colors.transparent,
              side: BorderSide.none,
            ),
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
                          ? player.quiet()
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
                    active ? Icons.volume_up_rounded : Icons.volume_up_outlined,
                    size: AppMetrics.iconSmall,
                  ),
          );
        },
      );
}
