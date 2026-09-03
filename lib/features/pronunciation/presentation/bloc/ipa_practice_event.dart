sealed class IpaPracticeEvent {
  const IpaPracticeEvent();
}

sealed class IpaPracticeSequencedEvent extends IpaPracticeEvent {
  const IpaPracticeSequencedEvent();
}

final class IpaPracticeStarted extends IpaPracticeSequencedEvent {
  const IpaPracticeStarted({
    required this.phonemeId,
    required this.exampleWordId,
  });

  final int phonemeId;
  final int exampleWordId;
}

final class IpaPracticeRecordPressed extends IpaPracticeSequencedEvent {
  const IpaPracticeRecordPressed();
}

final class IpaPracticeStopRecordingPressed extends IpaPracticeSequencedEvent {
  const IpaPracticeStopRecordingPressed();
}

final class IpaPracticeCancelRecordingPressed
    extends IpaPracticeSequencedEvent {
  const IpaPracticeCancelRecordingPressed();
}

final class IpaPracticePlayRecordingPressed extends IpaPracticeSequencedEvent {
  const IpaPracticePlayRecordingPressed();
}

final class IpaPracticeRecordAgainPressed extends IpaPracticeSequencedEvent {
  const IpaPracticeRecordAgainPressed();
}

final class IpaPracticeSubmitPressed extends IpaPracticeEvent {
  const IpaPracticeSubmitPressed();
}

final class IpaPracticeTryAgainPressed extends IpaPracticeSequencedEvent {
  const IpaPracticeTryAgainPressed();
}

final class IpaPracticeDonePressed extends IpaPracticeSequencedEvent {
  const IpaPracticeDonePressed();
}

final class IpaPracticeRecordingDurationChanged
    extends IpaPracticeSequencedEvent {
  const IpaPracticeRecordingDurationChanged(this.duration);

  final Duration duration;
}

final class IpaPracticeAmplitudeChanged extends IpaPracticeSequencedEvent {
  const IpaPracticeAmplitudeChanged(this.amplitude);

  final double amplitude;
}

final class IpaPracticeRecordingPlaybackCompleted
    extends IpaPracticeSequencedEvent {
  const IpaPracticeRecordingPlaybackCompleted();
}
