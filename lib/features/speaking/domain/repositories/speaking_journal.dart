import 'package:nexlingo/core/error/result.dart';
import '../entities/speaking_models.dart';

/// Only recovery identity/status, never cached authoritative turns or scores.
final class SpeakingReportReference {
  const SpeakingReportReference(this.sessionId, this.scenarioId, this.status);
  final int sessionId, scenarioId;
  final SpeakingSessionStatus status;
  SpeakingSession get candidate => SpeakingSession(
    id: sessionId,
    scenarioId: scenarioId,
    status: status,
    turns: const [],
  );
}

final class SpeakingJournalEntry {
  const SpeakingJournalEntry({
    required this.scenarioId,
    required this.startKey,
    this.sessionId,
    this.greetingTurnId,
    this.inputKey,
    this.audioPath,
    this.baselineIndex,
    this.studentTurnId,
    this.textPath,
    this.hintKey,
    this.endRequested = false,
    this.pendingEnd = false,
    this.sessionStatus,
  });
  final int scenarioId;
  final String startKey;
  final int? sessionId, greetingTurnId, baselineIndex, studentTurnId;
  final String? inputKey, audioPath, textPath, hintKey;
  final bool endRequested;
  final bool pendingEnd;
  final SpeakingSessionStatus? sessionStatus;
  bool get unresolvedInput => inputKey != null && studentTurnId == null;
  SpeakingJournalEntry acceptedSession(
    int id,
    int? greeting, {
    int? scenarioId,
    SpeakingSessionStatus? status,
  }) => SpeakingJournalEntry(
    scenarioId: scenarioId ?? this.scenarioId,
    startKey: startKey,
    sessionId: id,
    greetingTurnId: greeting,
    inputKey: inputKey,
    audioPath: audioPath,
    baselineIndex: baselineIndex,
    studentTurnId: studentTurnId,
    textPath: textPath,
    hintKey: hintKey,
    endRequested: endRequested,
    pendingEnd: pendingEnd,
    sessionStatus: status ?? sessionStatus,
  );
  SpeakingJournalEntry input(String key, String path, int baseline) =>
      SpeakingJournalEntry(
        scenarioId: scenarioId,
        startKey: startKey,
        sessionId: sessionId,
        greetingTurnId: greetingTurnId,
        inputKey: key,
        audioPath: path,
        baselineIndex: baseline,
        hintKey: hintKey,
        endRequested: endRequested,
        pendingEnd: pendingEnd,
        sessionStatus: sessionStatus,
      );
  SpeakingJournalEntry textInput(String key, String path, int baseline) =>
      SpeakingJournalEntry(
        scenarioId: scenarioId,
        startKey: startKey,
        sessionId: sessionId,
        greetingTurnId: greetingTurnId,
        inputKey: key,
        textPath: path,
        baselineIndex: baseline,
        hintKey: hintKey,
        endRequested: endRequested,
        pendingEnd: pendingEnd,
        sessionStatus: sessionStatus,
      );
  SpeakingJournalEntry actions({
    String? hintKey,
    bool? endRequested,
    bool? pendingEnd,
  }) => SpeakingJournalEntry(
    scenarioId: scenarioId,
    startKey: startKey,
    sessionId: sessionId,
    greetingTurnId: greetingTurnId,
    inputKey: inputKey,
    audioPath: audioPath,
    textPath: textPath,
    baselineIndex: baselineIndex,
    studentTurnId: studentTurnId,
    hintKey: hintKey,
    endRequested: endRequested ?? this.endRequested,
    pendingEnd: pendingEnd ?? this.pendingEnd,
    sessionStatus: sessionStatus,
  );
  SpeakingJournalEntry acceptedInput(int id) => SpeakingJournalEntry(
    scenarioId: scenarioId,
    startKey: startKey,
    sessionId: sessionId,
    greetingTurnId: greetingTurnId,
    inputKey: inputKey,
    baselineIndex: baselineIndex,
    studentTurnId: id,
    hintKey: hintKey,
    endRequested: endRequested,
    pendingEnd: pendingEnd,
    sessionStatus: sessionStatus,
  );
}

abstract interface class SpeakingJournal {
  Future<Result<SpeakingJournalEntry?>> read();
  Future<Result<void>> write(SpeakingJournalEntry entry);
  Future<Result<List<SpeakingReportReference>>> readReports();
  Future<Result<void>> writeReports(List<SpeakingReportReference> reports);
  Future<Result<String>> retainRecording(String originalPath, String inputKey);
  Future<Result<String>> retainText(String text, String inputKey);
  Future<Result<String>> readText(String ownedPath);
  Future<void> releaseRecording(String ownedPath);
  Future<Result<bool>> claimAutoplay(int sessionId, int turnId);
  Future<Result<void>> clear();
}
