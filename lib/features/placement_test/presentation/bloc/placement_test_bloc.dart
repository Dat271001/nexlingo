import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_coach_reaction.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:uuid/uuid.dart';

sealed class PlacementTestEvent {
  const PlacementTestEvent();
}

final class PlacementTestStarted extends PlacementTestEvent {
  const PlacementTestStarted();
}

final class PlacementTestSkipped extends PlacementTestEvent {
  const PlacementTestSkipped();
}

final class PlacementTestExited extends PlacementTestEvent {
  const PlacementTestExited();
}

final class PlacementAnswerChanged extends PlacementTestEvent {
  const PlacementAnswerChanged(this.answer);

  final String answer;
}

final class PlacementAnswerSubmitted extends PlacementTestEvent {
  const PlacementAnswerSubmitted();
}

final class PlacementRecordingStarted extends PlacementTestEvent {
  const PlacementRecordingStarted();
}

final class PlacementRecordingStopped extends PlacementTestEvent {
  const PlacementRecordingStopped();
}

final class PlacementRecordingCancelled extends PlacementTestEvent {
  const PlacementRecordingCancelled();
}

final class _PlacementRecordingDurationChanged extends PlacementTestEvent {
  const _PlacementRecordingDurationChanged(this.duration);

  final Duration duration;
}

final class PlacementTestRetried extends PlacementTestEvent {
  const PlacementTestRetried();
}

enum PlacementTestStatus {
  initial,
  loading,
  question,
  submitting,
  result,
  skipSucceeded,
  failure,
}

enum PlacementTestAction { start, skip, submit, complete, result }

final class PlacementTestState {
  const PlacementTestState({
    required this.status,
    this.question,
    this.result,
    this.selectedAnswer,
    this.failure,
    this.failedAction,
    this.answerRequiredVisible = false,
    this.recordedAudio,
    this.isRecording = false,
    this.isRecordingTransition = false,
    this.recordingDuration = Duration.zero,
    this.coach = const PlacementCoachReaction(),
  });

  const PlacementTestState.initial()
    : this(status: PlacementTestStatus.initial);

  final PlacementTestStatus status;
  final PlacementQuestion? question;
  final PlacementResult? result;
  final String? selectedAnswer;
  final AppFailure? failure;
  final PlacementTestAction? failedAction;
  final bool answerRequiredVisible;
  final RecordedAudio? recordedAudio;
  final bool isRecording;
  final bool isRecordingTransition;
  final Duration recordingDuration;
  final PlacementCoachReaction coach;

  bool get isBusy =>
      isRecordingTransition ||
      status == PlacementTestStatus.loading ||
      status == PlacementTestStatus.submitting;

  PlacementTestState copyWith({
    PlacementTestStatus? status,
    PlacementQuestion? question,
    PlacementResult? result,
    bool clearResult = false,
    String? selectedAnswer,
    bool clearSelectedAnswer = false,
    AppFailure? failure,
    bool clearFailure = false,
    PlacementTestAction? failedAction,
    bool clearFailedAction = false,
    bool? answerRequiredVisible,
    RecordedAudio? recordedAudio,
    bool clearRecordedAudio = false,
    bool? isRecording,
    bool? isRecordingTransition,
    Duration? recordingDuration,
    PlacementCoachReaction? coach,
  }) {
    return PlacementTestState(
      status: status ?? this.status,
      question: question ?? this.question,
      result: clearResult ? null : result ?? this.result,
      selectedAnswer: clearSelectedAnswer
          ? null
          : selectedAnswer ?? this.selectedAnswer,
      failure: clearFailure ? null : failure ?? this.failure,
      failedAction: clearFailedAction
          ? null
          : failedAction ?? this.failedAction,
      answerRequiredVisible:
          answerRequiredVisible ?? this.answerRequiredVisible,
      recordedAudio: clearRecordedAudio
          ? null
          : recordedAudio ?? this.recordedAudio,
      isRecording: isRecording ?? this.isRecording,
      isRecordingTransition:
          isRecordingTransition ?? this.isRecordingTransition,
      recordingDuration: recordingDuration ?? this.recordingDuration,
      coach: coach ?? this.coach,
    );
  }
}

