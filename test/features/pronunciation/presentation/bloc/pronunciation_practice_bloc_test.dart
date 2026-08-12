import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/storage/client_id_store.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_failure_details.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';

void main() {
  late FakeExerciseRepository exerciseRepository;
  late FakeRecordingRepository recordingRepository;
  late FakePlaybackRepository playbackRepository;
  late FakeAssessmentRepository assessmentRepository;
  late FakeAttemptRepository attemptRepository;
  late FakeDialogueRepository dialogueRepository;
  late FakePermissionRepository permissionRepository;
  late FakeClientIdStore clientIdStore;
  late int idempotencyKeyCount;
  late int requestIdCount;

  PronunciationPracticeBloc buildBloc() {
    return PronunciationPracticeBloc(
      exerciseRepository: exerciseRepository,
      recordingRepository: recordingRepository,
      playbackRepository: playbackRepository,
      assessmentRepository: assessmentRepository,
      attemptRepository: attemptRepository,
      dialogueRepository: dialogueRepository,
      permissionRepository: permissionRepository,
      clientIdStore: clientIdStore,
      idempotencyKeyFactory: () => 'idem-${++idempotencyKeyCount}',
      requestIdFactory: () => 'req-${++requestIdCount}',
    );
  }

  Future<void> addAndWait(
    PronunciationPracticeBloc bloc,
    PronunciationPracticeEvent event,
    PronunciationPracticeStatus status,
  ) async {
    final reachedStatus = bloc.state.status == status
        ? Future<PronunciationPracticeState>.value(bloc.state)
        : bloc.stream.firstWhere((state) => state.status == status);
    bloc.add(event);
    await reachedStatus;
  }

  Future<void> recordAudio(PronunciationPracticeBloc bloc) async {
    await addAndWait(
      bloc,
      const LoadExercise('ex001'),
      PronunciationPracticeStatus.ready,
    );
    await addAndWait(
      bloc,
      const StartRecording(),
      PronunciationPracticeStatus.recording,
    );
    await addAndWait(
      bloc,
      const StopRecording(),
      PronunciationPracticeStatus.recorded,
    );
  }

  setUp(() {
    exerciseRepository = FakeExerciseRepository();
    recordingRepository = FakeRecordingRepository();
    playbackRepository = FakePlaybackRepository();
    assessmentRepository = FakeAssessmentRepository();
    attemptRepository = FakeAttemptRepository();
    dialogueRepository = FakeDialogueRepository();
    permissionRepository = FakePermissionRepository();
    clientIdStore = FakeClientIdStore();
    idempotencyKeyCount = 0;
    requestIdCount = 0;
  });

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'records, creates a session on submit, uploads, and deletes on success',
    build: buildBloc,
    act: (bloc) async {
      bloc.add(const LoadExercise('ex001'));
      bloc.add(const StartRecording());
      bloc.add(const StopRecording());
      bloc.add(const SubmitAssessment());
    },
    expect: () => <Matcher>[
      isA<PronunciationPracticeState>().having(
        (state) => state.status,
        'status',
        PronunciationPracticeStatus.loadingExercise,
      ),
      isA<PronunciationPracticeState>().having(
        (state) => state.status,
        'status',
        PronunciationPracticeStatus.ready,
      ),
      isA<PronunciationPracticeState>().having(
        (state) => state.status,
        'status',
        PronunciationPracticeStatus.recording,
      ),
      isA<PronunciationPracticeState>()
          .having(
            (state) => state.status,
            'status',
            PronunciationPracticeStatus.recorded,
          )
          .having(
            (state) => state.submissionSession,
            'submission session',
            isNull,
          ),
      isA<PronunciationPracticeState>()
          .having(
            (state) => state.status,
            'status',
            PronunciationPracticeStatus.uploading,
          )
          .having(
            (state) => state.submissionSession?.idempotencyKey,
            'idempotency key',
            'idem-1',
          ),
      isA<PronunciationPracticeState>().having(
        (state) => state.status,
        'status',
        PronunciationPracticeStatus.assessmentSuccess,
      ),
    ],
    verify: (_) {
      expect(recordingRepository.deletedPaths, <String>['/tmp/recording.wav']);
      expect(assessmentRepository.commands, hasLength(1));
      expect(assessmentRepository.commands.single.clientId, 'client-1');
      expect(assessmentRepository.commands.single.requestId, 'req-1');
    },
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'recording without submission does not consume an idempotency key',
    build: buildBloc,
    act: (bloc) {
      bloc.add(const LoadExercise('ex001'));
      bloc.add(const StartRecording());
      bloc.add(const StopRecording());
    },
    expect: () => <Matcher>[
      _hasStatus(PronunciationPracticeStatus.loadingExercise),
      _hasStatus(PronunciationPracticeStatus.ready),
      _hasStatus(PronunciationPracticeStatus.recording),
      isA<PronunciationPracticeState>()
          .having(
            (state) => state.status,
            'status',
            PronunciationPracticeStatus.recorded,
          )
          .having(
            (state) => state.submissionSession,
            'submission session',
            isNull,
          ),
    ],
    verify: (_) => expect(idempotencyKeyCount, 0),
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'permission denied',
    setUp: () {
      permissionRepository.checkStatus = MicrophonePermissionStatus.denied;
      permissionRepository.requestStatus = MicrophonePermissionStatus.denied;
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const RequestMicrophonePermission()),
    expect: () => <Matcher>[
      _hasStatus(PronunciationPracticeStatus.requestingPermission),
      _hasStatus(PronunciationPracticeStatus.permissionDenied),
    ],
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'permanently denied',
    setUp: () {
      permissionRepository.checkStatus =
          MicrophonePermissionStatus.permanentlyDenied;
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const RequestMicrophonePermission()),
    expect: () => <Matcher>[
      _hasStatus(PronunciationPracticeStatus.requestingPermission),
      _hasStatus(PronunciationPracticeStatus.permissionPermanentlyDenied),
    ],
    verify: (_) => expect(permissionRepository.requestCalls, 0),
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'duplicate start ignored',
    build: buildBloc,
    act: (bloc) {
      bloc.add(const LoadExercise('ex001'));
      bloc.add(const StartRecording());
      bloc.add(const StartRecording());
    },
    expect: () => <Matcher>[
      _hasStatus(PronunciationPracticeStatus.loadingExercise),
      _hasStatus(PronunciationPracticeStatus.ready),
      _hasStatus(PronunciationPracticeStatus.recording),
    ],
    verify: (_) => expect(recordingRepository.startCalls, 1),
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'duplicate submit ignored',
    build: buildBloc,
    act: (bloc) {
      bloc.add(const LoadExercise('ex001'));
      bloc.add(const StartRecording());
      bloc.add(const StopRecording());
      bloc.add(const SubmitAssessment());
      bloc.add(const SubmitAssessment());
    },
    expect: () => <Matcher>[
      _hasStatus(PronunciationPracticeStatus.loadingExercise),
      _hasStatus(PronunciationPracticeStatus.ready),
      _hasStatus(PronunciationPracticeStatus.recording),
      _hasStatus(PronunciationPracticeStatus.recorded),
      _hasStatus(PronunciationPracticeStatus.uploading),
      _hasStatus(PronunciationPracticeStatus.assessmentSuccess),
    ],
    verify: (_) => expect(assessmentRepository.commands, hasLength(1)),
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'upload progress updates',
    setUp: () {
      assessmentRepository.handler = (command) async {
        command.onProgress?.call(0.4);
        return Result<AssessmentResult>.success(assessmentResult);
      };
    },
    build: buildBloc,
    act: (bloc) {
      bloc.add(const LoadExercise('ex001'));
      bloc.add(const StartRecording());
      bloc.add(const StopRecording());
      bloc.add(const SubmitAssessment());
    },
    expect: () => <Matcher>[
      _hasStatus(PronunciationPracticeStatus.loadingExercise),
      _hasStatus(PronunciationPracticeStatus.ready),
      _hasStatus(PronunciationPracticeStatus.recording),
      _hasStatus(PronunciationPracticeStatus.recorded),
      _hasStatus(PronunciationPracticeStatus.uploading),
      isA<PronunciationPracticeState>()
          .having(
            (state) => state.status,
            'status',
            PronunciationPracticeStatus.uploading,
          )
          .having((state) => state.uploadProgress, 'upload progress', 0.4),
      _hasStatus(PronunciationPracticeStatus.assessmentSuccess),
    ],
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'upload cancellation returns to recorded state',
    setUp: () {
      assessmentRepository.handler = (command) async {
        await command.cancelToken!.whenCancel;
        return const Result<AssessmentResult>.failure(
          AppFailure(code: AppErrorCode.unknown, message: 'Upload cancelled.'),
        );
      };
    },
    build: buildBloc,
    act: (bloc) {
      bloc.add(const LoadExercise('ex001'));
      bloc.add(const StartRecording());
      bloc.add(const StopRecording());
      bloc.add(const SubmitAssessment());
      bloc.add(const CancelUpload());
    },
    expect: () => <Matcher>[
      _hasStatus(PronunciationPracticeStatus.loadingExercise),
      _hasStatus(PronunciationPracticeStatus.ready),
      _hasStatus(PronunciationPracticeStatus.recording),
      _hasStatus(PronunciationPracticeStatus.recorded),
      _hasStatus(PronunciationPracticeStatus.uploading),
      isA<PronunciationPracticeState>()
          .having(
            (state) => state.status,
            'status',
            PronunciationPracticeStatus.recorded,
          )
          .having((state) => state.recordedAudio, 'recording', isNotNull)
          .having((state) => state.uploadProgress, 'upload progress', 0.0),
    ],
    verify: (_) {
      expect(
        assessmentRepository.commands.single.cancelToken?.isCancelled,
        isTrue,
      );
      expect(recordingRepository.deletedPaths, <String>['/tmp/recording.wav']);
    },
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'MODEL_NOT_READY preserves recording',
    setUp: () {
      assessmentRepository.handler = (_) async {
        return Result<AssessmentResult>.failure(
          _pronunciationFailure(code: 'MODEL_NOT_READY', retryable: true),
        );
      };
    },
    build: buildBloc,
    act: (bloc) {
      bloc.add(const LoadExercise('ex001'));
      bloc.add(const StartRecording());
      bloc.add(const StopRecording());
      bloc.add(const SubmitAssessment());
    },
    expect: () => <Matcher>[
      _hasStatus(PronunciationPracticeStatus.loadingExercise),
      _hasStatus(PronunciationPracticeStatus.ready),
      _hasStatus(PronunciationPracticeStatus.recording),
      _hasStatus(PronunciationPracticeStatus.recorded),
      _hasStatus(PronunciationPracticeStatus.uploading),
      isA<PronunciationPracticeState>()
          .having(
            (state) => state.status,
            'status',
            PronunciationPracticeStatus.modelNotReady,
          )
          .having((state) => state.recordedAudio, 'recording', isNotNull)
          .having(
            (state) => state.submissionSession?.idempotencyKey,
            'idempotency key',
            'idem-1',
          ),
    ],
    verify: (_) => expect(recordingRepository.deletedPaths, <String>[
      '/tmp/recording.wav',
    ]),
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'timeout preserves idempotency key for retry',
    setUp: () {
      var calls = 0;
      assessmentRepository.handler = (_) async {
        calls++;
        if (calls == 1) {
          return Result<AssessmentResult>.failure(
            _pronunciationFailure(code: 'ASSESSMENT_TIMEOUT', retryable: true),
          );
        }
        return Result<AssessmentResult>.success(assessmentResult);
      };
    },
    build: buildBloc,
    act: (bloc) async {
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const SubmitAssessment(),
        PronunciationPracticeStatus.recoverableError,
      );
      await addAndWait(
        bloc,
        const RetryUpload(),
        PronunciationPracticeStatus.assessmentSuccess,
      );
    },
    verify: (_) {
      expect(assessmentRepository.commands, hasLength(2));
      expect(
        assessmentRepository.commands.map((command) => command.idempotencyKey),
        <String>['idem-1', 'idem-1'],
      );
      expect(
        assessmentRepository.commands.map((command) => command.requestId),
        <String>['req-1', 'req-2'],
      );
    },
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'terminal persisted failure uses a new key for a new assessment',
    setUp: () {
      var calls = 0;
      assessmentRepository.handler = (_) async {
        calls++;
        if (calls == 1) {
          return Result<AssessmentResult>.failure(
            _pronunciationFailure(
              code: 'EMPTY_AUDIO',
              retryable: false,
              attemptId: 'attempt-terminal',
            ),
          );
        }
        return Result<AssessmentResult>.success(assessmentResult);
      };
    },
    build: buildBloc,
    act: (bloc) async {
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const SubmitAssessment(),
        PronunciationPracticeStatus.terminalError,
      );
      await addAndWait(
        bloc,
        const StartNewAssessmentAfterFailure(),
        PronunciationPracticeStatus.assessmentSuccess,
      );
    },
    verify: (_) {
      expect(assessmentRepository.commands, hasLength(2));
      expect(
        assessmentRepository.commands.map((command) => command.idempotencyKey),
        <String>['idem-1', 'idem-2'],
      );
      expect(
        identical(
          assessmentRepository.commands.first.audio,
          assessmentRepository.commands.last.audio,
        ),
        isTrue,
      );
    },
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'stale upload response does not replace a newer state',
    setUp: () {
      final firstResult = Completer<Result<AssessmentResult>>();
      assessmentRepository.firstResult = firstResult;
      assessmentRepository.handler = (_) {
        if (assessmentRepository.commands.length == 1) {
          return firstResult.future;
        }
        return Future<Result<AssessmentResult>>.value(
          Result<AssessmentResult>.success(assessmentResult),
        );
      };
    },
    build: buildBloc,
    act: (bloc) async {
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const SubmitAssessment(),
        PronunciationPracticeStatus.uploading,
      );
      await addAndWait(
        bloc,
        const CancelUpload(),
        PronunciationPracticeStatus.recorded,
      );
      await addAndWait(
        bloc,
        const RetryUpload(),
        PronunciationPracticeStatus.assessmentSuccess,
      );
      assessmentRepository.firstResult!.complete(
        Result<AssessmentResult>.failure(
          _pronunciationFailure(code: 'MODEL_NOT_READY', retryable: true),
        ),
      );
      await Future<void>.delayed(Duration.zero);
    },
    verify: (bloc) {
      expect(bloc.state.status, PronunciationPracticeStatus.assessmentSuccess);
      expect(bloc.state.assessmentResult?.attemptId, 'attempt-success');
      expect(recordingRepository.deletedPaths, <String>['/tmp/recording.wav']);
    },
  );

  test(
    'queued stale upload progress does not update a retried upload',
    () async {
      assessmentRepository.handler = (_) =>
          Completer<Result<AssessmentResult>>().future;
      final firstCommandReceived = Completer<AssessmentSubmissionCommand>();
      assessmentRepository.nextCommand = firstCommandReceived;
      final bloc = buildBloc();
      addTearDown(bloc.close);
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const SubmitAssessment(),
        PronunciationPracticeStatus.uploading,
      );
      final firstCommand = await firstCommandReceived.future;
      final firstOperationVersion = bloc.state.operationVersion;
      final staleProgress = firstCommand.onProgress!;
      final retryStarted = bloc.stream.firstWhere(
        (state) =>
            state.status == PronunciationPracticeStatus.uploading &&
            state.operationVersion > firstOperationVersion,
      );

      bloc.add(const CancelUpload());
      bloc.add(const RetryUpload());
      staleProgress(0.8);

      await retryStarted;
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.uploadProgress, 0.0);
    },
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'retake from MODEL_NOT_READY deletes the recording and starts again',
    setUp: () {
      assessmentRepository.handler = (_) async {
        return Result<AssessmentResult>.failure(
          _pronunciationFailure(code: 'MODEL_NOT_READY', retryable: true),
        );
      };
    },
    build: buildBloc,
    act: (bloc) async {
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const SubmitAssessment(),
        PronunciationPracticeStatus.modelNotReady,
      );
      bloc.add(const RetakeRecording());
    },
    expect: () => <Matcher>[
      _hasStatus(PronunciationPracticeStatus.loadingExercise),
      _hasStatus(PronunciationPracticeStatus.ready),
      _hasStatus(PronunciationPracticeStatus.recording),
      _hasStatus(PronunciationPracticeStatus.recorded),
      _hasStatus(PronunciationPracticeStatus.uploading),
      _hasStatus(PronunciationPracticeStatus.modelNotReady),
      _hasStatus(PronunciationPracticeStatus.recording),
    ],
    verify: (_) {
      expect(recordingRepository.deletedPaths, <String>['/tmp/recording.wav']);
      expect(recordingRepository.startCalls, 2);
    },
  );

  blocTest<PronunciationPracticeBloc, PronunciationPracticeState>(
    'retake deletes old recording without creating a submission session',
    build: buildBloc,
    act: (bloc) async {
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const RetakeRecording(),
        PronunciationPracticeStatus.recording,
      );
      await addAndWait(
        bloc,
        const StopRecording(),
        PronunciationPracticeStatus.recorded,
      );
    },
    verify: (bloc) {
      expect(recordingRepository.deletedPaths, <String>[
        '/tmp/recording.wav',
        '/tmp/recording.wav',
      ]);
      expect(bloc.state.submissionSession, isNull);
      expect(idempotencyKeyCount, 0);
    },
  );

  test(
    'request in progress with attempt ID refreshes completed detail without reposting',
    () async {
      assessmentRepository.handler = (_) async =>
          Result<AssessmentResult>.failure(
            _pronunciationFailure(
              code: 'REQUEST_IN_PROGRESS',
              retryable: true,
              attemptId: 'attempt-processing',
            ),
          );
      attemptRepository.handler = (_) async => Result.success(
        PronunciationAttemptDetail(
          attemptId: 'attempt-processing',
          targetText: 'Hello',
          status: PronunciationAttemptStatus.completed,
          score: assessmentResult.score,
          classification: assessmentResult.classification,
          confidence: assessmentResult.confidence,
          probabilities: assessmentResult.probabilities,
          model: assessmentResult.model,
          createdAt: assessmentResult.createdAt,
        ),
      );
      final bloc = buildBloc();
      addTearDown(bloc.close);
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const SubmitAssessment(),
        PronunciationPracticeStatus.requestInProgress,
      );

      await addAndWait(
        bloc,
        const RetryUpload(),
        PronunciationPracticeStatus.assessmentSuccess,
      );

      expect(assessmentRepository.commands, hasLength(1));
      expect(attemptRepository.requestedAttemptIds, <String>[
        'attempt-processing',
      ]);
      expect(bloc.state.assessmentResult?.score, assessmentResult.score);
      expect(recordingRepository.deletedPaths, <String>['/tmp/recording.wav']);
    },
  );

  test(
    'processing attempt refresh preserves session without reposting',
    () async {
      assessmentRepository.handler = (_) async =>
          Result<AssessmentResult>.failure(
            _pronunciationFailure(
              code: 'REQUEST_IN_PROGRESS',
              retryable: true,
              attemptId: 'attempt-processing',
            ),
          );
      attemptRepository.handler = (_) async => Result.success(
        PronunciationAttemptDetail(
          attemptId: 'attempt-processing',
          targetText: 'Hello',
          status: PronunciationAttemptStatus.processing,
          createdAt: DateTime.utc(2026),
        ),
      );
      final bloc = buildBloc();
      addTearDown(bloc.close);
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const SubmitAssessment(),
        PronunciationPracticeStatus.requestInProgress,
      );
      final refreshed = bloc.stream.firstWhere(
        (state) =>
            attemptRepository.requestedAttemptIds.isNotEmpty &&
            state.status == PronunciationPracticeStatus.requestInProgress,
      );

      bloc.add(const RetryUpload());
      await refreshed;

      expect(assessmentRepository.commands, hasLength(1));
      expect(bloc.state.recordedAudio, isNotNull);
      expect(bloc.state.submissionSession?.attemptId, 'attempt-processing');
      expect(recordingRepository.deletedPaths, isEmpty);
    },
  );

  test(
    'failed attempt refresh applies terminal new-key retry policy',
    () async {
      var assessmentCalls = 0;
      assessmentRepository.handler = (_) async {
        assessmentCalls++;
        if (assessmentCalls == 1) {
          return Result<AssessmentResult>.failure(
            _pronunciationFailure(
              code: 'REQUEST_IN_PROGRESS',
              retryable: true,
              attemptId: 'attempt-processing',
            ),
          );
        }
        return Result<AssessmentResult>.success(assessmentResult);
      };
      attemptRepository.handler = (_) async => Result.success(
        PronunciationAttemptDetail(
          attemptId: 'attempt-processing',
          targetText: 'Hello',
          status: PronunciationAttemptStatus.failed,
          failureCode: 'EMPTY_AUDIO',
          failureMessage: 'The recording was empty.',
          failureRetryable: false,
          createdAt: DateTime.utc(2026),
        ),
      );
      final bloc = buildBloc();
      addTearDown(bloc.close);
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const SubmitAssessment(),
        PronunciationPracticeStatus.requestInProgress,
      );

      await addAndWait(
        bloc,
        const RetryUpload(),
        PronunciationPracticeStatus.terminalError,
      );
      await addAndWait(
        bloc,
        const StartNewAssessmentAfterFailure(),
        PronunciationPracticeStatus.assessmentSuccess,
      );

      expect(
        assessmentRepository.commands.map((command) => command.idempotencyKey),
        <String>['idem-1', 'idem-2'],
      );
    },
  );

  test(
    'failed retryable attempt refresh preserves same-key retry policy',
    () async {
      var assessmentCalls = 0;
      assessmentRepository.handler = (_) async {
        assessmentCalls++;
        if (assessmentCalls == 1) {
          return Result<AssessmentResult>.failure(
            _pronunciationFailure(
              code: 'REQUEST_IN_PROGRESS',
              retryable: true,
              attemptId: 'attempt-processing',
            ),
          );
        }
        return Result<AssessmentResult>.success(assessmentResult);
      };
      attemptRepository.handler = (_) async => Result.success(
        PronunciationAttemptDetail(
          attemptId: 'attempt-processing',
          targetText: 'Hello',
          status: PronunciationAttemptStatus.failed,
          failureCode: 'ASSESSMENT_UNAVAILABLE',
          failureMessage: 'Assessment is temporarily unavailable.',
          failureRetryable: true,
          createdAt: DateTime.utc(2026),
        ),
      );
      final bloc = buildBloc();
      addTearDown(bloc.close);
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const SubmitAssessment(),
        PronunciationPracticeStatus.requestInProgress,
      );

      await addAndWait(
        bloc,
        const RetryUpload(),
        PronunciationPracticeStatus.recoverableError,
      );
      await addAndWait(
        bloc,
        const RetryUpload(),
        PronunciationPracticeStatus.assessmentSuccess,
      );

      expect(
        assessmentRepository.commands.map((command) => command.idempotencyKey),
        <String>['idem-1', 'idem-1'],
      );
    },
  );

  test(
    'request in progress without attempt ID reposts and watches the new attempt',
    () async {
      var assessmentCalls = 0;
      assessmentRepository.handler = (_) async {
        assessmentCalls++;
        if (assessmentCalls == 1) {
          return Result<AssessmentResult>.failure(
            _pronunciationFailure(code: 'REQUEST_IN_PROGRESS', retryable: true),
          );
        }
        return Result<AssessmentResult>.success(assessmentResult);
      };
      final bloc = buildBloc();
      addTearDown(bloc.close);
      await recordAudio(bloc);
      await addAndWait(
        bloc,
        const SubmitAssessment(),
        PronunciationPracticeStatus.requestInProgress,
      );

      await addAndWait(
        bloc,
        const RetryUpload(),
        PronunciationPracticeStatus.assessmentSuccess,
      );

      expect(attemptRepository.requestedAttemptIds, <String>[
        'attempt-success',
      ]);
      expect(
        assessmentRepository.commands.map((command) => command.idempotencyKey),
        <String>['idem-1', 'idem-1'],
      );
    },
  );

  test('polled phonemes replace pending sentence feedback', () async {
    attemptRepository.handler = (_) async => Result.success(
      PronunciationAttemptDetail(
        attemptId: assessmentResult.attemptId,
        targetText: assessmentResult.targetText,
        status: PronunciationAttemptStatus.completed,
        score: assessmentResult.score,
        classification: assessmentResult.classification,
        confidence: assessmentResult.confidence,
        probabilities: assessmentResult.probabilities,
        model: assessmentResult.model,
        createdAt: assessmentResult.createdAt,
        detailedFeedback: const PronunciationDetailedFeedback(
          available: true,
          phonemeAssessment: PronunciationPhonemeAssessment(available: true),
          words: <PronunciationWordFeedback>[
            PronunciationWordFeedback(
              index: 0,
              text: 'Hello',
              phonemes: <PronunciationPhonemeFeedback>[
                PronunciationPhonemeFeedback(index: 0, symbol: 'HH'),
              ],
            ),
          ],
        ),
      ),
    );
    final bloc = buildBloc();
    addTearDown(bloc.close);
    await recordAudio(bloc);
    final detailedResult = bloc.stream.firstWhere(
      (state) =>
          state
              .assessmentResult
              ?.detailedFeedback
              ?.phonemeAssessment
              ?.available ==
          true,
    );

    bloc.add(const SubmitAssessment());
    await detailedResult;

    expect(attemptRepository.requestedAttemptIds, <String>[
      assessmentResult.attemptId,
    ]);
    expect(
      bloc
          .state
          .assessmentResult
          ?.detailedFeedback
          ?.words
          .single
          .phonemes
          .single
          .symbol,
      'HH',
    );
  });

  test('terminal failed detail surfaces matching analysis failure', () async {
    attemptRepository.handler = (_) async => Result.success(
      PronunciationAttemptDetail(
        attemptId: assessmentResult.attemptId,
        targetText: assessmentResult.targetText,
        status: PronunciationAttemptStatus.failed,
        createdAt: assessmentResult.createdAt,
        failureCode: 'PHONEME_ANALYSIS_FAILED',
        failureMessage: 'Detailed pronunciation analysis failed.',
        failureRetryable: false,
      ),
    );
    final bloc = buildBloc();
    addTearDown(bloc.close);
    await recordAudio(bloc);

    await addAndWait(
      bloc,
      const SubmitAssessment(),
      PronunciationPracticeStatus.assessmentSuccess,
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(bloc.state.status, PronunciationPracticeStatus.assessmentSuccess);
    expect(bloc.state.assessmentResult?.attemptId, assessmentResult.attemptId);
    expect(
      bloc.state.failure?.message,
      'Detailed pronunciation analysis failed.',
    );
    expect(bloc.state.failureDetails?.code, 'PHONEME_ANALYSIS_FAILED');
    expect(bloc.state.failureDetails?.attemptId, assessmentResult.attemptId);
  });

  test('terminal content mismatch stops after one detail poll', () async {
    attemptRepository.handler = (_) async => Result.success(
      PronunciationAttemptDetail(
        attemptId: assessmentResult.attemptId,
        targetText: assessmentResult.targetText,
        status: PronunciationAttemptStatus.completed,
        score: assessmentResult.score,
        classification: assessmentResult.classification,
        confidence: assessmentResult.confidence,
        probabilities: assessmentResult.probabilities,
        model: assessmentResult.model,
        createdAt: assessmentResult.createdAt,
        detailedFeedback: const PronunciationDetailedFeedback(
          available: false,
          phonemeAssessment: PronunciationPhonemeAssessment(
            available: false,
            reason: 'CONTENT_MISMATCH',
          ),
        ),
      ),
    );
    final bloc = buildBloc();
    addTearDown(bloc.close);
    await recordAudio(bloc);
    final mismatch = bloc.stream.firstWhere(
      (state) =>
          state.assessmentResult?.detailedFeedback?.phonemeAssessment?.reason ==
          'CONTENT_MISMATCH',
    );

    bloc.add(const SubmitAssessment());
    await mismatch;
    await Future<void>.delayed(Duration.zero);

    expect(attemptRepository.requestedAttemptIds, <String>[
      assessmentResult.attemptId,
    ]);
    expect(bloc.state.assessmentResult?.detailedFeedback?.words, isEmpty);
  });

  test('terminal silence result does not start detail polling', () async {
    assessmentRepository.handler = (_) async => Result.success(
      AssessmentResult(
        attemptId: assessmentResult.attemptId,
        targetText: assessmentResult.targetText,
        model: assessmentResult.model,
        createdAt: assessmentResult.createdAt,
        audioQuality: const PronunciationAudioQuality(
          version: 'audio-quality-v1',
          status: AudioQualityStatus.silence,
          durationMs: 2000,
          sampleRate: 16000,
          sampleCount: 32000,
          peakAmplitude: 0,
          rmsEnergy: 0,
          nonSilentFrameRatio: 0,
          detectedSpeechRatio: 0,
          speechDetected: false,
        ),
      ),
    );
    final bloc = buildBloc();
    addTearDown(bloc.close);
    await recordAudio(bloc);

    await addAndWait(
      bloc,
      const SubmitAssessment(),
      PronunciationPracticeStatus.assessmentSuccess,
    );
    await Future<void>.delayed(Duration.zero);

    expect(attemptRepository.requestedAttemptIds, isEmpty);
  });

  test('close cancels an active recording and stops playback', () async {
    final bloc = buildBloc();
    await addAndWait(
      bloc,
      const LoadExercise('ex001'),
      PronunciationPracticeStatus.ready,
    );
    await addAndWait(
      bloc,
      const StartRecording(),
      PronunciationPracticeStatus.recording,
    );
    final stopCallsBeforeClose = playbackRepository.stopCalls;

    await bloc.close();

    expect(recordingRepository.cancelCalls, 1);
    expect(playbackRepository.stopCalls, stopCallsBeforeClose + 1);
  });

  test(
    'close cancels a recorder start that completes during disposal',
    () async {
      final startRecordingResult = Completer<Result<void>>();
      final startRecordingStarted = Completer<void>();
      recordingRepository.startRecordingResult = startRecordingResult;
      recordingRepository.startRecordingStarted = startRecordingStarted;
      final bloc = buildBloc();
      await addAndWait(
        bloc,
        const LoadExercise('ex001'),
        PronunciationPracticeStatus.ready,
      );

      bloc.add(const StartRecording());
      await startRecordingStarted.future;
      final closeFuture = bloc.close();
      await Future<void>.delayed(Duration.zero);
      startRecordingResult.complete(const Result<void>.success(null));
      await closeFuture;

      expect(recordingRepository.cancelCalls, 1);
      expect(recordingRepository.deletedPaths, isEmpty);
      expect(bloc.isClosed, isTrue);
    },
  );

  test('close cancellation can release a pending recorder start', () async {
    final startRecordingResult = Completer<Result<void>>();
    final startRecordingStarted = Completer<void>();
    recordingRepository.startRecordingResult = startRecordingResult;
    recordingRepository.startRecordingStarted = startRecordingStarted;
    recordingRepository.onCancelRecording = () {
      if (!startRecordingResult.isCompleted) {
        startRecordingResult.complete(const Result<void>.success(null));
      }
    };
    final bloc = buildBloc();
    await addAndWait(
      bloc,
      const LoadExercise('ex001'),
      PronunciationPracticeStatus.ready,
    );

    bloc.add(const StartRecording());
    await startRecordingStarted.future;
    await bloc.close();

    expect(recordingRepository.cancelCalls, 1);
    expect(bloc.isClosed, isTrue);
  });

  test('close during post-start cleanup does not emit recording', () async {
    final closeStarted = Completer<void>();
    late final PronunciationPracticeBloc bloc;
    late final Future<void> closeFuture;
    recordingRepository.durationStreamFactory = () {
      if (!closeStarted.isCompleted) {
        closeFuture = bloc.close();
        closeStarted.complete();
      }
      return const Stream<Duration>.empty();
    };
    bloc = buildBloc();
    await addAndWait(
      bloc,
      const LoadExercise('ex001'),
      PronunciationPracticeStatus.ready,
    );

    bloc.add(const StartRecording());
    await closeStarted.future;
    await closeFuture;

    expect(recordingRepository.cancelCalls, 1);
    expect(bloc.state.status, isNot(PronunciationPracticeStatus.recording));
    expect(bloc.isClosed, isTrue);
  });

  test('close does not cancel pending recorder start twice', () async {
    final closeStarted = Completer<void>();
    final playbackStopResult = Completer<Result<void>>();
    final cancelRecordingResult = Completer<Result<void>>();
    late final PronunciationPracticeBloc bloc;
    late final Future<void> closeFuture;
    recordingRepository.cancelRecordingResult = cancelRecordingResult;
    recordingRepository.durationStreamFactory = () {
      if (!closeStarted.isCompleted) {
        playbackRepository.stopResults.add(playbackStopResult);
        closeFuture = bloc.close();
        closeStarted.complete();
      }
      return const Stream<Duration>.empty();
    };
    bloc = buildBloc();
    await addAndWait(
      bloc,
      const LoadExercise('ex001'),
      PronunciationPracticeStatus.ready,
    );

    bloc.add(const StartRecording());
    await closeStarted.future;
    await Future<void>.delayed(Duration.zero);
    expect(recordingRepository.cancelCalls, 1);

    playbackStopResult.complete(const Result<void>.success(null));
    await Future<void>.delayed(Duration.zero);
    expect(recordingRepository.cancelCalls, 1);

    cancelRecordingResult.complete(const Result<void>.success(null));
    await closeFuture;
    expect(recordingRepository.cancelCalls, 1);
  });

  test('close stops recorded preview and deletes its temporary file', () async {
    final bloc = buildBloc();
    await recordAudio(bloc);
    await addAndWait(
      bloc,
      const PlayRecording(),
      PronunciationPracticeStatus.playingRecording,
    );
    final stopCallsBeforeClose = playbackRepository.stopCalls;

    await bloc.close();

    expect(playbackRepository.stopCalls, stopCallsBeforeClose + 1);
    expect(recordingRepository.deletedPaths, <String>['/tmp/recording.wav']);
  });
}

