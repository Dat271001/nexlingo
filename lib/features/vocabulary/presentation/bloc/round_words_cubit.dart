import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import '../../domain/entities/word_round.dart';
import '../../domain/repositories/minigame_repository.dart';

final class RoundWordsState {
  const RoundWordsState({
    this.data,
    this.loading = false,
    this.submitting = false,
    this.failure,
    this.missing = const {},
    this.submitted = 0,
    this.blocked = false,
  });
  final RoundWordList? data;
  final bool loading, submitting, blocked;
  final AppFailure? failure;
  final Set<int> missing;
  final int submitted;
  bool get canPlay => !blocked && (data?.assignment?.available ?? true);
  bool get canSubmit =>
      canPlay &&
      !loading &&
      !submitting &&
      data?.assignment?.canSubmit == true &&
      data?.assignment?.submissionStatus != 'GRADED';
}

final class RoundWordsCubit extends Cubit<RoundWordsState> {
  RoundWordsCubit(
    this.repository, {
    this.topicId,
    this.courseId,
    this.assignmentId,
  }) : super(const RoundWordsState());
  final MinigameRepository repository;
  final int? topicId, courseId, assignmentId;
  Future<void>? _read;
  Future<void> load() => isClosed || state.submitting
      ? Future.value()
      : _read ??= _load().whenComplete(() => _read = null);
  Future<void> _load({AppFailure? notice, Set<int> missing = const {}}) async {
    emit(
      RoundWordsState(
        data: state.data,
        loading: true,
        submitted: state.submitted,
        blocked: state.blocked,
        missing: missing,
        failure: notice,
      ),
    );
    final result = assignmentId != null
        ? await repository.assignmentWords(courseId!, assignmentId!)
        : await repository.words(topicId!);
    if (isClosed) return;
    final failure = notice ?? result.failureOrNull;
    final code = failure?.cause is RoundFailureDetails
        ? (failure!.cause! as RoundFailureDetails).code
        : null;
    emit(
      RoundWordsState(
        data: result.dataOrNull ?? state.data,
        failure: failure,
        submitted: state.submitted,
        missing: missing,
        blocked:
            {9005, 9007, 9008, 9013, 9015, 4001}.contains(code) ||
            (result.isFailure && state.blocked),
      ),
    );
  }

  Future<void> submit() async {
    if (isClosed ||
        !state.canSubmit ||
        courseId == null ||
        assignmentId == null) {
      return;
    }
    emit(
      RoundWordsState(
        data: state.data,
        submitting: true,
        submitted: state.submitted,
      ),
    );
    final result = await repository.submitAssignment(courseId!, assignmentId!);
    if (isClosed) return;
    if (result.isSuccess) {
      emit(RoundWordsState(data: state.data, submitted: state.submitted + 1));
      await load();
      return;
    }
    final failure = result.failureOrNull!;
    final details = failure.cause is RoundFailureDetails
        ? failure.cause! as RoundFailureDetails
        : null;
    if ({9014, 9015, 4001}.contains(details?.code)) {
      await (_read = _load(
        notice: failure,
        missing: details?.missingVocabularyIds.toSet() ?? {},
      ).whenComplete(() => _read = null));
    } else {
      emit(
        RoundWordsState(
          data: state.data,
          failure: failure,
          submitted: state.submitted,
          blocked: {9005, 9007, 9008, 9013}.contains(details?.code),
        ),
      );
    }
  }
}
