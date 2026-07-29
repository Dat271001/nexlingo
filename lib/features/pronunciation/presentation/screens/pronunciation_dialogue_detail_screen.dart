import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

final class PronunciationDialogueDetailScreen extends StatelessWidget {
  const PronunciationDialogueDetailScreen({
    required this.dialogueId,
    super.key,
  });

  final String dialogueId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider>[
        BlocProvider<PronunciationDialogueSessionBloc>(
          create: (_) =>
              getIt<PronunciationDialogueSessionBloc>()
                ..add(PronunciationDialogueSessionStarted(dialogueId)),
        ),
        BlocProvider<PronunciationPracticeBloc>(
          create: (_) => getIt<PronunciationPracticeBloc>(),
        ),
      ],
      child: _DialogueSessionView(dialogueId: dialogueId),
    );
  }
}

final class _DialogueSessionView extends StatefulWidget {
  const _DialogueSessionView({required this.dialogueId});

  final String dialogueId;

  @override
  State<_DialogueSessionView> createState() => _DialogueSessionViewState();
}

final class _DialogueSessionViewState extends State<_DialogueSessionView> {
  final ScrollController _scrollController = ScrollController();
  String? _lastPartnerSpeechRequested;
  String? _lastLoadedLearnerTurnId;
  String? _lastAutoContinuedTurnId;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go(AppRoutes.pronunciationDialogues);
        }
      },
      child: MultiBlocListener(
        listeners: [
          BlocListener<
            PronunciationDialogueSessionBloc,
            PronunciationDialogueSessionState
          >(listener: _handleSessionStateChanged),
          BlocListener<PronunciationPracticeBloc, PronunciationPracticeState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.assessmentResult?.attemptId !=
                    current.assessmentResult?.attemptId ||
                previous.failure != current.failure,
            listener: _handlePracticeStateChanged,
          ),
        ],
        child: Scaffold(
          backgroundColor: Colors.black,
          body:
              BlocBuilder<
                PronunciationDialogueSessionBloc,
                PronunciationDialogueSessionState
              >(
                builder: (context, state) {
                  if (state.phase == DialogueSessionPhase.loading ||
                      state.detail == null) {
                    return const AppLoadingIndicator(
                      label: 'Đang tải phiên hội thoại...',
                    );
                  }
                  if (state.phase == DialogueSessionPhase.failure) {
                    return AppErrorState(
                      title: 'Không tải được hội thoại',
                      message:
                          state.sessionError?.message ??
                          'Vui lòng thử lại sau giây lát.',
                      retryLabel: 'Thử lại',
                      onRetry: () =>
                          context.read<PronunciationDialogueSessionBloc>().add(
                            PronunciationDialogueSessionResumed(
                              widget.dialogueId,
                            ),
                          ),
                    );
                  }
                  return _DialogueSessionContent(
                    state: state,
                    scrollController: _scrollController,
                  );
                },
              ),
        ),
      ),
    );
  }

  void _handleSessionStateChanged(
    BuildContext context,
    PronunciationDialogueSessionState state,
  ) {
    _scheduleAutoScroll();
    final sessionBloc = context.read<PronunciationDialogueSessionBloc>();
    final practiceBloc = context.read<PronunciationPracticeBloc>();
    final partnerTurnId = state.currentPartnerTurnId;
    if (state.phase == DialogueSessionPhase.presentingPartner &&
        partnerTurnId != null &&
        _lastPartnerSpeechRequested != partnerTurnId) {
      _lastPartnerSpeechRequested = partnerTurnId;
      sessionBloc.add(PartnerSpeechRequested(partnerTurnId));
    }

    final learnerTurnId = state.activeLearnerTurnId;
    final detail = state.detail;
    if (learnerTurnId != null &&
        detail != null &&
        state.phase == DialogueSessionPhase.waitingForLearner &&
        _lastLoadedLearnerTurnId != learnerTurnId) {
      _lastLoadedLearnerTurnId = learnerTurnId;
      practiceBloc.add(
        LoadDialogueTurn(dialogueId: detail.id, turnId: learnerTurnId),
      );
    }

    if (state.phase == DialogueSessionPhase.quickFeedback &&
        state.canContinue &&
        learnerTurnId != null &&
        _lastAutoContinuedTurnId != learnerTurnId) {
      _lastAutoContinuedTurnId = learnerTurnId;
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) {
          return;
        }
        final latestState = sessionBloc.state;
        if (latestState.phase == DialogueSessionPhase.quickFeedback &&
            latestState.canContinue &&
            latestState.activeLearnerTurnId == learnerTurnId) {
          sessionBloc.add(const ContinueRequested());
        }
      });
    }
  }

  void _handlePracticeStateChanged(
    BuildContext context,
    PronunciationPracticeState state,
  ) {
    final sessionBloc = context.read<PronunciationDialogueSessionBloc>();
    switch (state.status) {
      case PronunciationPracticeStatus.recording:
        sessionBloc.add(const DialogueRecordingStarted());
      case PronunciationPracticeStatus.recorded:
      case PronunciationPracticeStatus.playingRecording:
        sessionBloc.add(const DialogueRecordingStopped());
      case PronunciationPracticeStatus.uploading:
      case PronunciationPracticeStatus.uploadCancelling:
        sessionBloc.add(const DialogueAssessmentSubmitted());
      case PronunciationPracticeStatus.assessmentSuccess:
        final result = state.assessmentResult;
        if (result != null) {
          sessionBloc.add(
            PronunciationDialogueSessionAssessmentSucceeded(result),
          );
        }
      case PronunciationPracticeStatus.permissionDenied:
      case PronunciationPracticeStatus.permissionPermanentlyDenied:
      case PronunciationPracticeStatus.recoverableError:
      case PronunciationPracticeStatus.modelNotReady:
      case PronunciationPracticeStatus.requestInProgress:
      case PronunciationPracticeStatus.terminalError:
        final failure = state.failure;
        if (failure != null) {
          sessionBloc.add(DialogueAssessmentFailed(failure));
        }
      case PronunciationPracticeStatus.ready:
        final sessionState = sessionBloc.state;
        if (sessionState.phase == DialogueSessionPhase.recording) {
          sessionBloc.add(const DialogueRecordingCancelled());
        }
      case PronunciationPracticeStatus.initial:
      case PronunciationPracticeStatus.loadingExercise:
      case PronunciationPracticeStatus.requestingPermission:
      case PronunciationPracticeStatus.playingReference:
        return;
    }
  }

  void _scheduleAutoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      final position = _scrollController.position;
      final nearBottom = position.maxScrollExtent - position.pixels < 220;
      if (nearBottom || position.maxScrollExtent <= 0) {
        _scrollController.animateTo(
          position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }
}