Matcher _hasStatus(PronunciationPracticeStatus status) {
  return isA<PronunciationPracticeState>().having(
    (state) => state.status,
    'status',
    status,
  );
}

AppFailure _pronunciationFailure({
  required String code,
  required bool retryable,
  String? attemptId,
}) {
  return AppFailure(
    code: code.contains('TIMEOUT') ? AppErrorCode.timeout : AppErrorCode.server,
    message: code,
    cause: PronunciationFailureDetails(
      code: code,
      message: code,
      retryable: retryable,
      attemptId: attemptId,
    ),
  );
}

const exercise = PronunciationExercise(
  id: 'ex001',
  targetText: 'Hello',
  referenceAudioUrl: 'https://example.test/reference.wav',
);

final recordedAudio = RecordedAudio(
  filePath: '/tmp/recording.wav',
  duration: const Duration(seconds: 2),
  format: AudioFormat.standard(),
);

final assessmentResult = AssessmentResult(
  attemptId: 'attempt-success',
  targetText: 'Hello',
  score: 93,
  classification: PronunciationClassification.correct,
  confidence: 0.95,
  probabilities: const AssessmentProbabilities(
    wrong: 0.01,
    nearlyCorrect: 0.04,
    correct: 0.95,
  ),
  model: const AssessmentModel(
    name: 'test-model',
    version: '1',
    dataFreezeVersion: '1',
    scoreMappingVersion: '1',
  ),
  createdAt: DateTime.utc(2026),
);

