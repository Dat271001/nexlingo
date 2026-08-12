import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';

part 'pronunciation_detail_state.freezed.dart';

@freezed
sealed class PronunciationDetailState with _$PronunciationDetailState {
  const factory PronunciationDetailState.initial() = PronunciationDetailInitial;

  const factory PronunciationDetailState.loading() = PronunciationDetailLoading;

  const factory PronunciationDetailState.loaded(
    PronunciationAttemptDetail detail,
  ) = PronunciationDetailLoaded;

  const factory PronunciationDetailState.notFound() =
      PronunciationDetailNotFound;

  const factory PronunciationDetailState.failure(AppFailure failure) =
      PronunciationDetailFailure;
}
