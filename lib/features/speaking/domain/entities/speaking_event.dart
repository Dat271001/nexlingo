import 'speaking_models.dart';

sealed class SpeakingEvent {
  const SpeakingEvent();
}

// Transport activity only; never changes conversation or backend state.
final class SpeakingHeartbeatEvent extends SpeakingEvent {
  const SpeakingHeartbeatEvent();
}

final class SpeakingSessionEvent extends SpeakingEvent {
  const SpeakingSessionEvent(
    this.sessionId,
    this.status, {
    this.studentTurnLimit,
    this.turnLimitIncluded = false,
  });
  final int sessionId;
  final SpeakingSessionStatus status;
  final int? studentTurnLimit;
  final bool turnLimitIncluded;
}

final class SpeakingTurnEvent extends SpeakingEvent {
  const SpeakingTurnEvent(this.turn, {this.textFinal = false});
  final SpeakingTurn turn;
  final bool textFinal;
}

final class SpeakingAudioEvent extends SpeakingEvent {
  const SpeakingAudioEvent(this.turnId, this.audioUrl);
  final int turnId;
  final String audioUrl;
}

final class SpeakingDoneEvent extends SpeakingEvent {
  const SpeakingDoneEvent(this.sessionId, [this.turnId]);
  final int sessionId;
  final int? turnId;
}

final class SpeakingErrorEvent extends SpeakingEvent {
  const SpeakingErrorEvent(this.sessionId, [this.turnId, this.errorCode]);
  final int sessionId;
  final int? turnId;
  final String? errorCode;
}

// Full snapshots replace even shorter text after a processing retry.
List<SpeakingTurn> upsertSpeakingTurns(
  List<SpeakingTurn> current,
  Iterable<SpeakingTurn> incoming, {
  Set<int> finalizedIds = const {},
  bool fromStream = false,
}) {
  final byId = {for (final t in current) t.id: t};
  var changed = false;
  for (final t in incoming) {
    final previous = byId[t.id];
    if (previous == t) continue;
    if (fromStream &&
        previous != null &&
        t.status == SpeakingTurnStatus.pending &&
        (previous.status == SpeakingTurnStatus.completed ||
            previous.skipped ||
            finalizedIds.contains(t.id))) {
      if (t.speaker == SpeakingRole.student &&
          previous.speaker == t.speaker &&
          previous.transcriptText.trim().isEmpty &&
          t.transcriptText.trim().isNotEmpty &&
          !previous.hasNoSpeech &&
          !previous.skipped) {
        byId[t.id] = previous.withTranscript(t.transcriptText);
        changed = true;
      }
      continue;
    }
    final next =
        previous != null &&
            t.speaker == SpeakingRole.student &&
            previous.speaker == t.speaker &&
            t.transcriptText.trim().isEmpty &&
            previous.transcriptText.trim().isNotEmpty &&
            !t.hasNoSpeech &&
            !t.skipped &&
            t.status != SpeakingTurnStatus.failed
        ? t.withTranscript(previous.transcriptText)
        : t;
    if (next != previous) {
      byId[t.id] = next;
      changed = true;
    }
  }
  if (!changed) return current;
  final sorted = byId.values.toList()
    ..sort((a, b) {
      final index = a.turnIndex.compareTo(b.turnIndex);
      return index != 0 ? index : a.id.compareTo(b.id);
    });
  return List.unmodifiable(sorted);
}