final class _DialogueSessionContent extends StatelessWidget {
  const _DialogueSessionContent({
    required this.state,
    required this.scrollController,
  });

  final PronunciationDialogueSessionState state;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        _DialogueBackdrop(coverKey: state.detail!.coverKey),
        SafeArea(
          child: Column(
            children: <Widget>[
              _RoleplayTopBar(
                detail: state.detail!,
                onClose: () => context.go(AppRoutes.pronunciationDialogues),
                onScript: () => _showScriptPreview(context, state.detail!),
              ),
              Expanded(
                child: Stack(
                  children: <Widget>[
                    _DialogueTimeline(
                      state: state,
                      controller: scrollController,
                    ),
                    if (state.partnerSpeechState ==
                        DialoguePartnerSpeechState.speaking)
                      Positioned(
                        left: AppSpacing.lg,
                        right: AppSpacing.lg,
                        bottom: 174,
                        child: _PartnerSpeakingIndicator(
                          turn: state.currentPartnerTurn,
                        ),
                      ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child:
                          BlocBuilder<
                            PronunciationPracticeBloc,
                            PronunciationPracticeState
                          >(
                            builder: (context, practiceState) {
                              if (state.phase ==
                                      DialogueSessionPhase.quickFeedback &&
                                  !state.canContinue) {
                                return _QuickAssessmentPanel(
                                  state: state,
                                  onDetails: () =>
                                      _openAttemptDetails(context, state),
                                  onRetry: () =>
                                      _retryCurrentTurn(context, state),
                                  onContinue: () => context
                                      .read<PronunciationDialogueSessionBloc>()
                                      .add(const ContinueRequested()),
                                );
                              }
                              if (state.phase ==
                                  DialogueSessionPhase.completed) {
                                return _CompletionPanel(detail: state.detail!);
                              }
                              if (state.activeLearnerTurn == null) {
                                return const _BottomSafeSpacer();
                              }
                              return _ActiveLearnerPracticePanel(
                                turn: state.activeLearnerTurn!,
                                learnerStep: _learnerStep(
                                  state.detail!,
                                  state.activeLearnerTurn!,
                                ),
                                totalLearnerSteps: state.detail!.totalTurnCount,
                                practiceState: practiceState,
                              );
                            },
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openAttemptDetails(
    BuildContext context,
    PronunciationDialogueSessionState state,
  ) {
    final turnId = state.activeLearnerTurnId;
    if (turnId == null) {
      return;
    }
    final attemptId = state.attemptIdByLearnerTurn[turnId];
    if (attemptId == null) {
      return;
    }
    context.read<PronunciationDialogueSessionBloc>().add(
      const QuickFeedbackDetailsRequested(),
    );
    context.push(AppRoutes.pronunciationAttemptDetail(attemptId));
  }

  void _retryCurrentTurn(
    BuildContext context,
    PronunciationDialogueSessionState state,
  ) {
    final turnId = state.activeLearnerTurnId;
    final detail = state.detail;
    if (turnId == null || detail == null) {
      return;
    }
    context.read<PronunciationDialogueSessionBloc>().add(
      const RetryCurrentTurnRequested(),
    );
    context.read<PronunciationPracticeBloc>().add(
      LoadDialogueTurn(dialogueId: detail.id, turnId: turnId),
    );
  }
}

// ignore: unused_element
final class _DialogueSessionHeader extends StatelessWidget {
  const _DialogueSessionHeader({required this.detail});

  final PronunciationDialogueDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            detail.title,
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.ink900,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            detail.scenarioContext ?? detail.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.ink500,
              height: 1.3,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              _MiniChip(
                icon: Icons.person_rounded,
                label: 'Bạn: ${detail.learnerRoleName ?? 'Learner'}',
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: (detail.progressPercent.clamp(0, 100) / 100)
                      .toDouble(),
                  backgroundColor: AppColors.primaryLight,
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${detail.completedTurnCount}/${detail.totalTurnCount}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _DialogueBackdrop extends StatelessWidget {
  const _DialogueBackdrop({this.coverKey});

  final String? coverKey;

  @override
  Widget build(BuildContext context) {
    final palette = _coverPalette(coverKey);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Colors.black, palette.$1, palette.$2, Colors.black],
          stops: const <double>[0, 0.35, 0.72, 1],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: 120,
            right: -80,
            child: _BlurCircle(color: palette.$3, size: 260),
          ),
          Positioned(
            bottom: 110,
            left: -110,
            child: _BlurCircle(
              color: AppColors.primary.withValues(alpha: 0.22),
              size: 320,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.38),
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color, Color) _coverPalette(String? key) {
    return switch (key) {
      'career' || 'job-interview' => (
        const Color(0xFF2B1A11),
        const Color(0xFF121A2F),
        const Color(0xFFFF8A22),
      ),
      'travel' || 'hotel' => (
        const Color(0xFF102033),
        const Color(0xFF221A36),
        const Color(0xFF39D8FF),
      ),
      'daily_life' || 'coffee' => (
        const Color(0xFF23140D),
        const Color(0xFF08202E),
        const Color(0xFFFFA43A),
      ),
      _ => (
        const Color(0xFF101827),
        const Color(0xFF20122B),
        AppColors.primary,
      ),
    };
  }
}

final class _BlurCircle extends StatelessWidget {
  const _BlurCircle({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.40),
        boxShadow: <BoxShadow>[
          BoxShadow(color: color, blurRadius: 140, spreadRadius: 32),
        ],
      ),
    );
  }
}

final class _RoleplayTopBar extends StatelessWidget {
  const _RoleplayTopBar({
    required this.detail,
    required this.onClose,
    required this.onScript,
  });

  final PronunciationDialogueDetail detail;
  final VoidCallback onClose;
  final VoidCallback onScript;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Đóng phiên hội thoại',
            color: Colors.white,
          ),
          Expanded(
            child: Text(
              detail.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton(
            onPressed: onScript,
            icon: const Icon(Icons.music_note_rounded),
            tooltip: 'Xem kịch bản',
            color: Colors.white,
          ),
          IconButton(
            onPressed: onScript,
            icon: const Icon(Icons.info_outline_rounded),
            tooltip: 'Thông tin hội thoại',
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

final class _BottomSafeSpacer extends StatelessWidget {
  const _BottomSafeSpacer();

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: MediaQuery.paddingOf(context).bottom + 32);
  }
}

final class _DialogueTimeline extends StatelessWidget {
  const _DialogueTimeline({required this.state, required this.controller});

  final PronunciationDialogueSessionState state;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final turns = state.visibleTurns;
    return ListView.separated(
      key: const Key('dialogueSessionTimeline'),
      controller: controller,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        188,
      ),
      itemCount: turns.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _ScenarioBriefCard(state: state);
        }
        final turn = turns[index - 1];
        if (!turn.isLearnerTurn) {
          return _PartnerMessageBubble(
            key: ValueKey<String>('partner-turn-${turn.id}'),
            turn: turn,
            speechState: state.currentPartnerTurnId == turn.id
                ? state.partnerSpeechState
                : DialoguePartnerSpeechState.idle,
            onReplay: () => context
                .read<PronunciationDialogueSessionBloc>()
                .add(PartnerSpeechRequested(turn.id)),
          );
        }
        final summary = state.assessmentSummaryByLearnerTurn[turn.id];
        if (summary != null && summary.advancesDialogue) {
          return _LearnerCompletedBubble(
            key: ValueKey<String>('learner-completed-${turn.id}'),
            turn: turn,
            summary: summary,
            onTap: () {
              final attemptId = state.attemptIdByLearnerTurn[turn.id];
              if (attemptId != null) {
                context.push(AppRoutes.pronunciationAttemptDetail(attemptId));
              }
            },
          );
        }
        if (summary == null) {
          return const SizedBox.shrink();
        }
        return _LearnerSuggestionBubble(
          key: ValueKey<String>('learner-suggestion-${turn.id}'),
          turn: turn,
          summary: summary,
        );
      },
    );
  }
}

final class _ScenarioBriefCard extends StatelessWidget {
  const _ScenarioBriefCard({required this.state});

  final PronunciationDialogueSessionState state;

  @override
  Widget build(BuildContext context) {
    final detail = state.detail!;
    final theme = Theme.of(context);
    final objectives = detail.objectives.isNotEmpty
        ? detail.objectives
        : <String>[
            'Bạn là ${detail.learnerRoleName ?? 'người học'}',
            'Lắng nghe ${detail.partnerDisplayName ?? 'nhân vật'} hỏi',
            'Bấm micro và trả lời bằng tiếng Anh',
            'Bấm nhãn kết quả để xem chi tiết phát âm',
          ];
    final progress = '${detail.completedTurnCount}/${detail.totalTurnCount}';
    return Semantics(
      label: 'Tình huống: ${detail.scenarioContext ?? detail.description}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'TÌNH HUỐNG',
            style: theme.textTheme.labelLarge?.copyWith(
              color: const Color(0xFFFF8A22),
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            detail.scenarioContext ?? detail.description,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Text(
                'NHIỆM VỤ',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: const Color(0xFFFF8A22),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: (detail.progressPercent.clamp(0, 100) / 100)
                        .toDouble(),
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                progress,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final objective in objectives.take(7))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                '- $objective',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  height: 1.28,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

final class _PartnerMessageBubble extends StatelessWidget {
  const _PartnerMessageBubble({
    required this.turn,
    required this.speechState,
    required this.onReplay,
    super.key,
  });

  final PronunciationDialogueTurn turn;
  final DialoguePartnerSpeechState speechState;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSpeaking = speechState == DialoguePartnerSpeechState.speaking;
    return Semantics(
      label: '${turn.speakerDisplayName} nói: ${turn.targetText}',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CharacterAvatar(name: turn.speakerDisplayName, isLearner: false),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF202226).withValues(alpha: 0.90),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppRadius.medium),
                    topRight: Radius.circular(AppRadius.xLarge),
                    bottomLeft: Radius.circular(AppRadius.xLarge),
                    bottomRight: Radius.circular(AppRadius.xLarge),
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            isSpeaking
                                ? Icons.volume_up_rounded
                                : Icons.volume_up_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              turn.speakerDisplayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.76),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Nghe lại lời thoại',
                            onPressed: onReplay,
                            constraints: const BoxConstraints.tightFor(
                              width: 36,
                              height: 36,
                            ),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.replay_rounded),
                            iconSize: 20,
                            color: Colors.white,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        turn.targetText,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                          height: 1.26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (turn.translation case final translation?) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          translation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.64),
                            height: 1.35,
                          ),
                        ),
                      ],
                      if (speechState ==
                          DialoguePartnerSpeechState
                              .textOnlyFallback) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        const _DarkInlineInfo(
                          icon: Icons.info_outline_rounded,
                          text:
                              'Chưa có audio mẫu, hãy đọc lời thoại trên màn hình.',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _LearnerSuggestionBubble extends StatelessWidget {
  const _LearnerSuggestionBubble({required this.turn, this.summary, super.key});

  final PronunciationDialogueTurn turn;
  final DialogueTurnAssessmentSummary? summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'Gợi ý bạn có thể nói: ${turn.targetText}',
      child: Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.xLarge),
                topRight: Radius.circular(AppRadius.medium),
                bottomLeft: Radius.circular(AppRadius.xLarge),
                bottomRight: Radius.circular(AppRadius.xLarge),
              ),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.28),
                style: BorderStyle.solid,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'GỢI Ý BẠN CÓ THỂ NÓI',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    turn.targetText,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.ink900,
                      height: 1.28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (turn.translation case final translation?) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      translation,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.ink500,
                        height: 1.35,
                      ),
                    ),
                  ],
                  if (turn.optionalHint case final hint?) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    _InlineInfo(
                      icon: Icons.tips_and_updates_rounded,
                      text: hint,
                    ),
                  ],
                  if (summary != null &&
                      !summary!.advancesDialogue) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    _AssessmentBadge(summary: summary!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _LearnerCompletedBubble extends StatelessWidget {
  const _LearnerCompletedBubble({
    required this.turn,
    required this.summary,
    required this.onTap,
    super.key,
  });

  final PronunciationDialogueTurn turn;
  final DialogueTurnAssessmentSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: 'Kết quả của bạn: ${summary.label}. ${turn.targetText}',
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onTap,
        child: Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 292),
            child: Material(
              color: Colors.transparent,
              child: Ink(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: <Color>[Color(0xFF28DFC1), Color(0xFF11B9AD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(10),
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.24),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        turn.targetText,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _AssessmentBadge(summary: summary, highContrast: true),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _PartnerSpeakingIndicator extends StatelessWidget {
  const _PartnerSpeakingIndicator({required this.turn});

  final PronunciationDialogueTurn? turn;

  @override
  Widget build(BuildContext context) {
    final name = turn?.speakerDisplayName ?? 'Partner';
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.volume_up_rounded,
            color: AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              '$name đang nói...',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const _AnimatedDots(),
        ],
      ),
    );
  }
}

final class _ActiveLearnerPracticePanel extends StatelessWidget {
  const _ActiveLearnerPracticePanel({
    required this.turn,
    required this.learnerStep,
    required this.totalLearnerSteps,
    required this.practiceState,
  });

  final PronunciationDialogueTurn turn;
  final int learnerStep;
  final int totalLearnerSteps;
  final PronunciationPracticeState practiceState;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.sm + bottom,
        ),
        child: _PracticeControls(
          state: practiceState,
          turn: turn,
          learnerStep: learnerStep,
          totalLearnerSteps: totalLearnerSteps,
        ),
      ),
    );
  }
}

