import 'package:nexlingo/core/error/result.dart';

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
  });
  final int scenarioId;
  final String startKey;
  final int? sessionId, greetingTurnId, baselineIndex, studentTurnId;
  final String? inputKey, audioPath, textPath, hintKey;
  final bool endRequested;
  bool get unresolvedInput => inputKey != null && studentTurnId == null;
  SpeakingJournalEntry acceptedSession(int id, int? greeting) =>
      SpeakingJournalEntry(
        scenarioId: scenarioId,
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
      );
  SpeakingJournalEntry actions({String? hintKey, bool? endRequested}) =>
      SpeakingJournalEntry(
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
  );
}

abstract interface class SpeakingJournal {
  Future<Result<SpeakingJournalEntry?>> read();
  Future<Result<void>> write(SpeakingJournalEntry entry);
  Future<Result<String>> retainRecording(String originalPath, String inputKey);
  Future<Result<String>> retainText(String text, String inputKey);
  Future<Result<String>> readText(String ownedPath);
  Future<void> releaseRecording(String ownedPath);
  Future<Result<bool>> claimAutoplay(int sessionId, int turnId);
  Future<Result<void>> clear();
}
