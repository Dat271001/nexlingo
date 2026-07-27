import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';

part 'pronunciation_history_state.freezed.dart';

@freezed
sealed class PronunciationHistoryState with _$PronunciationHistoryState {
  const factory PronunciationHistoryState.initial() =
      PronunciationHistoryInitial;

  const factory PronunciationHistoryState.loading() =
      PronunciationHistoryLoading;

  const factory PronunciationHistoryState.loaded({
    required PronunciationAttemptPage page,
  }) = PronunciationHistoryLoaded;

  const factory PronunciationHistoryState.empty() = PronunciationHistoryEmpty;

  const factory PronunciationHistoryState.failure(AppFailure failure) =
      PronunciationHistoryFailure;
}
