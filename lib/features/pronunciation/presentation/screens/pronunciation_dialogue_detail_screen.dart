import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/services/pronunciation_attempt_analysis_coordinator.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/assessment_result_card.dart';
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

enum _DialogueScreenMode { lesson, phrases, session }

final class _DialogueSessionViewState extends State<_DialogueSessionView> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, List<_LearnerChatAttempt>> _learnerAttemptsByTurn =
      <String, List<_LearnerChatAttempt>>{};
  final Map<String, StreamSubscription<Result<AssessmentResult>>>
  _attemptAnalysisSubscriptions =
      <String, StreamSubscription<Result<AssessmentResult>>>{};
  String? _lastPartnerSpeechRequested;
  String? _lastLoadedLearnerTurnId;
  String? _lastAutoContinuedTurnId;
  _DialogueScreenMode _mode = _DialogueScreenMode.lesson;
  int _attemptSequence = 0;

  @override
  void dispose() {
    for (final subscription in _attemptAnalysisSubscriptions.values) {
      unawaited(subscription.cancel());
    }
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          if (_mode == _DialogueScreenMode.phrases) {
            setState(() => _mode = _DialogueScreenMode.lesson);
            return;
          }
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
                    learnerAttemptsByTurn: _learnerAttemptsByTurn,
                    mode: _mode,
                    onClose: () => context.go(AppRoutes.pronunciationDialogues),
                    onOpenPhrases: () =>
                        setState(() => _mode = _DialogueScreenMode.phrases),
                    onBackToLesson: () =>
                        setState(() => _mode = _DialogueScreenMode.lesson),
                    onStartSession: () => _startDialogueSession(context, state),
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
    _watchAttemptAnalysis(state.latestAssessment);
    final sessionBloc = context.read<PronunciationDialogueSessionBloc>();
    final practiceBloc = context.read<PronunciationPracticeBloc>();
    final partnerTurnId = state.currentPartnerTurnId;
    if (_mode == _DialogueScreenMode.session &&
        state.phase == DialogueSessionPhase.presentingPartner &&
        partnerTurnId != null &&
        _lastPartnerSpeechRequested != partnerTurnId) {
      _lastPartnerSpeechRequested = partnerTurnId;
      sessionBloc.add(PartnerSpeechRequested(partnerTurnId));
    }

    final learnerTurnId = state.activeLearnerTurnId;
    final detail = state.detail;
    if (learnerTurnId != null &&
        detail != null &&
        _mode == _DialogueScreenMode.session &&
        state.phase == DialogueSessionPhase.waitingForLearner &&
        _lastLoadedLearnerTurnId != learnerTurnId) {
      _lastLoadedLearnerTurnId = learnerTurnId;
      practiceBloc.add(
        LoadDialogueTurn(dialogueId: detail.id, turnId: learnerTurnId),
      );
    }

    if (_mode == _DialogueScreenMode.session &&
        state.phase == DialogueSessionPhase.quickFeedback &&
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

  void _startDialogueSession(
    BuildContext context,
    PronunciationDialogueSessionState state,
  ) {
    setState(() => _mode = _DialogueScreenMode.session);
    final sessionBloc = context.read<PronunciationDialogueSessionBloc>();
    final practiceBloc = context.read<PronunciationPracticeBloc>();
    final partnerTurnId = state.currentPartnerTurnId;
    if (state.phase == DialogueSessionPhase.presentingPartner &&
        partnerTurnId != null) {
      _lastPartnerSpeechRequested = partnerTurnId;
      sessionBloc.add(PartnerSpeechRequested(partnerTurnId));
      return;
    }
    final learnerTurnId = state.activeLearnerTurnId;
    final detail = state.detail;
    if (learnerTurnId != null && detail != null) {
      _lastLoadedLearnerTurnId = learnerTurnId;
      practiceBloc.add(
        LoadDialogueTurn(dialogueId: detail.id, turnId: learnerTurnId),
      );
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
        _appendPendingLearnerAttempt(sessionBloc.state.activeLearnerTurnId);
        sessionBloc.add(const DialogueAssessmentSubmitted());
      case PronunciationPracticeStatus.assessmentSuccess:
        final result = state.assessmentResult;
        if (result != null) {
          final sessionState = sessionBloc.state;
          final summary = dialogueSummaryFromAssessment(result);
          _completePendingLearnerAttempt(
            turnId: sessionState.activeLearnerTurnId,
            assessment: result,
            summary: summary,
          );
          sessionBloc.add(
            PronunciationDialogueSessionAssessmentSucceeded(result),
          );
          if (!summary.advancesDialogue &&
              sessionState.detail != null &&
              sessionState.activeLearnerTurnId != null) {
            _lastLoadedLearnerTurnId = null;
          }
        }
      case PronunciationPracticeStatus.permissionDenied:
      case PronunciationPracticeStatus.permissionPermanentlyDenied:
      case PronunciationPracticeStatus.recoverableError:
      case PronunciationPracticeStatus.modelNotReady:
      case PronunciationPracticeStatus.requestInProgress:
      case PronunciationPracticeStatus.terminalError:
        final failure = state.failure;
        if (failure != null) {
          _removePendingLearnerAttempt(sessionBloc.state.activeLearnerTurnId);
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

  void _appendPendingLearnerAttempt(String? turnId) {
    if (turnId == null || !mounted) {
      return;
    }
    final attempts = List<_LearnerChatAttempt>.of(
      _learnerAttemptsByTurn[turnId] ?? const <_LearnerChatAttempt>[],
    );
    if (attempts.any((attempt) => attempt.isPending)) {
      return;
    }
    setState(() {
      _learnerAttemptsByTurn[turnId] = <_LearnerChatAttempt>[
        ...attempts,
        _LearnerChatAttempt.pending(
          id: 'pending-${++_attemptSequence}',
          turnId: turnId,
        ),
      ];
    });
  }

  void _completePendingLearnerAttempt({
    required String? turnId,
    required AssessmentResult assessment,
    required DialogueTurnAssessmentSummary summary,
  }) {
    if (turnId == null || !mounted) {
      return;
    }
    final attempts = List<_LearnerChatAttempt>.of(
      _learnerAttemptsByTurn[turnId] ?? const <_LearnerChatAttempt>[],
    );
    final completed = _LearnerChatAttempt.assessed(
      id: assessment.attemptId,
      turnId: turnId,
      summary: summary,
      assessment: assessment,
    );
    final pendingIndex = attempts.lastIndexWhere(
      (attempt) => attempt.isPending,
    );
    setState(() {
      if (pendingIndex >= 0) {
        attempts[pendingIndex] = completed;
      } else {
        attempts.add(completed);
      }
      _learnerAttemptsByTurn[turnId] = attempts;
    });
  }

  void _removePendingLearnerAttempt(String? turnId) {
    if (turnId == null || !mounted) {
      return;
    }
    final attempts = List<_LearnerChatAttempt>.of(
      _learnerAttemptsByTurn[turnId] ?? const <_LearnerChatAttempt>[],
    )..removeWhere((attempt) => attempt.isPending);
    setState(() {
      if (attempts.isEmpty) {
        _learnerAttemptsByTurn.remove(turnId);
      } else {
        _learnerAttemptsByTurn[turnId] = attempts;
      }
    });
  }

  void _watchAttemptAnalysis(AssessmentResult? assessment) {
    if (assessment == null ||
        !_needsAttemptAnalysis(assessment) ||
        _attemptAnalysisSubscriptions.containsKey(assessment.attemptId)) {
      return;
    }
    late final StreamSubscription<Result<AssessmentResult>> subscription;
    subscription = getIt<PronunciationAttemptAnalysisCoordinator>()
        .watch(assessment)
        .listen(
          (result) {
            final update = result.dataOrNull;
            if (update != null) {
              _replaceLearnerAttemptAnalysis(update);
            }
          },
          onDone: () {
            unawaited(subscription.cancel());
          },
        );
    _attemptAnalysisSubscriptions[assessment.attemptId] = subscription;
  }

  bool _needsAttemptAnalysis(AssessmentResult assessment) {
    if (assessment.audioQuality?.status == AudioQualityStatus.silence ||
        assessment.scoreStatus ==
            PronunciationScoreStatus.rejectedContentMismatch ||
        assessment.contentMatch?.status == ContentMatchStatus.mismatched ||
        assessment.detailedFeedback?.phonemeAssessment?.reason
                ?.trim()
                .toUpperCase() ==
            'CONTENT_MISMATCH') {
      return false;
    }
    final detailedFeedback = assessment.detailedFeedback;
    return detailedFeedback?.phonemeAssessment?.available != true ||
        !detailedFeedback!.words.any((word) => word.phonemes.isNotEmpty);
  }

  void _replaceLearnerAttemptAnalysis(AssessmentResult assessment) {
    if (!mounted) {
      return;
    }
    for (final entry in _learnerAttemptsByTurn.entries) {
      final attempts = List<_LearnerChatAttempt>.of(entry.value);
      final index = attempts.indexWhere(
        (attempt) => attempt.id == assessment.attemptId,
      );
      if (index < 0) {
        continue;
      }
      final current = attempts[index];
      if (current.summary == null) {
        return;
      }
      setState(() {
        attempts[index] = _LearnerChatAttempt.assessed(
          id: current.id,
          turnId: current.turnId,
          summary: current.summary!,
          assessment: assessment,
        );
        _learnerAttemptsByTurn[entry.key] = attempts;
      });
      return;
    }

    final sessionState = context.read<PronunciationDialogueSessionBloc>().state;
    final turnId = sessionState.attemptIdByLearnerTurn.entries
        .where((entry) => entry.value == assessment.attemptId)
        .map((entry) => entry.key)
        .firstOrNull;
    if (turnId == null) {
      return;
    }
    final summary = sessionState.assessmentSummaryByLearnerTurn[turnId];
    if (summary == null) {
      return;
    }
    setState(() {
      _learnerAttemptsByTurn[turnId] = <_LearnerChatAttempt>[
        _LearnerChatAttempt.assessed(
          id: assessment.attemptId,
          turnId: turnId,
          summary: summary,
          assessment: assessment,
        ),
      ];
    });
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
    required this.learnerAttemptsByTurn,
    required this.mode,
    required this.onClose,
    required this.onOpenPhrases,
    required this.onBackToLesson,
    required this.onStartSession,
  });

  final PronunciationDialogueSessionState state;
  final ScrollController scrollController;
  final Map<String, List<_LearnerChatAttempt>> learnerAttemptsByTurn;
  final _DialogueScreenMode mode;
  final VoidCallback onClose;
  final VoidCallback onOpenPhrases;
  final VoidCallback onBackToLesson;
  final VoidCallback onStartSession;

  @override
  Widget build(BuildContext context) {
    if (mode == _DialogueScreenMode.lesson) {
      return _DialogueLessonIntroScreen(
        detail: state.detail!,
        onClose: onClose,
        onOpenPhrases: onOpenPhrases,
        onStart: onStartSession,
      );
    }
    if (mode == _DialogueScreenMode.phrases) {
      return _DialoguePhraseBankScreen(
        detail: state.detail!,
        onBack: onBackToLesson,
        onStart: onStartSession,
      );
    }
    return Stack(
      children: <Widget>[
        _DialogueBackdrop(coverKey: state.detail!.coverKey),
        SafeArea(
          child: Column(
            children: <Widget>[
              _RoleplayTopBar(
                onClose: () => context.go(AppRoutes.pronunciationDialogues),
              ),
              Expanded(
                child: Stack(
                  children: <Widget>[
                    _DialogueTimeline(
                      state: state,
                      controller: scrollController,
                      learnerAttemptsByTurn: learnerAttemptsByTurn,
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
    context.push(_legacyPronunciationAttemptDetail(attemptId));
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

final class _DialogueLessonIntroScreen extends StatelessWidget {
  const _DialogueLessonIntroScreen({
    required this.detail,
    required this.onClose,
    required this.onOpenPhrases,
    required this.onStart,
  });

  final PronunciationDialogueDetail detail;
  final VoidCallback onClose;
  final VoidCallback onOpenPhrases;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final objectives = _dialogueObjectives(detail);
    const heroHeight = 238.0;
    const sheetOverlap = 18.0;
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      body: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: heroHeight,
            child: _LessonHero(detail: detail, onClose: onClose),
          ),
          Positioned.fill(
            top: heroHeight - sheetOverlap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(34),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.primaryDark.withValues(alpha: 0.12),
                    blurRadius: 28,
                    offset: const Offset(0, -10),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  124,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _dialogueDisplayTitle(detail),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppColors.ink900,
                        fontWeight: FontWeight.w900,
                        height: 1.10,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        Text(
                          'Độ khó:',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.ink500,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        for (var index = 0; index < 5; index++)
                          Container(
                            width: 11,
                            height: 22,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              color: index < _difficultyBars(detail)
                                  ? AppColors.primary
                                  : AppColors.neutral200,
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _dialogueScenarioVi(detail),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink700,
                        height: 1.38,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'NHIỆM VỤ',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink500,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final objective in objectives)
                      _MissionRow(text: objective),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryLight,
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.large,
                            ),
                          ),
                        ),
                        onPressed: onOpenPhrases,
                        icon: const Icon(Icons.menu_book_rounded, size: 19),
                        label: Text(
                          'Mẫu câu nên dùng',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.xl,
            right: AppSpacing.xl,
            bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.md,
            child: _GradientCtaButton(label: 'Bắt đầu', onPressed: onStart),
          ),
        ],
      ),
    );
  }
}

final class _LessonHero extends StatelessWidget {
  const _LessonHero({required this.detail, required this.onClose});

  final PronunciationDialogueDetail detail;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final partnerName = detail.partnerDisplayName ?? 'Mr. Minh';
    return SizedBox(
      height: 238,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  Color(0xFFDBEAFE),
                  Color(0xFFEFF6FF),
                  Color(0xFFFFFFFF),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            right: -34,
            top: 38,
            child: Container(
              width: 138,
              height: 138,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -28,
            bottom: 12,
            child: Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.80),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            bottom: 32,
            child: Container(
              width: 78,
              height: 78,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.90),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.16),
                ),
              ),
              child: Text(
                _partnerEmoji(partnerName),
                style: const TextStyle(fontSize: 42),
              ),
            ),
          ),
          Positioned(
            right: AppSpacing.lg,
            bottom: 28,
            child: Container(
              width: 214,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.ink900.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    partnerName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const _TraitBar(label: 'Thân thiện', value: .72),
                  const _TraitBar(label: 'Tò mò', value: .88),
                  const _TraitBar(label: 'Nói rõ', value: .96),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                child: IconButton.filledTonal(
                  onPressed: onClose,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  color: AppColors.primary,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.78),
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

final class _TraitBar extends StatelessWidget {
  const _TraitBar({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${(value * 100).round()}%',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          LinearProgressIndicator(
            value: value,
            minHeight: 2.5,
            backgroundColor: Colors.white24,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

final class _MissionRow extends StatelessWidget {
  const _MissionRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.extension_rounded,
              color: AppColors.primary,
              size: 17,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.ink700,
                fontWeight: FontWeight.w700,
                height: 1.28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _DialoguePhraseBankScreen extends StatelessWidget {
  const _DialoguePhraseBankScreen({
    required this.detail,
    required this.onBack,
    required this.onStart,
  });

  final PronunciationDialogueDetail detail;
  final VoidCallback onBack;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final phraseGroups = _phraseGroupsFor(detail);
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      body: Stack(
        children: <Widget>[
          CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: _PhraseHeader(detail: detail, onBack: onBack),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  108,
                ),
                sliver: SliverList.separated(
                  itemCount: phraseGroups.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.lg),
                  itemBuilder: (context, index) {
                    final group = phraseGroups[index];
                    return _PhraseGroup(group: group);
                  },
                ),
              ),
            ],
          ),
          Positioned(
            left: AppSpacing.xl,
            right: AppSpacing.xl,
            bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.md,
            child: _GradientCtaButton(
              label: 'Bắt đầu tình huống',
              onPressed: onStart,
            ),
          ),
        ],
      ),
    );
  }
}

final class _PhraseHeader extends StatelessWidget {
  const _PhraseHeader({required this.detail, required this.onBack});

  final PronunciationDialogueDetail detail;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        MediaQuery.paddingOf(context).top + AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[Color(0xFFEFF6FF), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'TÌNH HUỐNG',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .7,
                      ),
                    ),
                    Text(
                      _dialogueDisplayTitle(detail),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.ink900,
                        fontWeight: FontWeight.w900,
                        height: 1.12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _PhraseGroup extends StatelessWidget {
  const _PhraseGroup({required this.group});

  final _PhraseGroupData group;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(Icons.edit_rounded, color: AppColors.primary, size: 18),
            const SizedBox(width: AppSpacing.xs),
            Text(
              group.prompt,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.ink500,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final phrase in group.phrases) _PhraseCard(phrase: phrase),
      ],
    );
  }
}

final class _PhraseCard extends StatelessWidget {
  const _PhraseCard({required this.phrase});

  final _PhraseData phrase;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.volume_up_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  phrase.english,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.ink900,
                    fontWeight: FontWeight.w900,
                    height: 1.20,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  phrase.vi,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _GradientCtaButton extends StatelessWidget {
  const _GradientCtaButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onPressed,
        child: Ink(
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[AppColors.primary, AppColors.primaryDark],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _PhraseGroupData {
  const _PhraseGroupData({required this.prompt, required this.phrases});

  final String prompt;
  final List<_PhraseData> phrases;
}

final class _PhraseData {
  const _PhraseData({required this.english, required this.vi});

  final String english;
  final String vi;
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
  const _RoleplayTopBar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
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
          const Spacer(),
          const SizedBox(width: 48),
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

final class _LearnerChatAttempt {
  const _LearnerChatAttempt._({
    required this.id,
    required this.turnId,
    required this.summary,
    required this.assessment,
    required this.isPending,
  });

  factory _LearnerChatAttempt.pending({
    required String id,
    required String turnId,
  }) {
    return _LearnerChatAttempt._(
      id: id,
      turnId: turnId,
      summary: null,
      assessment: null,
      isPending: true,
    );
  }

  factory _LearnerChatAttempt.assessed({
    required String id,
    required String turnId,
    required DialogueTurnAssessmentSummary summary,
    required AssessmentResult? assessment,
  }) {
    return _LearnerChatAttempt._(
      id: id,
      turnId: turnId,
      summary: summary,
      assessment: assessment,
      isPending: false,
    );
  }

  final String id;
  final String turnId;
  final DialogueTurnAssessmentSummary? summary;
  final AssessmentResult? assessment;
  final bool isPending;
}

final class _OpeningPromptBubble extends StatefulWidget {
  const _OpeningPromptBubble({required this.detail});

  final PronunciationDialogueDetail detail;

  @override
  State<_OpeningPromptBubble> createState() => _OpeningPromptBubbleState();
}

final class _OpeningPromptBubbleState extends State<_OpeningPromptBubble> {
  Timer? _revealTimer;
  bool _showPrompt = false;

  @override
  void initState() {
    super.initState();
    _scheduleReveal();
  }

  @override
  void didUpdateWidget(covariant _OpeningPromptBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detail.id != widget.detail.id) {
      _showPrompt = false;
      _scheduleReveal();
    }
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  void _scheduleReveal() {
    _revealTimer?.cancel();
    _revealTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _showPrompt = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    if (!_showPrompt) {
      return _PartnerTypingBubble(
        speakerDisplayName: detail.partnerDisplayName ?? 'Partner',
      );
    }
    final prompt = 'Hi, let’s start. Could you answer my question in English?';
    return _PartnerMessageBubble(
      turn: PronunciationDialogueTurn(
        id: 'synthetic-opening-${detail.id}',
        orderIndex: 0,
        turnRole: 'PARTNER',
        isAssessable: false,
        speakerKey: 'partner',
        speakerDisplayName: detail.partnerDisplayName ?? 'Partner',
        targetText: prompt,
        translation: 'Mình sẽ hỏi trước, bạn trả lời bằng tiếng Anh nhé.',
        attemptCount: 0,
        isCompleted: false,
        totalTurnCount: detail.totalTurnCount,
      ),
      speechState: DialoguePartnerSpeechState.idle,
    );
  }
}

final class _DialogueTimeline extends StatelessWidget {
  const _DialogueTimeline({
    required this.state,
    required this.controller,
    required this.learnerAttemptsByTurn,
  });

  final PronunciationDialogueSessionState state;
  final ScrollController controller;
  final Map<String, List<_LearnerChatAttempt>> learnerAttemptsByTurn;

  @override
  Widget build(BuildContext context) {
    final turns = state.visibleTurns;
    final shouldShowOpeningPrompt =
        turns.isNotEmpty && turns.first.isLearnerTurn;
    final openingCount = shouldShowOpeningPrompt ? 1 : 0;
    return ListView.separated(
      key: const Key('dialogueSessionTimeline'),
      controller: controller,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        204,
      ),
      itemCount: turns.length + 1 + openingCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _ScenarioBriefCard(state: state);
        }
        if (shouldShowOpeningPrompt && index == 1) {
          return _OpeningPromptBubble(detail: state.detail!);
        }
        final turn = turns[index - 1 - openingCount];
        if (!turn.isLearnerTurn) {
          return _PartnerMessageBubble(
            key: ValueKey<String>('partner-turn-${turn.id}'),
            turn: turn,
            speechState: state.currentPartnerTurnId == turn.id
                ? state.partnerSpeechState
                : DialoguePartnerSpeechState.idle,
          );
        }
        final isActiveTurn = state.activeLearnerTurnId == turn.id;
        final attempts = _attemptsForTurn(turn);
        if (attempts.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          key: ValueKey<String>('learner-response-group-${turn.id}'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final attempt in attempts) ...<Widget>[
              _LearnerResponseBubble(
                key: ValueKey<String>('learner-response-${attempt.id}'),
                turn: turn,
                summary: attempt.summary,
                assessment: attempt.assessment,
                isPending: attempt.isPending,
                onFeedbackTap: attempt.summary == null
                    ? null
                    : () => _showAssessmentBottomSheet(
                        context,
                        turn: turn,
                        summary: attempt.summary!,
                        assessment: attempt.assessment,
                        attemptId:
                            attempt.assessment?.attemptId ??
                            state.attemptIdByLearnerTurn[turn.id],
                      ),
              ),
              if (attempt.summary != null &&
                  !attempt.summary!.advancesDialogue &&
                  isActiveTurn) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: _PartnerRetryBubble(
                    partnerName:
                        state.detail?.partnerDisplayName ?? 'Người đối thoại',
                    text: _contextualPartnerReply(
                      detail: state.detail!,
                      turn: turn,
                      summary: attempt.summary!,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ],
        );
      },
    );
  }

  List<_LearnerChatAttempt> _attemptsForTurn(PronunciationDialogueTurn turn) {
    final localAttempts = learnerAttemptsByTurn[turn.id];
    if (localAttempts != null && localAttempts.isNotEmpty) {
      return localAttempts;
    }
    final summary = state.assessmentSummaryByLearnerTurn[turn.id];
    if (summary == null) {
      final isSubmitting =
          state.activeLearnerTurnId == turn.id &&
          state.phase == DialogueSessionPhase.submitting;
      if (!isSubmitting) {
        return const <_LearnerChatAttempt>[];
      }
      return <_LearnerChatAttempt>[
        _LearnerChatAttempt.pending(id: 'pending-${turn.id}', turnId: turn.id),
      ];
    }
    final latestAssessment = state.latestAssessment;
    final assessment = latestAssessment?.attemptId == summary.attemptId
        ? latestAssessment
        : null;
    return <_LearnerChatAttempt>[
      _LearnerChatAttempt.assessed(
        id: summary.attemptId,
        turnId: turn.id,
        summary: summary,
        assessment: assessment,
      ),
    ];
  }
}

final class _ScenarioBriefCard extends StatelessWidget {
  const _ScenarioBriefCard({required this.state});

  final PronunciationDialogueSessionState state;

  @override
  Widget build(BuildContext context) {
    final detail = state.detail!;
    final theme = Theme.of(context);
    final objectives = _dialogueObjectives(detail);
    return Semantics(
      label: 'Tình huống: ${_dialogueScenarioVi(detail)}',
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
            _dialogueScenarioVi(detail),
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

final class _PartnerTypingBubble extends StatelessWidget {
  const _PartnerTypingBubble({required this.speakerDisplayName});

  final String speakerDisplayName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$speakerDisplayName đang soạn lời thoại',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CharacterAvatar(name: speakerDisplayName, isLearner: false),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 190),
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
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.volume_up_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        speakerDisplayName,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.76),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const _AnimatedTypingDots(),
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

final class _AnimatedTypingDots extends StatefulWidget {
  const _AnimatedTypingDots();

  @override
  State<_AnimatedTypingDots> createState() => _AnimatedTypingDotsState();
}

final class _AnimatedTypingDotsState extends State<_AnimatedTypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var index = 0; index < 3; index++)
              Container(
                width: 5,
                height:
                    5 +
                    (1 -
                                ((_controller.value - index / 3).abs() * 3)
                                    .clamp(0.0, 1.0))
                            .toDouble() *
                        4,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.72),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        );
      },
    );
  }
}

final class _PartnerMessageBubble extends StatelessWidget {
  const _PartnerMessageBubble({
    required this.turn,
    required this.speechState,
    super.key,
  });

  final PronunciationDialogueTurn turn;
  final DialoguePartnerSpeechState speechState;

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

final class _LearnerResponseBubble extends StatelessWidget {
  const _LearnerResponseBubble({
    required this.turn,
    required this.summary,
    required this.assessment,
    required this.isPending,
    required this.onFeedbackTap,
    super.key,
  });

  final PronunciationDialogueTurn turn;
  final DialogueTurnAssessmentSummary? summary;
  final AssessmentResult? assessment;
  final bool isPending;
  final VoidCallback? onFeedbackTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayText = isPending
        ? '...'
        : _learnerResponseText(turn: turn, assessment: assessment);
    return Semantics(
      label: summary == null
          ? 'Đang gửi câu trả lời của bạn'
          : 'Kết quả câu trả lời của bạn: ${summary!.label}. $displayText',
      child: Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 290),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: summary == null ? null : onFeedbackTap,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFF2F6EF8), AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(10),
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      displayText,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                        height: 1.22,
                        fontWeight: FontWeight.w800,
                        fontSize: isPending ? 26 : null,
                        letterSpacing: isPending ? 1.4 : null,
                      ),
                    ),
                    if (summary case final summary?) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      _AssessmentBadge(summary: summary, highContrast: true),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _PartnerRetryBubble extends StatelessWidget {
  const _PartnerRetryBubble({required this.partnerName, required this.text});

  final String partnerName;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$partnerName nói lại: $text',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CharacterAvatar(name: partnerName, isLearner: false),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF202226).withValues(alpha: 0.92),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppRadius.medium),
                    topRight: Radius.circular(AppRadius.xLarge),
                    bottomLeft: Radius.circular(AppRadius.xLarge),
                    bottomRight: Radius.circular(AppRadius.xLarge),
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.volume_up_rounded,
                        color: AppColors.primary,
                        size: 19,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          text,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            height: 1.28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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

final class _AssessmentSummarySheet extends StatelessWidget {
  const _AssessmentSummarySheet({
    required this.turn,
    required this.summary,
    required this.attemptId,
  });

  final PronunciationDialogueTurn turn;
  final DialogueTurnAssessmentSummary summary;
  final String? attemptId;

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
            _AssessmentBadge(summary: summary),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Chi tiết câu trả lời',
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.ink900,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              summary.message ?? 'Bạn có thể bấm xem chi tiết để xem từng âm.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.ink700,
                height: 1.35,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Câu gợi ý',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.ink500,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              turn.targetText,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.ink900,
                height: 1.28,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (attemptId != null) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push(_legacyPronunciationAttemptDetail(attemptId!));
                  },
                  icon: const Icon(Icons.analytics_outlined),
                  label: const Text('Xem chi tiết đầy đủ'),
                ),
              ),
            ],
          ],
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
    required this.practiceState,
  });

  final PronunciationDialogueTurn turn;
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
          AppSpacing.xl + bottom,
        ),
        child: _PracticeControls(state: practiceState),
      ),
    );
  }
}

