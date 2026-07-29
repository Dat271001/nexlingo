import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/storage/client_id_store.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart';

final class PracticeBlocFixture {
  PracticeBlocFixture({required this.assessmentResult})
    : assessmentRepository = StubAssessmentRepository(assessmentResult) {
    bloc = PronunciationPracticeBloc(
      exerciseRepository: const StubExerciseRepository(),
      recordingRepository: const StubRecordingRepository(),
      playbackRepository: const StubPlaybackRepository(),
      assessmentRepository: assessmentRepository,
      attemptRepository: const StubAttemptRepository(),
      dialogueRepository: const StubDialogueRepository(),
      permissionRepository: const StubPermissionRepository(),
      clientIdStore: const StubClientIdStore(),
      idempotencyKeyFactory: () => 'idempotency-key',
      requestIdFactory: () => 'request-id',
    );
  }

  final Future<Result<AssessmentResult>> assessmentResult;
  final StubAssessmentRepository assessmentRepository;
  late final PronunciationPracticeBloc bloc;
}

final class StubAssessmentRepository
    implements PronunciationAssessmentRepository {
  StubAssessmentRepository(this.result);

  final Future<Result<AssessmentResult>> result;

  @override
  Future<Result<AssessmentResult>> assessPronunciation(
    AssessmentSubmissionCommand command,
  ) {
    return result;
  }

  @override
  Future<Result<AssessmentResult>> assessDialogueTurn(
    DialogueTurnAssessmentSubmissionCommand command,
  ) {
    return result;
  }
}

final class StubExerciseRepository implements PronunciationExerciseRepository {
  const StubExerciseRepository();

  @override
  Future<Result<PronunciationExercise>> getExerciseById(String id) async {
    return const Result<PronunciationExercise>.success(testExercise);
  }

  @override
  Future<Result<List<PronunciationExercise>>> getExercises() async {
    return const Result<List<PronunciationExercise>>.success(
      <PronunciationExercise>[testExercise],
    );
  }
}

final class StubRecordingRepository implements AudioRecordingRepository {
  const StubRecordingRepository();

  @override
  Stream<double> get amplitude => const Stream<double>.empty();

  @override
  Stream<Duration> get recordingDuration => const Stream<Duration>.empty();

  @override
  Future<Result<void>> cancelRecording() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> startRecording() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async {
    return Result<RecordedAudio>.success(
      RecordedAudio(
        filePath: 'test-recording.wav',
        duration: const Duration(seconds: 2),
        format: AudioFormat.standard(),
      ),
    );
  }
}

final class StubPlaybackRepository implements AudioPlaybackRepository {
  const StubPlaybackRepository();

  @override
  Stream<PlaybackState> get playbackState =>
      const Stream<PlaybackState>.empty();

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  Future<Result<void>> pause() async => const Result<void>.success(null);

  @override
  Future<Result<void>> playFromFile(String filePath) async =>
      const Result<void>.success(null);

  @override
  Future<Result<void>> playFromUrl(String url) async =>
      const Result<void>.success(null);

  @override
  Future<Result<void>> stop() async => const Result<void>.success(null);
}

final class StubPermissionRepository implements PermissionRepository {
  const StubPermissionRepository();

  @override
  Future<Result<MicrophonePermissionStatus>> checkMicrophonePermission() async {
    return const Result<MicrophonePermissionStatus>.success(
      MicrophonePermissionStatus.granted,
    );
  }

  @override
  Future<Result<void>> openAppSettings() async =>
      const Result<void>.success(null);

  @override
  Future<Result<MicrophonePermissionStatus>>
  requestMicrophonePermission() async {
    return const Result<MicrophonePermissionStatus>.success(
      MicrophonePermissionStatus.granted,
    );
  }
}

final class StubClientIdStore implements ClientIdStore {
  const StubClientIdStore();

  @override
  Future<void> clearClientId() async {}

  @override
  Future<String> readOrCreateClientId() async => 'client-id';
}

final class StubAttemptRepository implements PronunciationAttemptRepository {
  const StubAttemptRepository({this.pageResult, this.detailResult});

  final Result<PronunciationAttemptPage>? pageResult;
  final Result<PronunciationAttemptDetail>? detailResult;

  @override
  Future<Result<PronunciationAttemptDetail>> getAttempt(
    String attemptId,
  ) async {
    return detailResult!;
  }

  @override
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  ) async {
    return pageResult!;
  }
}

final class StubDialogueRepository implements PronunciationDialogueRepository {
  const StubDialogueRepository();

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

const PronunciationExercise testExercise = PronunciationExercise(
  id: 'exercise-1',
  targetText: 'Hello world',
  translation: 'Xin chao the gioi',
);
