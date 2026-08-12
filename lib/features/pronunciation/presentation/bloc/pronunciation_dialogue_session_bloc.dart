import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/services/dialogue_partner_speech_service.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_state.dart';

@injectable
final class PronunciationDialogueSessionBloc
    extends
        Bloc<
          PronunciationDialogueSessionEvent,
          PronunciationDialogueSessionState
        > {
  PronunciationDialogueSessionBloc({
    required PronunciationDialogueRepository repository,
    required DialoguePartnerSpeechService speechService,
  }) : _repository = repository,
       _speechService = speechService,
       super(const PronunciationDialogueSessionState()) {
    on<PronunciationDialogueSessionEvent>(_onEvent, transformer: sequential());
  }

  final PronunciationDialogueRepository _repository;
  final DialoguePartnerSpeechService _speechService;
  String? _dialogueId;

  Future<void> _onEvent(
    PronunciationDialogueSessionEvent event,
    Emitter<PronunciationDialogueSessionState> emit,
  ) async {
    switch (event) {
      case PronunciationDialogueSessionStarted():
        await _load(event.dialogueId, emit, resume: false);
      case PronunciationDialogueSessionResumed():
        await _load(event.dialogueId, emit, resume: true);
      case PartnerTurnPresented():
        _onPartnerTurnPresented(event.turnId, emit);
      case PartnerSpeechRequested():
        await _onPartnerSpeechRequested(event.turnId, emit);
      case PartnerSpeechCompleted():
        _onPartnerSpeechFinished(event.turnId, emit);
      case PartnerSpeechFailed():
        _onPartnerSpeechFinished(event.turnId, emit);
      case LearnerTurnActivated():
        _activateLearner(event.turnId, emit);
      case DialogueRecordingStarted():
        _mirrorPracticePhase(DialogueSessionPhase.recording, emit);
      case DialogueRecordingStopped():
        _mirrorPracticePhase(DialogueSessionPhase.recorded, emit);
      case DialogueRecordingCancelled():
        _mirrorPracticePhase(DialogueSessionPhase.waitingForLearner, emit);
      case DialogueAssessmentSubmitted():
        _mirrorPracticePhase(DialogueSessionPhase.submitting, emit);
      case PronunciationDialogueSessionAssessmentSucceeded():
        _onAssessmentSucceeded(event.assessment, emit);
      case DialogueAssessmentFailed():
        _onAssessmentFailed(event.error, emit);
      case QuickFeedbackDetailsRequested():
        return;
      case RetryCurrentTurnRequested():
        _onRetryCurrentTurn(emit);
      case ContinueRequested():
        await _onContinueRequested(emit);
      case RestartDialogueRequested():
        final dialogueId = _dialogueId;
        if (dialogueId != null) {
          await _load(dialogueId, emit, resume: false);
        }
      case WeakTurnSelected():
        _activateLearner(event.turnId, emit);
    }
  }

  Future<void> _load(
    String dialogueId,
    Emitter<PronunciationDialogueSessionState> emit, {
    required bool resume,
  }) async {
    _dialogueId = dialogueId;
    await _speechService.stop();
    emit(
      state.copyWith(phase: DialogueSessionPhase.loading, sessionError: null),
    );
    final result = await _repository.getDialogueDetail(dialogueId);
    result.fold(
      onSuccess: (detail) => emit(
        _stateFromDetail(
          detail: detail,
          resume: resume || detail.completedTurnCount > 0,
        ),
      ),
      onFailure: (failure) => emit(
        PronunciationDialogueSessionState(
          phase: DialogueSessionPhase.failure,
          sessionError: failure,
        ),
      ),
    );
  }

  PronunciationDialogueSessionState _stateFromDetail({
    required PronunciationDialogueDetail detail,
    required bool resume,
  }) {
    final attempts = <String, String>{};
    final summaries = <String, DialogueTurnAssessmentSummary>{};
    for (final turn in detail.assessableTurns) {
      final summary = dialogueSummaryFromCompletedTurn(turn);
      if (summary != null) {
        summaries[turn.id] = summary;
        attempts[turn.id] = summary.attemptId;
      }
    }

    if (detail.turns.isEmpty) {
      return PronunciationDialogueSessionState(
        phase: DialogueSessionPhase.completed,
        detail: detail,
        attemptIdByLearnerTurn: attempts,
        assessmentSummaryByLearnerTurn: summaries,
        dialogueProgress: detail.progressPercent,
        completionSummary: detail.completionSummary,
      );
    }

    if (resume) {
      PronunciationDialogueTurn? firstIncompleteLearner;
      for (final turn in detail.assessableTurns) {
        if (!turn.isCompleted) {
          firstIncompleteLearner = turn;
          break;
        }
      }
      if (firstIncompleteLearner != null) {
        final activeIndex = _indexOf(detail, firstIncompleteLearner.id);
        return PronunciationDialogueSessionState(
          phase: DialogueSessionPhase.waitingForLearner,
          detail: detail,
          visibleTurnIds: detail.turns
              .take(activeIndex + 1)
              .map((turn) => turn.id)
              .toList(growable: false),
          currentConversationIndex: activeIndex,
          activeLearnerTurnId: firstIncompleteLearner.id,
          attemptIdByLearnerTurn: attempts,
          assessmentSummaryByLearnerTurn: summaries,
          dialogueProgress: detail.progressPercent,
          completionSummary: detail.completionSummary,
        );
      }
      return PronunciationDialogueSessionState(
        phase: DialogueSessionPhase.completed,
        detail: detail,
        visibleTurnIds: detail.turns.map((turn) => turn.id).toList(),
        currentConversationIndex: detail.turns.length - 1,
        attemptIdByLearnerTurn: attempts,
        assessmentSummaryByLearnerTurn: summaries,
        dialogueProgress: detail.progressPercent,
        completionSummary: detail.completionSummary,
      );
    }

    final firstTurn = detail.turns.first;
    if (firstTurn.isLearnerTurn) {
      return PronunciationDialogueSessionState(
        phase: DialogueSessionPhase.waitingForLearner,
        detail: detail,
        visibleTurnIds: <String>[firstTurn.id],
        activeLearnerTurnId: firstTurn.id,
        attemptIdByLearnerTurn: attempts,
        assessmentSummaryByLearnerTurn: summaries,
        dialogueProgress: detail.progressPercent,
        completionSummary: detail.completionSummary,
      );
    }
    return PronunciationDialogueSessionState(
      phase: DialogueSessionPhase.presentingPartner,
      detail: detail,
      visibleTurnIds: <String>[firstTurn.id],
      currentPartnerTurnId: firstTurn.id,
      attemptIdByLearnerTurn: attempts,
      assessmentSummaryByLearnerTurn: summaries,
      dialogueProgress: detail.progressPercent,
      completionSummary: detail.completionSummary,
    );
  }

  void _onPartnerTurnPresented(
    String turnId,
    Emitter<PronunciationDialogueSessionState> emit,
  ) {
    final detail = state.detail;
    final turn = detail?.turnById(turnId);
    if (detail == null || turn == null || turn.isLearnerTurn) {
      return;
    }
    emit(
      state.copyWith(
        phase: DialogueSessionPhase.presentingPartner,
        currentPartnerTurnId: turnId,
        currentConversationIndex: _indexOf(detail, turnId),
        visibleTurnIds: _appendVisible(state.visibleTurnIds, turnId),
      ),
    );
  }

  Future<void> _onPartnerSpeechRequested(
    String turnId,
    Emitter<PronunciationDialogueSessionState> emit,
  ) async {
    final turn = state.detail?.turnById(turnId);
    if (turn == null || turn.isLearnerTurn) {
      return;
    }
    if (!_speechService.supportsSpeech) {
      emit(
        state.copyWith(
          partnerSpeechState: DialoguePartnerSpeechState.textOnlyFallback,
        ),
      );
      _onPartnerSpeechFinished(turnId, emit);
      return;
    }
    emit(
      state.copyWith(partnerSpeechState: DialoguePartnerSpeechState.speaking),
    );
    try {
      await _speechService.speak(text: turn.targetText, locale: 'en-US');
      if (!isClosed) {
        add(PronunciationDialogueSessionEvent.partnerSpeechCompleted(turnId));
      }
    } catch (_) {
      if (!isClosed) {
        add(PronunciationDialogueSessionEvent.partnerSpeechFailed(turnId));
      }
    }
  }

  void _onPartnerSpeechFinished(
    String turnId,
    Emitter<PronunciationDialogueSessionState> emit,
  ) {
    final detail = state.detail;
    if (detail == null || state.currentPartnerTurnId != turnId) {
      return;
    }
    final partnerSpeechState =
        state.partnerSpeechState == DialoguePartnerSpeechState.textOnlyFallback
        ? DialoguePartnerSpeechState.textOnlyFallback
        : DialoguePartnerSpeechState.idle;
    _revealFromIndex(
      detail: detail,
      startIndex: _indexOf(detail, turnId) + 1,
      emit: emit,
      partnerSpeechState: partnerSpeechState,
    );
  }

  void _activateLearner(
    String turnId,
    Emitter<PronunciationDialogueSessionState> emit,
  ) {
    final detail = state.detail;
    final turn = detail?.turnById(turnId);
    if (detail == null || turn == null || !turn.isLearnerTurn) {
      return;
    }
    emit(
      state.copyWith(
        phase: DialogueSessionPhase.waitingForLearner,
        activeLearnerTurnId: turnId,
        currentPartnerTurnId: null,
        currentConversationIndex: _indexOf(detail, turnId),
        visibleTurnIds: _appendVisible(state.visibleTurnIds, turnId),
      ),
    );
  }

  void _mirrorPracticePhase(
    DialogueSessionPhase phase,
    Emitter<PronunciationDialogueSessionState> emit,
  ) {
    if (state.activeLearnerTurnId == null) {
      return;
    }
    emit(state.copyWith(phase: phase, sessionError: null));
  }

  void _onAssessmentSucceeded(
    AssessmentResult assessment,
    Emitter<PronunciationDialogueSessionState> emit,
  ) {
    final activeTurnId = state.activeLearnerTurnId;
    if (activeTurnId == null) {
      return;
    }
    final belongsToHistoricalTurn = state.attemptIdByLearnerTurn.entries.any(
      (entry) =>
          entry.key != activeTurnId && entry.value == assessment.attemptId,
    );
    if (belongsToHistoricalTurn) {
      return;
    }
    final summary = dialogueSummaryFromAssessment(assessment);
    final attempts = Map<String, String>.of(state.attemptIdByLearnerTurn);
    attempts[activeTurnId] = assessment.attemptId;
    final summaries = Map<String, DialogueTurnAssessmentSummary>.of(
      state.assessmentSummaryByLearnerTurn,
    )..[activeTurnId] = summary;
    emit(
      state.copyWith(
        phase: summary.advancesDialogue
            ? DialogueSessionPhase.quickFeedback
            : DialogueSessionPhase.waitingForLearner,
        latestAssessment: assessment,
        attemptIdByLearnerTurn: attempts,
        assessmentSummaryByLearnerTurn: summaries,
        dialogueProgress:
            assessment.practiceContext?.progressPercent ??
            state.dialogueProgress,
        sessionError: null,
      ),
    );
  }

  void _onAssessmentFailed(
    AppFailure error,
    Emitter<PronunciationDialogueSessionState> emit,
  ) {
    emit(
      state.copyWith(
        phase: DialogueSessionPhase.quickFeedback,
        sessionError: error,
      ),
    );
  }

  void _onRetryCurrentTurn(Emitter<PronunciationDialogueSessionState> emit) {
    final activeTurnId = state.activeLearnerTurnId;
    if (activeTurnId == null) {
      return;
    }
    final attempts = Map<String, String>.of(state.attemptIdByLearnerTurn)
      ..remove(activeTurnId);
    final summaries = Map<String, DialogueTurnAssessmentSummary>.of(
      state.assessmentSummaryByLearnerTurn,
    )..remove(activeTurnId);
    emit(
      state.copyWith(
        phase: DialogueSessionPhase.waitingForLearner,
        latestAssessment: null,
        attemptIdByLearnerTurn: attempts,
        assessmentSummaryByLearnerTurn: summaries,
        sessionError: null,
      ),
    );
  }

  Future<void> _onContinueRequested(
    Emitter<PronunciationDialogueSessionState> emit,
  ) async {
    if (!state.canContinue) {
      return;
    }
    final detail = state.detail;
    final activeTurnId = state.activeLearnerTurnId;
    if (detail == null || activeTurnId == null) {
      return;
    }
    emit(state.copyWith(phase: DialogueSessionPhase.advancing));
    final nextIndex = _indexOf(detail, activeTurnId) + 1;
    _revealFromIndex(
      detail: detail,
      startIndex: nextIndex,
      emit: emit,
      clearLatestAssessment: false,
    );
  }

  void _revealFromIndex({
    required PronunciationDialogueDetail detail,
    required int startIndex,
    required Emitter<PronunciationDialogueSessionState> emit,
    DialoguePartnerSpeechState partnerSpeechState =
        DialoguePartnerSpeechState.idle,
    bool clearLatestAssessment = true,
  }) {
    if (startIndex >= detail.turns.length) {
      emit(
        state.copyWith(
          phase: DialogueSessionPhase.completed,
          currentConversationIndex: detail.turns.isEmpty
              ? 0
              : detail.turns.length - 1,
          currentPartnerTurnId: null,
          activeLearnerTurnId: null,
          partnerSpeechState: DialoguePartnerSpeechState.idle,
          completionSummary: detail.completionSummary,
        ),
      );
      return;
    }

    final turn = detail.turns[startIndex];
    if (turn.isLearnerTurn) {
      emit(
        state.copyWith(
          phase: DialogueSessionPhase.waitingForLearner,
          currentConversationIndex: startIndex,
          activeLearnerTurnId: turn.id,
          currentPartnerTurnId: null,
          visibleTurnIds: _appendVisible(state.visibleTurnIds, turn.id),
          partnerSpeechState: partnerSpeechState,
          latestAssessment: clearLatestAssessment
              ? null
              : state.latestAssessment,
          sessionError: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        phase: DialogueSessionPhase.presentingPartner,
        currentConversationIndex: startIndex,
        activeLearnerTurnId: null,
        currentPartnerTurnId: turn.id,
        visibleTurnIds: _appendVisible(state.visibleTurnIds, turn.id),
        partnerSpeechState: partnerSpeechState,
        latestAssessment: clearLatestAssessment ? null : state.latestAssessment,
        sessionError: null,
      ),
    );
  }

  int _indexOf(PronunciationDialogueDetail detail, String turnId) {
    final index = detail.turns.indexWhere((turn) => turn.id == turnId);
    return index < 0 ? 0 : index;
  }

  List<String> _appendVisible(List<String> visibleTurnIds, String turnId) {
    if (visibleTurnIds.contains(turnId)) {
      return visibleTurnIds;
    }
    return <String>[...visibleTurnIds, turnId];
  }

  @override
  Future<void> close() async {
    await _speechService.stop();
    return super.close();
  }
}
