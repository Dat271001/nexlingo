import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';

part 'pronunciation_dialogue_session_state.freezed.dart';

enum DialogueSessionPhase {
  loading,
  presentingPartner,
  waitingForLearner,
  recording,
  recorded,
  submitting,
  quickFeedback,
  advancing,
  completed,
  failure,
}

enum DialoguePartnerSpeechState { idle, speaking, textOnlyFallback, failed }

enum DialogueAssessmentDisplayStatus {
  correct,
  nearlyCorrect,
  wrong,
  unassessed,
}

@freezed
abstract class DialogueTurnAssessmentSummary
    with _$DialogueTurnAssessmentSummary {
  const DialogueTurnAssessmentSummary._();

  const factory DialogueTurnAssessmentSummary({
    required String attemptId,
    required DialogueAssessmentDisplayStatus status,
    required String label,
    int? score,
    String? message,
    @Default(false) bool advancesDialogue,
  }) = _DialogueTurnAssessmentSummary;

  bool get isAssessed => advancesDialogue;
}

@freezed
abstract class PronunciationDialogueSessionState
    with _$PronunciationDialogueSessionState {
  const PronunciationDialogueSessionState._();

  const factory PronunciationDialogueSessionState({
    @Default(DialogueSessionPhase.loading) DialogueSessionPhase phase,
    PronunciationDialogueDetail? detail,
    @Default(<String>[]) List<String> visibleTurnIds,
    @Default(0) int currentConversationIndex,
    String? activeLearnerTurnId,
    String? currentPartnerTurnId,
    AssessmentResult? latestAssessment,
    @Default(<String, String>{}) Map<String, String> attemptIdByLearnerTurn,
    @Default(<String, DialogueTurnAssessmentSummary>{})
    Map<String, DialogueTurnAssessmentSummary> assessmentSummaryByLearnerTurn,
    @Default(DialoguePartnerSpeechState.idle)
    DialoguePartnerSpeechState partnerSpeechState,
    double? dialogueProgress,
    PronunciationDialogueCompletionSummary? completionSummary,
    AppFailure? sessionError,
  }) = _PronunciationDialogueSessionState;

  List<PronunciationDialogueTurn> get visibleTurns {
    final detail = this.detail;
    if (detail == null || visibleTurnIds.isEmpty) {
      return const <PronunciationDialogueTurn>[];
    }
    final visibleSet = visibleTurnIds.toSet();
    return detail.turns
        .where((turn) => visibleSet.contains(turn.id))
        .toList(growable: false);
  }

  PronunciationDialogueTurn? get activeLearnerTurn =>
      _turnById(activeLearnerTurnId);

  PronunciationDialogueTurn? get currentPartnerTurn =>
      _turnById(currentPartnerTurnId);

  bool get canContinue {
    final activeTurnId = activeLearnerTurnId;
    if (phase != DialogueSessionPhase.quickFeedback || activeTurnId == null) {
      return false;
    }
    return assessmentSummaryByLearnerTurn[activeTurnId]?.advancesDialogue ??
        false;
  }

  bool get hasTextOnlyPartnerFallback =>
      partnerSpeechState == DialoguePartnerSpeechState.textOnlyFallback;

  PronunciationDialogueTurn? _turnById(String? turnId) {
    final detail = this.detail;
    if (detail == null || turnId == null) {
      return null;
    }
    return detail.turnById(turnId);
  }
}

DialogueTurnAssessmentSummary dialogueSummaryFromAssessment(
  AssessmentResult assessment,
) {
  if (_hasBlockingAssessmentGate(assessment)) {
    return DialogueTurnAssessmentSummary(
      attemptId: assessment.attemptId,
      status: DialogueAssessmentDisplayStatus.unassessed,
      label: 'Chưa thể chấm',
      message: _unassessedMessage(assessment),
    );
  }

  final classification = assessment.classification;
  final isValid =
      classification != null &&
      assessment.score != null &&
      assessment.scoreValid != false;
  if (!isValid) {
    return DialogueTurnAssessmentSummary(
      attemptId: assessment.attemptId,
      status: DialogueAssessmentDisplayStatus.unassessed,
      label: 'Chưa thể chấm',
      message: _unassessedMessage(assessment),
    );
  }
  return switch (classification) {
    PronunciationClassification.correct => DialogueTurnAssessmentSummary(
      attemptId: assessment.attemptId,
      status: DialogueAssessmentDisplayStatus.correct,
      label: 'Tốt',
      score: assessment.score,
      message: 'Câu trả lời rõ ràng. Bạn có thể tiếp tục hội thoại.',
      advancesDialogue: true,
    ),
    PronunciationClassification.nearlyCorrect => DialogueTurnAssessmentSummary(
      attemptId: assessment.attemptId,
      status: DialogueAssessmentDisplayStatus.nearlyCorrect,
      label: 'Cần cải thiện',
      score: assessment.score,
      message: 'Phát âm gần đúng. Xem chi tiết hoặc luyện lại nếu muốn.',
      advancesDialogue: true,
    ),
    PronunciationClassification.wrong => DialogueTurnAssessmentSummary(
      attemptId: assessment.attemptId,
      status: DialogueAssessmentDisplayStatus.wrong,
      label: 'Thử lại',
      score: assessment.score,
      message: 'Câu này cần luyện thêm trước khi dùng trong hội thoại.',
      advancesDialogue: true,
    ),
  };
}