final class FakeExerciseRepository implements PronunciationExerciseRepository {
  @override
  Future<Result<PronunciationExercise>> getExerciseById(String id) async {
    return const Result<PronunciationExercise>.success(exercise);
  }

  @override
  Future<Result<List<PronunciationExercise>>> getExercises() async {
    return const Result<List<PronunciationExercise>>.success(
      <PronunciationExercise>[exercise],
    );
  }
}

final class FakeRecordingRepository implements AudioRecordingRepository {
  int startCalls = 0;
  int cancelCalls = 0;
  Completer<Result<void>>? startRecordingResult;
  Completer<void>? startRecordingStarted;
  Completer<Result<void>>? cancelRecordingResult;
  void Function()? onCancelRecording;
  Stream<double> Function()? amplitudeStreamFactory;
  Stream<Duration> Function()? durationStreamFactory;
  final List<String> deletedPaths = <String>[];

  @override
  Stream<double> get amplitude =>
      amplitudeStreamFactory?.call() ?? const Stream<double>.empty();

  @override
  Stream<Duration> get recordingDuration =>
      durationStreamFactory?.call() ?? const Stream<Duration>.empty();

  @override
  Future<Result<void>> cancelRecording() async {
    cancelCalls++;
    onCancelRecording?.call();
    return cancelRecordingResult?.future ?? const Result<void>.success(null);
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    deletedPaths.add(filePath);
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> startRecording() async {
    startCalls++;
    startRecordingStarted?.complete();
    return startRecordingResult?.future ?? const Result<void>.success(null);
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async {
    return Result<RecordedAudio>.success(recordedAudio);
  }
}

final class FakePlaybackRepository implements AudioPlaybackRepository {
  int stopCalls = 0;
  final List<Completer<Result<void>>> stopResults = <Completer<Result<void>>>[];

  @override
  Stream<PlaybackState> get playbackState =>
      const Stream<PlaybackState>.empty();

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  Future<Result<void>> pause() async => const Result<void>.success(null);

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> playFromUrl(String url) async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> stop() async {
    stopCalls++;
    if (stopResults.isNotEmpty) {
      return stopResults.removeAt(0).future;
    }
    return const Result<void>.success(null);
  }
}

final class FakeAssessmentRepository
    implements PronunciationAssessmentRepository {
  final List<AssessmentSubmissionCommand> commands =
      <AssessmentSubmissionCommand>[];
  Future<Result<AssessmentResult>> Function(AssessmentSubmissionCommand)?
  handler;
  Completer<Result<AssessmentResult>>? firstResult;
  Completer<AssessmentSubmissionCommand>? nextCommand;

  @override
  Future<Result<AssessmentResult>> assessPronunciation(
    AssessmentSubmissionCommand command,
  ) {
    commands.add(command);
    nextCommand?.complete(command);
    nextCommand = null;
    return handler?.call(command) ??
        Future<Result<AssessmentResult>>.value(
          Result<AssessmentResult>.success(assessmentResult),
        );
  }

  @override
  Future<Result<AssessmentResult>> assessDialogueTurn(
    DialogueTurnAssessmentSubmissionCommand command,
  ) {
    return Future<Result<AssessmentResult>>.value(
      Result<AssessmentResult>.success(assessmentResult),
    );
  }
}

final class FakeDialogueRepository implements PronunciationDialogueRepository {
  @override
  Future<Result<PronunciationDialoguePage>> getDialogues(DialogueQuery query) {
    throw UnimplementedError();
  }

  @override
  Future<Result<PronunciationDialogueDetail>> getDialogueDetail(
    String dialogueId,
  ) {
    throw UnimplementedError();
  }
}

final class FakeAttemptRepository implements PronunciationAttemptRepository {
  final List<String> requestedAttemptIds = <String>[];
  Future<Result<PronunciationAttemptDetail>> Function(String attemptId)?
  handler;

  @override
  Future<Result<PronunciationAttemptDetail>> getAttempt(String attemptId) {
    requestedAttemptIds.add(attemptId);
    return handler?.call(attemptId) ??
        Future<Result<PronunciationAttemptDetail>>.value(
          Result<PronunciationAttemptDetail>.success(
            PronunciationAttemptDetail(
              attemptId: attemptId,
              targetText: 'Hello',
              status: PronunciationAttemptStatus.processing,
              createdAt: DateTime.utc(2026),
            ),
          ),
        );
  }

  @override
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  ) {
    throw UnimplementedError();
  }
}

final class FakePermissionRepository implements PermissionRepository {
  MicrophonePermissionStatus checkStatus = MicrophonePermissionStatus.granted;
  MicrophonePermissionStatus requestStatus = MicrophonePermissionStatus.granted;
  int requestCalls = 0;

  @override
  Future<Result<MicrophonePermissionStatus>> checkMicrophonePermission() async {
    return Result<MicrophonePermissionStatus>.success(checkStatus);
  }

  @override
  Future<Result<void>> openAppSettings() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<MicrophonePermissionStatus>>
  requestMicrophonePermission() async {
    requestCalls++;
    return Result<MicrophonePermissionStatus>.success(requestStatus);
  }
}

final class FakeClientIdStore implements ClientIdStore {
  @override
  Future<void> clearClientId() async {}

  @override
  Future<String> readOrCreateClientId() async => 'client-1';
}
