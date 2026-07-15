import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';

sealed class PronunciationHistoryState {
  const PronunciationHistoryState();
}

final class PronunciationHistoryInitial extends PronunciationHistoryState {
  const PronunciationHistoryInitial();
}

final class PronunciationHistoryLoading extends PronunciationHistoryState {
  const PronunciationHistoryLoading();
}

final class PronunciationHistoryLoaded extends PronunciationHistoryState {
  const PronunciationHistoryLoaded({required this.page});

  final PronunciationAttemptPage page;
}

final class PronunciationHistoryEmpty extends PronunciationHistoryState {
  const PronunciationHistoryEmpty();
}

final class PronunciationHistoryFailure extends PronunciationHistoryState {
  const PronunciationHistoryFailure(this.failure);

  final AppFailure failure;
}