final class _PracticeControls extends StatelessWidget {
  const _PracticeControls({
    required this.state,
    required this.turn,
    required this.learnerStep,
    required this.totalLearnerSteps,
  });

  final PronunciationPracticeState state;
  final PronunciationDialogueTurn turn;
  final int learnerStep;
  final int totalLearnerSteps;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PronunciationPracticeBloc>();
    return switch (state.status) {
      PronunciationPracticeStatus.loadingExercise ||
      PronunciationPracticeStatus.initial => const LinearProgressIndicator(),
      PronunciationPracticeStatus.requestingPermission =>
        const AppLoadingIndicator(label: 'Đang xin quyền micro...'),
      PronunciationPracticeStatus.recording => _RecordingRow(
        duration: state.recordingDuration ?? Duration.zero,
        amplitude: state.amplitude ?? 0,
        onStop: () => bloc.add(const StopRecording()),
        onCancel: () => bloc.add(const CancelRecording()),
      ),
      PronunciationPracticeStatus.recorded ||
      PronunciationPracticeStatus.playingRecording => _RecordedRow(
        isPlaying: state.status == PronunciationPracticeStatus.playingRecording,
        onPlay: () => bloc.add(const PlayRecording()),
        onRetake: () => bloc.add(const RetakeRecording()),
        onSubmit: () => bloc.add(const SubmitAssessment()),
      ),
      PronunciationPracticeStatus.uploading ||
      PronunciationPracticeStatus.uploadCancelling => const _SubmittingPanel(),
      PronunciationPracticeStatus.assessmentSuccess => const _SubmittingPanel(),
      PronunciationPracticeStatus.permissionDenied ||
      PronunciationPracticeStatus.permissionPermanentlyDenied =>
        _PermissionPanel(
          permanentlyDenied:
              state.status ==
              PronunciationPracticeStatus.permissionPermanentlyDenied,
        ),
      PronunciationPracticeStatus.recoverableError ||
      PronunciationPracticeStatus.modelNotReady ||
      PronunciationPracticeStatus.requestInProgress ||
      PronunciationPracticeStatus.terminalError => _InlineFailurePanel(
        message: state.failure?.message ?? 'Không thể ghi âm/chấm điểm.',
        onRetry: () => bloc.add(const StartRecording()),
      ),
      PronunciationPracticeStatus.ready ||
      PronunciationPracticeStatus.playingReference => _WaitingMicControls(
        turn: turn,
        learnerStep: learnerStep,
        totalLearnerSteps: totalLearnerSteps,
        canPlayReference: state.canPlayReference,
        onPlayReference: () => bloc.add(const PlayReferenceAudio()),
        onRecord: () => bloc.add(const StartRecording()),
      ),
    };
  }
}

