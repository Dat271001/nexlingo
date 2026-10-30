import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';

import '../domain/skill_exercise.dart';
import '../domain/skill_exercise_repository.dart';

final class ExerciseState {
  const ExerciseState({
    this.draft,
    this.result,
    this.loading = false,
    this.sending = false,
    this.linking = false,
    this.linked = false,
    this.invalidated = false,
    this.failure,
    this.storageFailure,
    this.index = 0,
  });
  final ExerciseDraft? draft;
  final ExerciseResult? result;
  final bool loading, sending, linking, linked, invalidated;
  final AppFailure? failure, storageFailure;
  final int index;
  bool get assignmentAttemptRejected =>
      result != null &&
      failure?.cause is ExerciseFailure &&
      (failure!.cause! as ExerciseFailure).code == 4001;
  bool get editable =>
      draft != null &&
      draft!.frozen == null &&
      result == null &&
      !invalidated &&
      !loading;
  List<int> get unanswered => [
    if (draft case final d?)
      for (var i = 0; i < d.attempt.items.length; i++)
        if (!(d.answers[d.attempt.items[i].id]?.complete(
              d.attempt.items[i],
              d.attempt.skill,
            ) ??
            false))
          i,
  ];
  bool get canSubmit => editable && unanswered.isEmpty && !sending;
  ExerciseState copyWith({
    ExerciseDraft? draft,
    ExerciseResult? result,
    bool? loading,
    bool? sending,
    bool? linking,
    bool? linked,
    bool? invalidated,
    int? index,
    AppFailure? failure,
    AppFailure? storageFailure,
  }) => ExerciseState(
    draft: draft ?? this.draft,
    result: result ?? this.result,
    loading: loading ?? this.loading,
    sending: sending ?? this.sending,
    linking: linking ?? this.linking,
    linked: linked ?? this.linked,
    invalidated: invalidated ?? this.invalidated,
    index: index ?? this.index,
    failure: failure,
    storageFailure: storageFailure,
  );
}

final class ExerciseCubit extends Cubit<ExerciseState> {
  ExerciseCubit(this.repository, this.store, this.exerciseId, {this.assignment})
    : super(const ExerciseState());
  final SkillExerciseRepository repository;
  final ExerciseDraftStore store;
  int exerciseId;
  final ExerciseAssignment? assignment;
  int _saveVersion = 0;
  bool _newAssignmentAttempt = false;

  Future<void> load() async {
    if (isClosed || state.loading || state.sending || state.result != null) {
      return;
    }
    emit(state.copyWith(loading: true));
    final stored = await store.read(exerciseId);
    if (isClosed) return;
    if (stored.failureOrNull case final f?) {
      emit(state.copyWith(loading: false, storageFailure: f));
      return;
    }
    final draft = stored.dataOrNull;
    if (draft?.frozen != null &&
        assignment != null &&
        draft?.assignment != null &&
        (assignment!.assignmentId != draft!.assignment!.assignmentId ||
            assignment!.courseId != draft.assignment!.courseId)) {
      emit(
        const ExerciseState(
          failure: AppFailure(
            code: AppErrorCode.validation,
            message: 'Another assignment has a pending submission',
            cause: ExerciseFailure(-1),
          ),
        ),
      );
      return;
    }
    if (draft?.frozen != null) {
      // Opening an assignment after a completed practice round must not silently
      // attach the unrelated result; keep recovery bound to its original context.
      emit(ExerciseState(draft: draft));
      // Do not start a new attempt when the previous submit may have succeeded.
      if (draft!.submitted) await _recoverResult();
      return;
    }
    if (assignment != null && !_newAssignmentAttempt) {
      final first = await repository.firstAssignmentResult(
        assignment!,
        exerciseId,
      );
      if (isClosed) return;
      if (first.failureOrNull case final f?) {
        emit(state.copyWith(loading: false, failure: f));
        return;
      }
      if (first.dataOrNull case final result?) {
        emit(ExerciseState(result: result));
        await linkAssignment();
        return;
      }
    }
    final response = await repository.start(exerciseId);
    if (isClosed) return;
    if (response.failureOrNull case final f?) {
      await _fail(f);
      return;
    }
    final attempt = response.dataOrNull!;
    if (attempt.exerciseId != exerciseId) {
      emit(
        const ExerciseState(
          failure: AppFailure(
            code: AppErrorCode.parsing,
            message: 'Exercise identity mismatch',
          ),
        ),
      );
      return;
    }
    final same = draft != null && draft.attempt.sameContentAs(attempt);
    final next = ExerciseDraft(
      attempt: attempt,
      answers: same ? draft.answers : const {},
      listenCount: same ? draft.listenCount : 0,
      assignment: assignment ?? (same ? draft.assignment : null),
    );
    emit(ExerciseState(draft: next));
    await _persist(next);
  }

