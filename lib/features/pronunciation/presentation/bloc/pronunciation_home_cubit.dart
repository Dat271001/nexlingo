import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum PronunciationHomeStatus { initial, loading, ready }

final class PronunciationHomeState {
  const PronunciationHomeState({
    required this.status,
    this.mastery,
    this.masteryFailure,
  });

  final PronunciationHomeStatus status;
  final IpaMasterySummary? mastery;
  final AppFailure? masteryFailure;
}

final class PronunciationHomeCubit extends Cubit<PronunciationHomeState> {
  PronunciationHomeCubit({required PronunciationLearningRepository repository})
    : _repository = repository,
      super(
        const PronunciationHomeState(status: PronunciationHomeStatus.initial),
      );

  final PronunciationLearningRepository _repository;

  Future<void> load() async {
    emit(const PronunciationHomeState(status: PronunciationHomeStatus.loading));
    final result = await _repository.getMastery();
    emit(
      result.fold(
        onSuccess: (mastery) => PronunciationHomeState(
          status: PronunciationHomeStatus.ready,
          mastery: mastery,
        ),
        onFailure: (failure) => PronunciationHomeState(
          status: PronunciationHomeStatus.ready,
          masteryFailure: failure,
        ),
      ),
    );
  }

  Future<void> retryMastery() => load();
}