final class _WaitingMicControls extends StatelessWidget {
  const _WaitingMicControls({
    required this.turn,
    required this.learnerStep,
    required this.totalLearnerSteps,
    required this.canPlayReference,
    required this.onPlayReference,
    required this.onRecord,
  });

  final PronunciationDialogueTurn turn;
  final int learnerStep;
  final int totalLearnerSteps;
  final bool canPlayReference;
  final VoidCallback onPlayReference;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _SpeechHintBubble(
          text: 'Lượt $learnerStep/$totalLearnerSteps · Bấm vào đây để nói',
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            _BottomPillButton(
              label: 'Gợi ý',
              icon: Icons.lightbulb_outline_rounded,
              onPressed: () => _showLearnerSuggestion(context, turn),
            ),
            const Spacer(),
            _PrimaryMicButton(onPressed: onRecord),
            const Spacer(),
            _RoundGhostButton(
              tooltip: 'Nghe mẫu',
              icon: Icons.volume_up_outlined,
              onPressed: canPlayReference ? onPlayReference : null,
            ),
          ],
        ),
      ],
    );
  }

  void _showLearnerSuggestion(
    BuildContext context,
    PronunciationDialogueTurn turn,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _SuggestionSheet(turn: turn),
    );
  }
}

final class _SpeechHintBubble extends StatelessWidget {
  const _SpeechHintBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.ink500,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

final class _PrimaryMicButton extends StatelessWidget {
  const _PrimaryMicButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Bắt đầu nói',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(38),
          onTap: onPressed,
          child: Ink(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF2FE6C4), Color(0xFF10B7B1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(38),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.30),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(Icons.mic_rounded, color: Colors.white, size: 36),
          ),
        ),
      ),
    );
  }
}

