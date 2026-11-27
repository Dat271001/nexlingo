import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/data/dto/speaking_dtos.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';

import '../speaking_fakes.dart';
import '../speaking_fixtures.dart';

SpeakingTurn reviewedStudent({String text = ''}) => SpeakingTurnDto.fromJson({
  ...speakingTurnJson(id: 102, index: 2, speaker: 'STUDENT', text: text),
  'evaluationStatus': 'COMPLETED',
  'vocabularySuggestions': [
    {
      'original': "I'm done",
      'suggestion': "I'd like to check in",
      'reason': 'Use a check-in request.',
    },
  ],
}).toDomain();

void main() {
  late SpeakingFakeRepository repo;
  late SpeakingSessionCubit cubit;
  setUp(() {
    repo = SpeakingFakeRepository();
    cubit = SpeakingSessionCubit(
      repository: repo,
      journal: SpeakingFakeJournal(),
    );
  });
  tearDown(() async {
    await cubit.close();
    await repo.dispose();
  });
  Future<void> ready() async {
    await cubit.initialize();
    await cubit.start(1);
    await cubit.reconcile();
  }

  Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 20));

  test(
    'reviewed pending student with completed reply unlocks mic without inventing text',
    () async {
      await ready();
      await cubit.submitRecording('sample.wav');
      repo.snapshot = testSession([
        testTurn(),
        reviewedStudent(),
        testTurn(id: 103, index: 3),
      ]);
      await cubit.reconcile();
      expect(cubit.state.canRecord, isTrue);
      expect(cubit.state.awaitingStudentTranscript, isFalse);
      expect(cubit.state.localMessage, isNull);
      expect(cubit.state.session!.turns[1].transcriptText, isEmpty);
      expect(cubit.state.session!.turns[1].status, SpeakingTurnStatus.pending);
      await cubit.endSession();
      expect(repo.ends, [42]);
      expect(cubit.state.showsReport, isTrue);
      expect(cubit.state.session!.status, SpeakingSessionStatus.evaluating);
    },
  );

  test(
    'accepted transcript survives empty event and report snapshots',
    () async {
      await ready();
      repo.uploadResult = const Result.success(
        SpeakingInputAccepted(
          turnId: 102,
          status: SpeakingTurnStatus.pending,
          transcript: 'A room, please.',
        ),
      );
      await cubit.submitRecording('sample.wav');
      repo.send(SpeakingTurnEvent(reviewedStudent()));
      expect(cubit.state.localMessage, isNull);
      expect(cubit.state.session!.turns.last.transcriptText, 'A room, please.');
      repo.snapshot = testSession([
        testTurn(),
        reviewedStudent(),
        testTurn(id: 103, index: 3),
      ]);
      await cubit.reconcile();
      expect(cubit.state.session!.turns[1].transcriptText, 'A room, please.');
      expect(cubit.state.canRecord, isTrue);
    },
  );

  test(
    'late transcript fills a finalized empty student without regressing status',
    () {
      final previous = testTurn(
        id: 102,
        index: 2,
        speaker: 'STUDENT',
        text: '',
      );
      final merged = upsertSpeakingTurns(
        [previous],
        [reviewedStudent(text: 'Actual words')],
        fromStream: true,
        finalizedIds: {102},
      );
      expect(merged.single.transcriptText, 'Actual words');
      expect(merged.single.status, SpeakingTurnStatus.completed);
    },
  );

  test('completed reply does not wait for student evaluation', () async {
    await ready();
    await cubit.submitRecording('sample.wav');
    final student = SpeakingTurnDto.fromJson({
      ...speakingTurnJson(id: 102, index: 2, speaker: 'STUDENT', text: ''),
      'status': 'PENDING',
      'evaluationStatus': 'PENDING',
    }).toDomain();
    repo.snapshot = testSession([
      testTurn(),
      student,
      testTurn(id: 103, index: 3),
    ]);
    await cubit.reconcile();
    expect(cubit.state.canRecord, isTrue);
    expect(cubit.state.failure, isNull);
    expect(cubit.state.session!.turns[1].transcriptText, isEmpty);
  });

  test('AI completion retains stream for a late student transcript', () async {
    await ready();
    await cubit.submitRecording('sample.wav');
    final student = reviewedStudent();
    repo.send(SpeakingTurnEvent(student));
    final reads = repo.reportIds.length;
    repo.send(SpeakingTurnEvent(testTurn(id: 103, index: 3), textFinal: true));
    await tick();
    expect(cubit.state.canRecord, isTrue);
    expect(repo.reportIds.length, reads);
    repo.send(SpeakingTurnEvent(student.withTranscript('A coffee, please.')));
    await tick();
    expect(cubit.state.session!.turns[1].transcriptText, 'A coffee, please.');
    expect(cubit.state.canRecord, isTrue);
  });

  test('pending evaluation alone is not proof that reply completed', () {
    final session = testSession([
      testTurn(),
      reviewedStudent(),
      testTurn(id: 103, index: 3, status: 'PENDING'),
    ]);
    expect(session.responseComplete, isFalse);
  });

  test(
    'completed AI text unlocks mic without dropping pending TTS stream',
    () async {
      await ready();
      await cubit.submitRecording('sample.wav');
      final ai = testTurn(id: 103, index: 3, audio: 'PENDING');
      repo.snapshot = testSession([
        testTurn(),
        reviewedStudent(text: 'A room'),
        ai,
      ]);
      repo.send(SpeakingTurnEvent(reviewedStudent(text: 'A room')));
      final reads = repo.reportIds.length;
      repo.send(SpeakingTurnEvent(ai, textFinal: true));
      await tick();
      expect(repo.reportIds.length, reads);
      expect(cubit.state.canRecord, isTrue);
      repo.send(const SpeakingAudioEvent(103, '/audio/103'));
      expect(cubit.state.audioReadyIds, contains(103));
    },
  );

  test(
    'End opens report destination while a genuine pending reply reconciles',
    () async {
      await ready();
      await cubit.submitRecording('sample.wav');
      repo.snapshot = testSession([
        testTurn(),
        reviewedStudent(),
        testTurn(id: 103, index: 3, status: 'PENDING'),
      ]);
      await cubit.reconcile();
      await cubit.endSession();
      expect(cubit.state.pendingEnd, isTrue);
      expect(cubit.state.showsReport, isTrue);
      expect(repo.ends, isEmpty);
      repo.snapshot = testSession([
        testTurn(),
        reviewedStudent(),
        testTurn(id: 103, index: 3),
      ]);
      repo.send(const SpeakingDoneEvent(42, 103));
      await tick();
      expect(repo.ends, [42]);
      expect(cubit.state.session!.status, SpeakingSessionStatus.evaluating);
    },
  );
}