  void select(int index) {
    if (isClosed ||
        state.draft == null ||
        index < 0 ||
        index >= state.draft!.attempt.items.length) {
      return;
    }
    emit(state.copyWith(index: index, storageFailure: state.storageFailure));
  }

  void answer(int itemId, ExerciseAnswer answer) {
    if (!state.editable ||
        !state.draft!.attempt.items.any((i) => i.id == itemId)) {
      return;
    }
    final old = state.draft!;
    final next = ExerciseDraft(
      attempt: old.attempt,
      answers: {...old.answers, itemId: answer},
      listenCount: old.listenCount,
      assignment: old.assignment,
    );
    emit(state.copyWith(draft: next));
    unawaited(_persist(next));
  }

  Future<bool> recordListen() async {
    if (!state.editable ||
        state.draft!.attempt.skill != ExerciseSkill.listening) {
      return false;
    }
    final old = state.draft!;
    // The API cannot represent more than 100; never under-report additional starts.
    if (old.listenCount >= 100) return false;
    final next = ExerciseDraft(
      attempt: old.attempt,
      answers: old.answers,
      listenCount: old.listenCount + 1,
      assignment: old.assignment,
    );
    emit(state.copyWith(draft: next));
    await _persist(next);
    return !isClosed && state.editable;
  }

  Future<bool> _persist(ExerciseDraft draft) async {
    final version = ++_saveVersion;
    final result = await store.write(draft);
    if (!isClosed && version == _saveVersion && result.isFailure) {
      emit(state.copyWith(storageFailure: result.failureOrNull));
    }
    return result.isSuccess;
  }

  Future<void> submit() async {
    if (isClosed ||
        state.sending ||
        state.invalidated ||
        state.result != null ||
        state.draft == null) {
      return;
    }
    var draft = state.draft!;
    if (draft.frozen == null) {
      if (!state.canSubmit) return;
      final frozen = ExerciseSubmission(
        draft.attempt.id,
        {
          for (final item in draft.attempt.items)
            item.id: draft.answers[item.id]!.encode(item),
        },
        listenCount: draft.attempt.skill == ExerciseSkill.listening
            ? draft.listenCount
            : null,
      );
      draft = ExerciseDraft(
        attempt: draft.attempt,
        answers: draft.answers,
        listenCount: draft.listenCount,
        frozen: frozen,
        assignment: draft.assignment,
      );
    }
    emit(state.copyWith(draft: draft, sending: true));
    if (!await _persist(draft)) {
      if (!isClosed) {
        emit(
          state.copyWith(sending: false, storageFailure: state.storageFailure),
        );
      }
      return;
    }
    if (isClosed) return;
    final response = await repository.submit(draft.frozen!);
    if (isClosed) return;
    if (response.failureOrNull case final f?) {
      await _fail(f);
      return;
    }
    await _completed(response.dataOrNull!);
  }

  Future<void> _recoverResult() async {
    emit(state.copyWith(loading: true));
    final response = await repository.result(state.draft!.attempt.id);
    if (isClosed) return;
    if (response.failureOrNull case final f?) {
      // A saved confirmed result is never replaced with a fresh attempt on failure.
      emit(state.copyWith(loading: false, failure: f));
      return;
    }
    await _completed(response.dataOrNull!);
  }