final class _BottomPillButton extends StatelessWidget {
  const _BottomPillButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.18),
        foregroundColor: Colors.white,
        minimumSize: const Size(88, 44),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
      ),
    );
  }
}

final class _RoundGhostButton extends StatelessWidget {
  const _RoundGhostButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.18),
        disabledBackgroundColor: Colors.white.withValues(alpha: 0.08),
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white.withValues(alpha: 0.36),
        minimumSize: const Size(44, 44),
      ),
      icon: Icon(icon, size: 20),
    );
  }
}

final class _SuggestionSheet extends StatelessWidget {
  const _SuggestionSheet({required this.turn});

  final PronunciationDialogueTurn turn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'GỢI Ý BẠN CÓ THỂ NÓI',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              turn.targetText,
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.ink900,
                fontWeight: FontWeight.w900,
                height: 1.22,
              ),
            ),
            if (turn.translation case final translation?) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                translation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.ink500,
                  height: 1.35,
                ),
              ),
            ],
            if (turn.optionalHint case final hint?) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              _InlineInfo(icon: Icons.tips_and_updates_rounded, text: hint),
            ],
          ],
        ),
      ),
    );
  }
}

final class _RecordingRow extends StatelessWidget {
  const _RecordingRow({
    required this.duration,
    required this.amplitude,
    required this.onStop,
    required this.onCancel,
  });

