import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';

sealed class PronunciationDetailState {
  const PronunciationDetailState();
}

final class PronunciationDetailInitial extends PronunciationDetailState {
  const PronunciationDetailInitial();
}

final class PronunciationDetailLoading extends PronunciationDetailState {
  const PronunciationDetailLoading();
}

final class PronunciationDetailLoaded extends PronunciationDetailState {
  const PronunciationDetailLoaded(this.detail);

  final PronunciationAttemptDetail detail;
}

final class PronunciationDetailNotFound extends PronunciationDetailState {
  const PronunciationDetailNotFound();
}

final class PronunciationDetailFailure extends PronunciationDetailState {
  const PronunciationDetailFailure(this.failure);

  final AppFailure failure;
}