bool _hasBlockingAssessmentGate(AssessmentResult assessment) {
  final scoreStatus = assessment.scoreStatus;
  if (scoreStatus == PronunciationScoreStatus.rejectedContentMismatch ||
      scoreStatus == PronunciationScoreStatus.unavailableContentUnverifiable) {
    return true;
  }

  final contentStatus = assessment.contentMatch?.status;
  if (contentStatus == ContentMatchStatus.mismatched ||
      contentStatus == ContentMatchStatus.unverifiable) {
    return true;
  }

  final audioStatus = assessment.audioQuality?.status;
  return audioStatus != null && audioStatus != AudioQualityStatus.validSpeech;
}

DialogueTurnAssessmentSummary? dialogueSummaryFromCompletedTurn(
  PronunciationDialogueTurn turn,
) {
  final attemptId = turn.bestAttemptId ?? turn.lastAttemptId;
  final classification = turn.bestClassification;
  if (!turn.isLearnerTurn || !turn.isCompleted || attemptId == null) {
    return null;
  }
  final parsed = classification == null
      ? null
      : _tryParseClassification(classification);
  if (parsed == null) {
    return DialogueTurnAssessmentSummary(
      attemptId: attemptId,
      status: DialogueAssessmentDisplayStatus.unassessed,
      label: 'Chưa thể chấm',
      score: turn.bestScore,
      message: 'Lượt này đã có kết quả cũ nhưng thiếu phân loại chi tiết.',
    );
  }
  return switch (parsed) {
    PronunciationClassification.correct => DialogueTurnAssessmentSummary(
      attemptId: attemptId,
      status: DialogueAssessmentDisplayStatus.correct,
      label: 'Tốt',
      score: turn.bestScore,
      advancesDialogue: true,
    ),
    PronunciationClassification.nearlyCorrect => DialogueTurnAssessmentSummary(
      attemptId: attemptId,
      status: DialogueAssessmentDisplayStatus.nearlyCorrect,
      label: 'Cần cải thiện',
      score: turn.bestScore,
      advancesDialogue: true,
    ),
    PronunciationClassification.wrong => DialogueTurnAssessmentSummary(
      attemptId: attemptId,
      status: DialogueAssessmentDisplayStatus.wrong,
      label: 'Thử lại',
      score: turn.bestScore,
      advancesDialogue: true,
    ),
  };
}

PronunciationClassification? _tryParseClassification(String value) {
  try {
    return PronunciationClassification.fromString(value);
  } catch (_) {
    return null;
  }
}

String _unassessedMessage(AssessmentResult assessment) {
  final contentStatus = assessment.contentMatch?.status.toApiString();
  final audioStatus = assessment.audioQuality?.status.toApiString();
  if (contentStatus == 'MISMATCHED' ||
      contentStatus == 'UNVERIFIABLE' ||
      contentStatus == 'CONTENT_MISMATCH') {
    return 'Nội dung ghi âm chưa khớp với câu cần luyện. Hãy nghe lại câu gợi ý và thử lại.';
  }
  if (audioStatus == 'NO_SPEECH_DETECTED' ||
      audioStatus == 'LOW_VOLUME' ||
      audioStatus == 'INSUFFICIENT_SPEECH') {
    return 'Không thu được giọng nói rõ ràng. Hãy kiểm tra micro và thử lại.';
  }
  return 'Chưa thể chấm lượt nói này. Hãy thử ghi âm lại.';
}