  final Duration duration;
  final double amplitude;
  final VoidCallback onStop;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.38),
            borderRadius: BorderRadius.circular(AppRadius.xLarge),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.fiber_manual_record, color: AppColors.error),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  _formatDuration(duration),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                _MiniAmplitude(amplitude: amplitude, onDark: true),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.xLarge),
                  ),
                ),
                onPressed: onStop,
                icon: const Icon(Icons.stop_rounded),
                label: const Text('Dừng ghi âm'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(
              width: 48,
              height: 48,
              child: IconButton.outlined(
                style: IconButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.42)),
                ),
                tooltip: 'Xóa bản ghi',
                onPressed: onCancel,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

final class _RecordedRow extends StatelessWidget {
  const _RecordedRow({
    required this.isPlaying,
    required this.onPlay,
    required this.onRetake,
    required this.onSubmit,
  });

  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onRetake;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const _SpeechHintBubble(text: 'Bản ghi đã sẵn sàng'),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            Expanded(
              child: _GlassActionButton(
                onPressed: onPlay,
                icon: isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                label: isPlaying ? 'Đang nghe' : 'Nghe lại',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _GlassActionButton(
                onPressed: onRetake,
                icon: Icons.refresh_rounded,
                label: 'Ghi lại',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xLarge),
            ),
          ),
          onPressed: onSubmit,
          icon: const Icon(Icons.send_rounded),
          label: const Text('Gửi chấm điểm'),
        ),
      ],
    );
  }
}