  Future<void> retry() => state.draft?.submitted == true
      ? _recoverResult()
      : state.draft?.frozen != null
      ? submit()
      : load();
  Future<void> _completed(ExerciseResult result) async {
    final old = state.draft!;
    final done = ExerciseDraft(
      attempt: old.attempt,
      answers: old.answers,
      listenCount: old.listenCount,
      frozen: old.frozen,
      submitted: true,
      assignment: old.assignment,
    );
    await _persist(done);
    if (isClosed) return;
    emit(
      state.copyWith(
        draft: done,
        result: result,
        loading: false,
        sending: false,
      ),
    );
    if (done.assignment != null) {
      await linkAssignment();
    } else {
      await store.remove(exerciseId);
    }
  }

  Future<void> linkAssignment() async {
    final a = state.draft?.assignment ?? assignment;
    var result = state.result;
    if (a == null ||
        result == null ||
        state.linking ||
        state.linked ||
        isClosed) {
      return;
    }
    emit(state.copyWith(linking: true));
    // Reconcile first: a prior link request may have succeeded without a response.
    final status = await repository.assignmentSubmitted(a);
    if (isClosed) return;
    if (status.failureOrNull case final f?) {
      emit(state.copyWith(linking: false, failure: f));
      return;
    }
    if (status.dataOrNull != true) {
      if (!_newAssignmentAttempt) {
        final first = await repository.firstAssignmentResult(a, exerciseId);
        if (isClosed) return;
        if (first.failureOrNull case final f?) {
          emit(state.copyWith(linking: false, failure: f));
          return;
        }
        result = first.dataOrNull ?? result;
        emit(state.copyWith(result: result, linking: true));
      }
      final linked = await repository.linkAssignment(a, result.attemptId);
      if (isClosed) return;
      if (linked.failureOrNull case final f?) {
        emit(state.copyWith(linking: false, failure: f));
        return;
      }
    }
    emit(state.copyWith(linking: false, linked: true));
    await store.remove(exerciseId);
  }

  Future<void> _fail(AppFailure failure) async {
    final details = failure.cause;
    final invalid = details is ExerciseFailure && details.invalidatesAttempt;
    if (invalid) await store.remove(exerciseId);
    ExerciseDraft? editable;
    if (details is ExerciseFailure &&
        details.code == 4001 &&
        state.draft != null) {
      final old = state.draft!;
      editable = ExerciseDraft(
        attempt: old.attempt,
        answers: old.answers,
        listenCount: old.listenCount,
        assignment: old.assignment,
      );
      await _persist(editable);
    }
    if (!isClosed) {
      emit(
        state.copyWith(
          loading: false,
          sending: false,
          failure: failure,
          invalidated: invalid,
          draft: editable,
          storageFailure: state.storageFailure,
        ),
      );
    }
  }

  Future<void> restart() async {
    if (state.loading ||
        state.sending ||
        state.linking ||
        (!state.invalidated && state.result == null) ||
        (state.result != null &&
            (state.draft?.assignment ?? assignment) != null &&
            !state.linked &&
            !(state.failure?.cause is ExerciseFailure &&
                (state.failure!.cause! as ExerciseFailure).code == 4001))) {
      return;
    }
    final removed = await store.remove(exerciseId);
    if (isClosed) return;
    if (removed.isFailure) {
      emit(state.copyWith(storageFailure: removed.failureOrNull));
      return;
    }
    final details = state.failure?.cause;
    if (assignment == null &&
        state.invalidated &&
        details is ExerciseFailure &&
        (details.code == 9205 || details.code == 9208)) {
      emit(state.copyWith(loading: true, failure: state.failure));
      final current = await repository.currentExerciseId(exerciseId);
      if (isClosed) return;
      if (current.failureOrNull case final f?) {
        emit(state.copyWith(loading: false, failure: f));
        return;
      }
      exerciseId = current.dataOrNull!;
    }
    _newAssignmentAttempt = assignment != null;
    emit(const ExerciseState());
    await load();
  }
}