final class PlacementTestBloc
    extends Bloc<PlacementTestEvent, PlacementTestState> {
  PlacementTestBloc({
    required PlacementTestRepository repository,
    required AudioRecordingRepository recordingRepository,
  }) : _repository = repository,
       _recordingRepository = recordingRepository,
       super(const PlacementTestState.initial()) {
    on<PlacementTestStarted>(_onStarted);
    on<PlacementTestSkipped>(_onSkipped);
    on<PlacementTestExited>(_onExited);
    on<PlacementAnswerChanged>(_onAnswerChanged);
    on<PlacementAnswerSubmitted>(_onSubmitted, transformer: droppable());
    on<PlacementRecordingStarted>(_onRecordingStarted);
    on<PlacementRecordingStopped>(_onRecordingStopped);
    on<PlacementRecordingCancelled>(_onRecordingCancelled);
    on<_PlacementRecordingDurationChanged>(_onRecordingDurationChanged);
    on<PlacementTestRetried>(_onRetried);
  }

  final PlacementTestRepository _repository;
  final AudioRecordingRepository _recordingRepository;
  StreamSubscription<Duration>? _recordingDurationSubscription;
  DateTime? _questionShownAt;
  PlacementAnswerSubmission? _answerAttempt;
  PlacementPronunciationSubmission? _pronunciationAttempt;

  Future<void> _onStarted(
    PlacementTestStarted event,
    Emitter<PlacementTestState> emit,
  ) async {
    if (state.isBusy) return;
    emit(
      state.copyWith(
        status: PlacementTestStatus.loading,
        clearFailure: true,
        clearFailedAction: true,
        answerRequiredVisible: false,
      ),
    );
    final result = await _repository.startPlacementTest();
    await result.fold<Future<void>>(
      onSuccess: (question) async {
        await _emitQuestionOrResult(question, emit);
      },
      onFailure: (failure) async => emit(
        state.copyWith(
          status: PlacementTestStatus.failure,
          failure: failure,
          failedAction: PlacementTestAction.start,
        ),
      ),
    );
  }

  Future<void> _onSkipped(
    PlacementTestSkipped event,
    Emitter<PlacementTestState> emit,
  ) async {
    if (state.isBusy) return;
    emit(
      state.copyWith(
        status: PlacementTestStatus.loading,
        clearFailure: true,
        clearFailedAction: true,
        answerRequiredVisible: false,
      ),
    );
    final result = await _repository.skipPlacementTest();
    result.fold(
      onSuccess: (_) => emit(
        state.copyWith(
          status: PlacementTestStatus.skipSucceeded,
          clearResult: true,
          clearFailure: true,
          clearFailedAction: true,
          clearSelectedAnswer: true,
          clearRecordedAudio: true,
          answerRequiredVisible: false,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: PlacementTestStatus.failure,
          failure: failure,
          failedAction: PlacementTestAction.skip,
        ),
      ),
    );
  }

  void _onAnswerChanged(
    PlacementAnswerChanged event,
    Emitter<PlacementTestState> emit,
  ) {
    if (state.status == PlacementTestStatus.submitting) return;
    if (_answerAttempt?.answer != event.answer.trim()) {
      _answerAttempt = null;
    }
    emit(
      state.copyWith(
        selectedAnswer: event.answer,
        answerRequiredVisible: false,
      ),
    );
  }

  Future<void> _onExited(
    PlacementTestExited event,
    Emitter<PlacementTestState> emit,
  ) async {
    if (state.isBusy) return;
    final previous = state;
    emit(state.copyWith(status: PlacementTestStatus.loading));
    await _disposeRecordingDurationSubscription();
    if (previous.isRecording) {
      await _recordingRepository.cancelRecording();
    } else if (previous.recordedAudio case final audio?) {
      await _recordingRepository.deleteRecording(audio.filePath);
    }
    _questionShownAt = null;
    _clearSubmissionAttempts();
    emit(const PlacementTestState.initial());
  }

  Future<void> _onRecordingStarted(
    PlacementRecordingStarted event,
    Emitter<PlacementTestState> emit,
  ) async {
    final question = state.question;
    if (question == null ||
        question.isCompleted ||
        question.type != PlacementQuestionType.pronunciation ||
        state.isBusy ||
        state.isRecording) {
      return;
    }
    final previousRecording = state.recordedAudio;
    _pronunciationAttempt = null;
    _cancelRecordingDurationSubscription();
    emit(
      state.copyWith(
        clearRecordedAudio: true,
        isRecording: true,
        isRecordingTransition: true,
        recordingDuration: Duration.zero,
        clearFailure: true,
        clearFailedAction: true,
        answerRequiredVisible: false,
      ),
    );
    if (previousRecording != null) {
      await _recordingRepository.deleteRecording(previousRecording.filePath);
    }
    _recordingDurationSubscription = _recordingRepository.recordingDuration
        .listen(
          (duration) => add(_PlacementRecordingDurationChanged(duration)),
        );
    final result = await _recordingRepository.startRecording();
    result.fold(
      onSuccess: (_) => emit(state.copyWith(isRecordingTransition: false)),
      onFailure: (failure) {
        _cancelRecordingDurationSubscription();
        emit(
          state.copyWith(
            isRecording: false,
            isRecordingTransition: false,
            failure: failure,
            recordingDuration: Duration.zero,
          ),
        );
      },
    );
  }

  Future<void> _onRecordingStopped(
    PlacementRecordingStopped event,
    Emitter<PlacementTestState> emit,
  ) async {
    if (!state.isRecording || state.isBusy) return;
    emit(state.copyWith(isRecordingTransition: true));
    _cancelRecordingDurationSubscription();
    final result = await _recordingRepository.stopRecording();
    result.fold(
      onSuccess: (audio) => emit(
        state.copyWith(
          isRecording: false,
          isRecordingTransition: false,
          recordedAudio: audio,
          recordingDuration: audio.duration,
          answerRequiredVisible: false,
          clearFailure: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          isRecording: false,
          isRecordingTransition: false,
          failure: failure,
          recordingDuration: Duration.zero,
        ),
      ),
    );
  }

  Future<void> _onRecordingCancelled(
    PlacementRecordingCancelled event,
    Emitter<PlacementTestState> emit,
  ) async {
    if (state.isBusy) return;
    _pronunciationAttempt = null;
    emit(state.copyWith(isRecordingTransition: true));
    if (state.isRecording) {
      await _recordingRepository.cancelRecording();
    } else {
      final recordedAudio = state.recordedAudio;
      if (recordedAudio != null) {
        await _recordingRepository.deleteRecording(recordedAudio.filePath);
      }
    }
    _cancelRecordingDurationSubscription();
    emit(
      state.copyWith(
        isRecording: false,
        isRecordingTransition: false,
        clearRecordedAudio: true,
        recordingDuration: Duration.zero,
        answerRequiredVisible: false,
        clearFailure: true,
      ),
    );
  }

  void _onRecordingDurationChanged(
    _PlacementRecordingDurationChanged event,
    Emitter<PlacementTestState> emit,
  ) {
    if (!state.isRecording) return;
    emit(state.copyWith(recordingDuration: event.duration));
  }

  Future<void> _onSubmitted(
    PlacementAnswerSubmitted event,
    Emitter<PlacementTestState> emit,
  ) async {
    final question = state.question;
    if (question == null ||
        question.isCompleted ||
        state.isBusy ||
        state.isRecording) {
      return;
    }
    final sessionId = question.sessionId;
    final questionId = question.id;
    if (sessionId == null ||
        sessionId <= 0 ||
        questionId == null ||
        questionId <= 0) {
      return;
    }
    if (question.type == PlacementQuestionType.pronunciation) {
      await _submitPronunciation(question, emit);
      return;
    }
    final answer = state.selectedAnswer?.trim();
    if (answer == null || answer.isEmpty) {
      emit(state.copyWith(answerRequiredVisible: true));
      return;
    }

    // Keep the whole payload, including timing, stable across ambiguous retries.
    final attempt = _answerAttempt ??= PlacementAnswerSubmission(
      submissionId: const Uuid().v4(),
      sessionId: sessionId,
      questionId: questionId,
      answer: answer,
      timeSpentMs: _timeSpentMs(),
    );
    if (attempt.submissionId.isEmpty) return;
    emit(
      state.copyWith(
        status: PlacementTestStatus.submitting,
        clearFailure: true,
        clearFailedAction: true,
        answerRequiredVisible: false,
      ),
    );
    final result = await _repository.submitPlacementAnswer(attempt);
    await result.fold(
      onSuccess: (nextQuestion) async =>
          _emitQuestionOrResult(nextQuestion, emit, fromSubmission: true),
      onFailure: (failure) async => emit(
        state.copyWith(
          status: PlacementTestStatus.question,
          failure: failure,
          failedAction: PlacementTestAction.submit,
        ),
      ),
    );
  }

  Future<void> _submitPronunciation(
    PlacementQuestion question,
    Emitter<PlacementTestState> emit,
  ) async {
    final sessionId = question.sessionId;
    final questionId = question.id;
    if (sessionId == null ||
        sessionId <= 0 ||
        questionId == null ||
        questionId <= 0) {
      return;
    }
    final recordedAudio = state.recordedAudio;
    if (recordedAudio == null) {
      emit(state.copyWith(answerRequiredVisible: true));
      return;
    }
    final word = question.content.word?.trim();
    final wordIndex = question.content.wordIndex ?? 0;
    if (word == null || word.isEmpty) {
      emit(state.copyWith(clearFailure: true));
      emit(
        state.copyWith(
          failure: const AppFailure(
            code: AppErrorCode.parsing,
            message: 'Pronunciation prompt metadata is missing.',
          ),
          failedAction: PlacementTestAction.submit,
        ),
      );
      return;
    }
    final attempt = _pronunciationAttempt ??= PlacementPronunciationSubmission(
      submissionId: const Uuid().v4(),
      sessionId: sessionId,
      questionId: questionId,
      word: word,
      wordIndex: wordIndex,
      audio: recordedAudio,
    );
    if (attempt.submissionId.isEmpty) return;
    emit(
      state.copyWith(
        status: PlacementTestStatus.submitting,
        clearFailure: true,
        clearFailedAction: true,
        answerRequiredVisible: false,
      ),
    );
    final result = await _repository.submitPlacementPronunciationAnswer(
      attempt,
    );
    await result.fold(
      onSuccess: (nextQuestion) async {
        final completed = await _emitQuestionOrResult(
          nextQuestion,
          emit,
          fromSubmission: true,
        );
        if (completed) {
          await _recordingRepository.deleteRecording(recordedAudio.filePath);
        }
      },
      onFailure: (failure) async => emit(
        state.copyWith(
          status: PlacementTestStatus.question,
          failure: failure,
          failedAction: PlacementTestAction.submit,
          recordedAudio: recordedAudio,
        ),
      ),
    );
  }

  Future<void> _onRetried(
    PlacementTestRetried event,
    Emitter<PlacementTestState> emit,
  ) async {
    if (state.isBusy) return;
    switch (state.failedAction) {
      case PlacementTestAction.start:
        add(const PlacementTestStarted());
        return;
      case PlacementTestAction.skip:
        add(const PlacementTestSkipped());
        return;
      case PlacementTestAction.submit:
        add(const PlacementAnswerSubmitted());
        return;
      case PlacementTestAction.complete:
        final question = state.question;
        if (question == null || !question.isCompleted) return;
        final recordedAudio = state.recordedAudio;
        final completed = await _completePlacementTest(question, emit);
        if (completed && recordedAudio != null) {
          await _recordingRepository.deleteRecording(recordedAudio.filePath);
        }
        return;
      case PlacementTestAction.result:
        final question = state.question;
        if (question == null || !question.isCompleted) return;
        await _loadPlacementResult(question, emit);
        return;
      case null:
        add(const PlacementTestStarted());
        return;
    }
  }

  Future<bool> _emitQuestionOrResult(
    PlacementQuestion question,
    Emitter<PlacementTestState> emit, {
    bool fromSubmission = false,
  }) async {
    _clearSubmissionAttempts();
    final coach = fromSubmission
        ? state.coach.afterAnswer(
            question.previousAnswerCorrect,
            explanation: question.previousExplanation,
          )
        : const PlacementCoachReaction();
    if (question.isCompleted && question.result != null) {
      if (fromSubmission) {
        emit(
          state.copyWith(
            status: PlacementTestStatus.result,
            question: question,
            result: question.result,
            coach: coach,
            clearSelectedAnswer: true,
            clearRecordedAudio: true,
            clearFailure: true,
            clearFailedAction: true,
            answerRequiredVisible: false,
          ),
        );
        return true;
      }
      return _loadPlacementResult(question, emit);
    }
    if (question.isCompleted) {
      return _completePlacementTest(question, emit);
    }
    _questionShownAt = DateTime.now();
    emit(
      state.copyWith(
        status: PlacementTestStatus.question,
        question: question,
        coach: coach,
        clearSelectedAnswer: true,
        clearFailure: true,
        clearFailedAction: true,
        answerRequiredVisible: false,
        clearRecordedAudio: true,
        isRecording: false,
        recordingDuration: Duration.zero,
      ),
    );
    return true;
  }

  Future<bool> _loadPlacementResult(
    PlacementQuestion question,
    Emitter<PlacementTestState> emit,
  ) async {
    final result = await _repository.getPlacementResult();
    result.fold(
      onSuccess: (placementResult) => emit(
        state.copyWith(
          status: PlacementTestStatus.result,
          question: question,
          result: placementResult,
          clearSelectedAnswer: true,
          clearFailure: true,
          clearFailedAction: true,
          clearRecordedAudio: true,
          answerRequiredVisible: false,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: PlacementTestStatus.question,
          question: question,
          failure: failure,
          failedAction: PlacementTestAction.result,
        ),
      ),
    );
    return result.isSuccess;
  }

  Future<bool> _completePlacementTest(
    PlacementQuestion question,
    Emitter<PlacementTestState> emit,
  ) async {
    final sessionId = question.sessionId;
    if (sessionId == null || sessionId <= 0) {
      emit(
        state.copyWith(
          status: PlacementTestStatus.question,
          question: question,
          failure: const AppFailure(
            code: AppErrorCode.parsing,
            message: 'Placement completion session identity is missing.',
          ),
          failedAction: PlacementTestAction.complete,
        ),
      );
      return false;
    }
    if (state.status != PlacementTestStatus.submitting) {
      emit(
        state.copyWith(
          status: PlacementTestStatus.submitting,
          clearFailure: true,
          clearFailedAction: true,
        ),
      );
    }
    final result = await _repository.completePlacementTest(sessionId);
    return result.fold<Future<bool>>(
      onSuccess: (_) => _loadPlacementResult(question, emit),
      onFailure: (failure) async {
        emit(
          state.copyWith(
            status: PlacementTestStatus.question,
            question: question,
            failure: failure,
            failedAction: PlacementTestAction.complete,
          ),
        );
        return false;
      },
    );
  }

  int? _timeSpentMs() {
    final startedAt = _questionShownAt;
    if (startedAt == null) return null;
    return DateTime.now().difference(startedAt).inMilliseconds;
  }

  void _clearSubmissionAttempts() {
    _answerAttempt = null;
    _pronunciationAttempt = null;
  }

  @override
  Future<void> close() async {
    await _disposeRecordingDurationSubscription();
    if (state.isRecording) {
      await _recordingRepository.cancelRecording();
    } else {
      final recordedAudio = state.recordedAudio;
      if (recordedAudio != null) {
        await _recordingRepository.deleteRecording(recordedAudio.filePath);
      }
    }
    return super.close();
  }

  void _cancelRecordingDurationSubscription() {
    final subscription = _recordingDurationSubscription;
    _recordingDurationSubscription = null;
    if (subscription != null) {
      unawaited(subscription.cancel());
    }
  }

  Future<void> _disposeRecordingDurationSubscription() async {
    await _recordingDurationSubscription?.cancel();
    _recordingDurationSubscription = null;
  }
}
