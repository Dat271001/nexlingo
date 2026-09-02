sealed class IpaPracticeEvent {
  const IpaPracticeEvent();
}

final class IpaPracticeStarted extends IpaPracticeEvent {
  const IpaPracticeStarted({
    required this.phonemeId,
    required this.exampleWordId,
  });

  final int phonemeId;
  final int exampleWordId;
}

final class IpaPracticeRecordPressed extends IpaPracticeEvent {
  const IpaPracticeRecordPressed();
}

final class IpaPracticeStopRecordingPressed extends IpaPracticeEvent {
  const IpaPracticeStopRecordingPressed();
}

final class IpaPracticeCancelRecordingPressed extends IpaPracticeEvent {
  const IpaPracticeCancelRecordingPressed();
}

final class IpaPracticePlayRecordingPressed extends IpaPracticeEvent {
  const IpaPracticePlayRecordingPressed();
}

final class IpaPracticeRecordAgainPressed extends IpaPracticeEvent {
  const IpaPracticeRecordAgainPressed();
}

final class IpaPracticeRecordingDurationChanged extends IpaPracticeEvent {
  const IpaPracticeRecordingDurationChanged(this.duration);

  final Duration duration;
}

final class IpaPracticeAmplitudeChanged extends IpaPracticeEvent {
  const IpaPracticeAmplitudeChanged(this.amplitude);

  final double amplitude;
}

final class IpaPracticeRecordingPlaybackCompleted extends IpaPracticeEvent {
  const IpaPracticeRecordingPlaybackCompleted();
}