final class _PracticeControls extends StatelessWidget {
  const _PracticeControls({required this.state});

  final PronunciationPracticeState state;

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
        onRecord: () => bloc.add(const StartRecording()),
      ),
    };
  }
}

final class _WaitingMicControls extends StatelessWidget {
  const _WaitingMicControls({required this.onRecord});

  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const _SpeechHintBubble(text: 'Bấm để nói'),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 62,
          child: Center(child: _PrimaryMicButton(onPressed: onRecord)),
        ),
      ],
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
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(Icons.mic_rounded, color: Colors.white, size: 26),
          ),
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
  });

  final Duration duration;
  final double amplitude;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const _RecordingHintBubble(text: 'Đang thu âm, bấm để dừng'),
        const SizedBox(height: AppSpacing.xs),
        _RecordingWaveButton(
          duration: duration,
          amplitude: amplitude,
          onPressed: onStop,
        ),
      ],
    );
  }
}

final class _RecordingHintBubble extends StatelessWidget {
  const _RecordingHintBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xLarge),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: const Color(0xFFFF8A22),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        ClipPath(
          clipper: const _DownCaretClipper(),
          child: Container(width: 34, height: 22, color: Colors.white),
        ),
      ],
    );
  }
}

final class _RecordingWaveButton extends StatelessWidget {
  const _RecordingWaveButton({
    required this.duration,
    required this.amplitude,
    required this.onPressed,
  });

