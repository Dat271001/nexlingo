import 'speaking_models.dart';

sealed class SpeakingEvent {
  const SpeakingEvent();
}

final class SpeakingSessionEvent extends SpeakingEvent {
  const SpeakingSessionEvent(this.sessionId, this.status);
  final int sessionId;
  final SpeakingSessionStatus status;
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
  const SpeakingDoneEvent(this.sessionId, this.turnId);
  final int sessionId, turnId;
}

final class SpeakingErrorEvent extends SpeakingEvent {
  const SpeakingErrorEvent(this.sessionId, this.turnId, this.errorCode);
  final int sessionId, turnId;
  final String errorCode;
}

// Full snapshots replace even shorter text after a processing retry.
List<SpeakingTurn> upsertSpeakingTurns(
  List<SpeakingTurn> current,
  Iterable<SpeakingTurn> incoming,
) {
  final byId = {for (final t in current) t.id: t};
  for (final t in incoming) {
    byId[t.id] = t;
  }
  final sorted = byId.values.toList()
    ..sort((a, b) {
      final index = a.turnIndex.compareTo(b.turnIndex);
      return index != 0 ? index : a.id.compareTo(b.id);
    });
  return List.unmodifiable(sorted);
}
