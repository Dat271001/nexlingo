import 'package:freezed_annotation/freezed_annotation.dart';

part 'pronunciation_history_event.freezed.dart';

@freezed
sealed class PronunciationHistoryEvent with _$PronunciationHistoryEvent {
  const factory PronunciationHistoryEvent.requested() =
      PronunciationHistoryRequested;

  const factory PronunciationHistoryEvent.refreshed() =
      PronunciationHistoryRefreshed;

  const factory PronunciationHistoryEvent.nextPageRequested() =
      PronunciationHistoryNextPageRequested;
}