  final Duration duration;
  final double amplitude;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Đang ghi âm ${_formatDuration(duration)}, bấm để dừng',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(40),
          onTap: onPressed,
          child: Ink(
            width: 72,
            height: 50,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFFFFA23A), Color(0xFFFF7B32)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(child: _RecordingWaveIcon(amplitude: amplitude)),
          ),
        ),
      ),
    );
  }
}

final class _RecordingWaveIcon extends StatelessWidget {
  const _RecordingWaveIcon({required this.amplitude});

  final double amplitude;

  @override
  Widget build(BuildContext context) {
    final normalized = amplitude.clamp(0.0, 1.0).toDouble();
    final heights = <double>[
      8 + normalized * 6,
      18 + normalized * 6,
      26 + normalized * 5,
      16 + normalized * 7,
      30 + normalized * 4,
      18 + normalized * 6,
      8 + normalized * 6,
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        for (final height in heights)
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            width: 5,
            height: height,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
      ],
    );
  }
}

final class _DownCaretClipper extends CustomClipper<Path> {
  const _DownCaretClipper();

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.30),
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _GlassActionButton(
              onPressed: onPlay,
              icon: isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              label: isPlaying ? 'Dừng' : 'Nghe',
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _GlassActionButton(
              onPressed: onRetake,
              icon: Icons.refresh_rounded,
              label: 'Ghi lại',
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xLarge),
                ),
              ),
              onPressed: onSubmit,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('Gửi'),
            ),
          ),
        ],
      ),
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
        minimumSize: const Size.fromHeight(44),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        foregroundColor: Colors.white,
        backgroundColor: Colors.white.withValues(alpha: 0.12),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
        ),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
      ),
    );
  }
}