final class _GlassActionButton extends StatelessWidget {
  const _GlassActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: Colors.white,
        backgroundColor: Colors.white.withValues(alpha: 0.12),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
        ),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

final class _SubmittingPanel extends StatelessWidget {
  const _SubmittingPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          LinearProgressIndicator(),
          SizedBox(height: AppSpacing.sm),
          Text(
            'Đang phân tích câu trả lời...',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

final class _QuickAssessmentPanel extends StatelessWidget {
  const _QuickAssessmentPanel({
    required this.state,
    required this.onDetails,
    required this.onRetry,
    required this.onContinue,
  });

  final PronunciationDialogueSessionState state;
  final VoidCallback onDetails;
  final VoidCallback onRetry;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final activeTurnId = state.activeLearnerTurnId;
    final summary = activeTurnId == null
        ? null
        : state.assessmentSummaryByLearnerTurn[activeTurnId];
    final canOpenDetails =
        activeTurnId != null &&
        state.attemptIdByLearnerTurn.containsKey(activeTurnId);
    final message =
        summary?.message ??
        state.sessionError?.message ??
        'Hãy thử ghi âm lại lượt này.';
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.lg),
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.70),
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.32),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (summary != null) _AssessmentBadge(summary: summary),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                if (canOpenDetails)
                  OutlinedButton.icon(
                    onPressed: onDetails,
                    icon: const Icon(Icons.analytics_outlined),
                    label: const Text('Xem chi tiết'),
                  ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.30),
                    ),
                  ),
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Luyện lại'),
                ),
                if (state.canContinue)
                  FilledButton.icon(
                    onPressed: onContinue,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Tiếp tục hội thoại'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _CompletionPanel extends StatelessWidget {
  const _CompletionPanel({required this.detail});

  final PronunciationDialogueDetail detail;

  @override
  Widget build(BuildContext context) {
    final summary = detail.completionSummary;
    final average = summary.averageBestScore;
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Hoàn thành hội thoại',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text(
                  average == null ? '-' : average.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${summary.completedTurnCount}/${summary.totalTurnCount} lượt learner đã đạt',
            ),
            if (summary.strongestTurns.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              _CompletionTurnList(
                title: 'Lượt mạnh nhất',
                turns: summary.strongestTurns,
                icon: Icons.trending_up_rounded,
              ),
            ],
            if (summary.needsPracticeTurns.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              _CompletionTurnList(
                title: 'Cần luyện thêm',
                turns: summary.needsPracticeTurns,
                icon: Icons.tips_and_updates_rounded,
              ),
            ],
            if (summary.needsPracticeTurns.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              FilledButton.tonalIcon(
                onPressed: () => context.push(
                  AppRoutes.pronunciationDialogueTurnPractice(
                    detail.id,
                    summary.needsPracticeTurns.first.turnId,
                  ),
                ),
                icon: const Icon(Icons.flag_rounded),
                label: const Text('Luyện lượt cần cải thiện'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _CompletionTurnList extends StatelessWidget {
  const _CompletionTurnList({
    required this.title,
    required this.turns,
    required this.icon,
  });

  final String title;
  final List<PronunciationDialogueCompletionTurn> turns;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, color: AppColors.primary, size: 18),
            const SizedBox(width: AppSpacing.xs),
            Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.ink900,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final turn in turns)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              '${turn.orderIndex}. ${turn.targetText}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.ink700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

final class _AssessmentBadge extends StatelessWidget {
  const _AssessmentBadge({required this.summary, this.highContrast = false});

  final DialogueTurnAssessmentSummary summary;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (summary.status) {
      DialogueAssessmentDisplayStatus.correct => (
        Icons.check_circle_rounded,
        AppColors.success,
      ),
      DialogueAssessmentDisplayStatus.nearlyCorrect => (
        Icons.tips_and_updates_rounded,
        AppColors.warning,
      ),
      DialogueAssessmentDisplayStatus.wrong => (
        Icons.refresh_rounded,
        AppColors.error,
      ),
      DialogueAssessmentDisplayStatus.unassessed => (
        Icons.info_outline_rounded,
        AppColors.information,
      ),
    };
    final score = summary.score == null ? '' : ' · ${summary.score}';
    final badgeColor = highContrast ? Colors.white : color;
    return Semantics(
      label: 'Trạng thái phát âm: ${summary.label}$score',
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: highContrast
              ? Colors.white.withValues(alpha: 0.12)
              : color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: highContrast
                ? Colors.white.withValues(alpha: 0.86)
                : color.withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16, color: badgeColor),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '${summary.label}$score',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: badgeColor,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

final class _CharacterAvatar extends StatelessWidget {
  const _CharacterAvatar({required this.name, required this.isLearner});

  final String name;
  final bool isLearner;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: 18,
      backgroundColor: isLearner
          ? AppColors.primary
          : Colors.white.withValues(alpha: 0.90),
      child: Text(
        initial,
        style: TextStyle(
          color: isLearner ? Colors.white : AppColors.ink900,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

final class _DarkInlineInfo extends StatelessWidget {
  const _DarkInlineInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.72)),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.72),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

final class _InlineInfo extends StatelessWidget {
  const _InlineInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 16, color: AppColors.ink500),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.ink500,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

final class _MiniAmplitude extends StatelessWidget {
  const _MiniAmplitude({required this.amplitude, this.onDark = false});

  final double amplitude;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final normalized = amplitude.clamp(0.0, 1.0).toDouble();
    return Row(
      children: List<Widget>.generate(8, (index) {
        final active = index / 8 <= normalized;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: 3,
          height: active ? 18 : 7,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary
                : onDark
                ? Colors.white.withValues(alpha: 0.28)
                : AppColors.ink300,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

final class _AnimatedDots extends StatelessWidget {
  const _AnimatedDots();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.more_horiz_rounded, color: AppColors.primary),
      ],
    );
  }
}

final class _PermissionPanel extends StatelessWidget {
  const _PermissionPanel({required this.permanentlyDenied});

  final bool permanentlyDenied;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PronunciationPracticeBloc>();
    return _InlineFailurePanel(
      message: permanentlyDenied
          ? 'Micro đang bị chặn. Hãy mở cài đặt để cấp quyền.'
          : 'Ứng dụng cần quyền micro để ghi âm.',
      onRetry: () => permanentlyDenied
          ? bloc.add(const OpenAppSettings())
          : bloc.add(const StartRecording()),
    );
  }
}

final class _InlineFailurePanel extends StatelessWidget {
  const _InlineFailurePanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(message)),
        const SizedBox(width: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Thử lại'),
        ),
      ],
    );
  }
}

void _showScriptPreview(
  BuildContext context,
  PronunciationDialogueDetail detail,
) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            Text(
              'Kịch bản đầy đủ',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final turn in detail.turns) ...<Widget>[
              Text(
                '${turn.orderIndex}. ${turn.speakerDisplayName}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: turn.isLearnerTurn
                      ? AppColors.primary
                      : AppColors.ink500,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(turn.targetText),
              if (turn.translation case final translation?) Text(translation),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      );
    },
  );
}

int _learnerStep(
  PronunciationDialogueDetail detail,
  PronunciationDialogueTurn turn,
) {
  final index = detail.assessableTurns.indexWhere((item) => item.id == turn.id);
  return index < 0 ? turn.orderIndex : index + 1;
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
