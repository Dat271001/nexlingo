import 'package:freezed_annotation/freezed_annotation.dart';

part 'pronunciation_detail_event.freezed.dart';

@freezed
sealed class PronunciationDetailEvent with _$PronunciationDetailEvent {
  const factory PronunciationDetailEvent.requested(String attemptId) =
      PronunciationDetailRequested;
}