final class _SubmittingPanel extends StatelessWidget {
  const _SubmittingPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
          SizedBox(width: AppSpacing.sm),
          Text(
            'Đang chấm...',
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
        'Hãy thử ghi âm lại câu trả lời này.';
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
            const Text(
              'Bạn đã hoàn thành các phần nói chính trong tình huống này.',
            ),
            if (summary.strongestTurns.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              _CompletionTurnList(
                title: 'Phần nói tốt nhất',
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
                label: const Text('Luyện phần cần cải thiện'),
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
    final score = summary.score == null || highContrast
        ? ''
        : ' · ${summary.score}';
    final badgeColor = highContrast ? Colors.white : color;
    return Semantics(
      label: 'Trạng thái phát âm: ${summary.label}$score',
      child: Container(
        constraints: BoxConstraints(minHeight: highContrast ? 26 : 34),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 4,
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
            if (!highContrast) ...<Widget>[
              Icon(icon, size: 15, color: badgeColor),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              '${summary.label}$score',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: badgeColor,
                fontWeight: FontWeight.w900,
                fontSize: highContrast ? 12 : null,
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
    return CircleAvatar(
      radius: 20,
      backgroundColor: isLearner
          ? AppColors.primary.withValues(alpha: 0.92)
          : Colors.white.withValues(alpha: 0.94),
      child: Text(
        isLearner ? '🙂' : _partnerEmoji(name),
        style: const TextStyle(fontSize: 21),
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

void _showAssessmentBottomSheet(
  BuildContext context, {
  required PronunciationDialogueTurn turn,
  required DialogueTurnAssessmentSummary summary,
  required AssessmentResult? assessment,
  required String? attemptId,
}) {
  context.read<PronunciationDialogueSessionBloc>().add(
    const QuickFeedbackDetailsRequested(),
  );
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      if (assessment != null) {
        return SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            minChildSize: 0.38,
            maxChildSize: 0.94,
            builder: (context, controller) {
              return Container(
                margin: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.xLarge),
                ),
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: <Widget>[
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.ink300,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AssessmentResultCard(result: assessment),
                  ],
                ),
              );
            },
          ),
        );
      }
      return _AssessmentSummarySheet(
        turn: turn,
        summary: summary,
        attemptId: attemptId,
      );
    },
  );
}

String _learnerResponseText({
  required PronunciationDialogueTurn turn,
  required AssessmentResult? assessment,
}) {
  final recognizedText = assessment?.contentMatch?.recognizedText.trim();
  if (recognizedText != null && recognizedText.isNotEmpty) {
    return recognizedText;
  }
  if (turn.isCompleted) {
    return turn.targetText;
  }
  return 'Bạn vừa trả lời';
}

String _dialogueDisplayTitle(PronunciationDialogueDetail detail) {
  final slug = detail.slug.toLowerCase();
  if (slug.contains('interview') || slug.contains('career')) {
    return 'Nhạc phụ đại nhân phỏng vấn!!!';
  }
  if (slug.contains('coffee')) {
    return 'Gọi món ở quán cà phê';
  }
  if (slug.contains('travel') || slug.contains('hotel')) {
    return 'Chuyến đi bất ngờ';
  }
  return detail.title;
}

String _dialogueScenarioVi(PronunciationDialogueDetail detail) {
  final slug = detail.slug.toLowerCase();
  final source = '${detail.scenarioContext ?? ''} ${detail.description}'
      .toLowerCase();
  if (slug.contains('interview') ||
      slug.contains('career') ||
      source.contains('interview') ||
      source.contains('job')) {
    return 'Bạn đang trong một buổi phỏng vấn bất ngờ. Hãy lắng nghe câu hỏi và trả lời rõ ràng bằng tiếng Anh.';
  }
  if (slug.contains('coffee') ||
      slug.contains('cafe') ||
      source.contains('coffee') ||
      source.contains('drink') ||
      source.contains('cafe')) {
    return 'Bạn đang ở quán cà phê. Hãy nghe nhân viên hỏi và gọi món thật tự nhiên bằng tiếng Anh.';
  }
  if (slug.contains('hotel') ||
      slug.contains('travel') ||
      source.contains('hotel') ||
      source.contains('travel')) {
    return 'Bạn vừa đến khách sạn trong một chuyến đi. Hãy trả lời lễ tân để hoàn tất nhận phòng.';
  }
  final raw = detail.scenarioContext ?? detail.description;
  if (_looksVietnamese(raw)) {
    return raw;
  }
  return 'Bạn đang trong một tình huống giao tiếp đời thường. Hãy nghe câu hỏi và trả lời tự nhiên bằng tiếng Anh.';
}

bool _looksVietnamese(String value) {
  return RegExp(
    r'[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ]',
    caseSensitive: false,
  ).hasMatch(value);
}

List<String> _dialogueObjectives(PronunciationDialogueDetail detail) {
  final objectives = detail.objectives;
  if (objectives.isNotEmpty) {
    return objectives.take(7).toList(growable: false);
  }
  final slug = detail.slug.toLowerCase();
  if (slug.contains('interview') || slug.contains('career')) {
    return const <String>[
      'Hãy là chính mình',
      'Trả lời tên tuổi quê quán',
      'Kể tên công ty đang làm',
      'Nói thời gian làm việc',
      'Nêu điểm bạn yêu thích ở công ty',
      'Kể một khuyết điểm bự nhất',
    ];
  }
  return <String>[
    'Lắng nghe ${detail.partnerDisplayName ?? 'người đối thoại'} hỏi',
    'Trả lời tự nhiên bằng tiếng Anh',
    'Nói rõ ý chính của bạn',
    'Bấm kết quả để xem chi tiết phát âm',
  ];
}

int _difficultyBars(PronunciationDialogueDetail detail) {
  final value = detail.difficulty.toUpperCase();
  if (value.contains('ADVANCED')) {
    return 5;
  }
  if (value.contains('INTERMEDIATE') || value.contains('MEDIUM')) {
    return 3;
  }
  return 2;
}

String _partnerEmoji(String name) {
  final normalized = name.toLowerCase();
  if (normalized.contains('minh') ||
      normalized.contains('mr') ||
      normalized.contains('interviewer') ||
      normalized.contains('manager')) {
    return '👴';
  }
  if (normalized.contains('mia') ||
      normalized.contains('anna') ||
      normalized.contains('barista')) {
    return '👩‍🦰';
  }
  if (normalized.contains('teacher')) {
    return '👩‍🏫';
  }
  return '🧑‍💼';
}

String _contextualPartnerReply({
  required PronunciationDialogueDetail detail,
  required PronunciationDialogueTurn turn,
  required DialogueTurnAssessmentSummary summary,
}) {
  final target = turn.targetText.toLowerCase();
  final isUnclear =
      summary.status == DialogueAssessmentDisplayStatus.unassessed ||
      summary.status == DialogueAssessmentDisplayStatus.wrong;
  if (target.contains('name')) {
    return isUnclear
        ? "Sorry, I didn't catch your name. Could you say it again?"
        : 'Nice to meet you. Where are you from?';
  }
  if (target.contains('from') ||
      target.contains('hometown') ||
      target.contains('live')) {
    return isUnclear
        ? "Could you tell me where you're from one more time?"
        : 'Interesting. Tell me a little more about your background.';
  }
  if (target.contains('work') ||
      target.contains('job') ||
      target.contains('company')) {
    return isUnclear
        ? 'I need a clearer answer about your work. Could you try again?'
        : 'Good. What do you like most about that work?';
  }
  if (target.contains('coffee') || target.contains('drink')) {
    return isUnclear
        ? 'Sorry, which drink would you like? Could you repeat that?'
        : 'Great choice. Would you like anything else with that?';
  }
  if (detail.slug.toLowerCase().contains('interview')) {
    return isUnclear
        ? "I'm not sure I understood. Please answer the interview question again."
        : 'Alright. Let me ask you one more question.';
  }
  return isUnclear
      ? "Sorry, I didn't understand that clearly. Could you answer again?"
      : 'Got it. Let me continue the conversation.';
}

List<_PhraseGroupData> _phraseGroupsFor(PronunciationDialogueDetail detail) {
  final slug = detail.slug.toLowerCase();
  if (slug.contains('interview') || slug.contains('career')) {
    return const <_PhraseGroupData>[
      _PhraseGroupData(
        prompt: "What's your name?",
        phrases: <_PhraseData>[
          _PhraseData(english: 'My name is ___.', vi: 'Tên tôi là ___.'),
          _PhraseData(
            english: 'You can call me ___.',
            vi: 'Bạn có thể gọi tôi là ___.',
          ),
        ],
      ),
      _PhraseGroupData(
        prompt: 'Where are you from?',
        phrases: <_PhraseData>[
          _PhraseData(english: 'I live in ___.', vi: 'Tôi sống ở ___.'),
          _PhraseData(
            english: 'I come from a small town.',
            vi: 'Tôi đến từ một thị trấn nhỏ.',
          ),
          _PhraseData(
            english: 'I live near a shopping mall.',
            vi: 'Tôi sống gần trung tâm mua sắm.',
          ),
        ],
      ),
      _PhraseGroupData(
        prompt: 'Tell me about your work.',
        phrases: <_PhraseData>[
          _PhraseData(english: 'I work at ___.', vi: 'Tôi làm việc tại ___.'),
          _PhraseData(
            english: 'I have worked there for two years.',
            vi: 'Tôi đã làm ở đó được hai năm.',
          ),
          _PhraseData(
            english: 'I enjoy working with my team.',
            vi: 'Tôi thích làm việc cùng đội của mình.',
          ),
        ],
      ),
    ];
  }
  return const <_PhraseGroupData>[
    _PhraseGroupData(
      prompt: 'Start the conversation',
      phrases: <_PhraseData>[
        _PhraseData(
          english: 'Hi, nice to meet you.',
          vi: 'Xin chào, rất vui được gặp bạn.',
        ),
        _PhraseData(
          english: 'Could you say that again?',
          vi: 'Bạn có thể nói lại không?',
        ),
      ],
    ),
    _PhraseGroupData(
      prompt: 'Answer naturally',
      phrases: <_PhraseData>[
        _PhraseData(english: 'I think ___.', vi: 'Tôi nghĩ là ___.'),
        _PhraseData(
          english: 'That sounds good to me.',
          vi: 'Điều đó nghe ổn với tôi.',
        ),
        _PhraseData(
          english: 'Let me explain a little more.',
          vi: 'Để tôi giải thích thêm một chút.',
        ),
      ],
    ),
  ];
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String _legacyPronunciationAttemptDetail(String attemptId) {
  return '/practice/pronunciation/attempts/$attemptId';
}
