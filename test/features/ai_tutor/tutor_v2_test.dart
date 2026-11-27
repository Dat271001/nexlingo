import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/ai_tutor/data/tutor_mapper.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/bloc/tutor_chat_cubit.dart';
import 'package:nexlingo/features/ai_tutor/presentation/bloc/tutor_stream_reducer.dart';
import 'tutor_fakes.dart';

void main() {
  test('config preserves dynamic limits, disabled and unlimited', () {
    final config = TutorMapper.config({
      'enabled': false,
      'maxMessageChars': 42,
      'dailyLimit': null,
      'attachment': {
        'fileTypes': ['XLSX'],
        'maxBytes': 25,
        'maxPerConversation': 1,
        'retentionDays': 2,
      },
    });
    expect(config.enabled, isFalse);
    expect(config.dailyLimit, isNull);
    expect(config.maxMessageChars, 42);
    expect(config.attachment.maxBytes, 25);
    expect(config.attachment.fileTypes, ['XLSX']);
    expect(() => TutorMapper.config({'enabled': true}), throwsFormatException);
  });
  test(
    'usage selects Tutor feature and never infers unlimited from absence',
    () {
      expect(TutorMapper.usage({'features': <Object?>[]}), isNull);
      final usage = TutorMapper.usage({
        'features': [
          {'feature': 'AI_DAILY', 'limit': 10, 'used': 9, 'remaining': 1},
          {
            'feature': 'TUTOR_DAILY',
            'limit': null,
            'used': 7,
            'remaining': null,
            'resetAt': '2026-11-28T00:00:00',
          },
        ],
      })!;
      expect(usage.limit, isNull);
      expect(usage.used, 7);
      expect(usage.resetAt, DateTime(2026, 11, 28));
    },
  );
  test('context sends only actual IDs and parses unknown safely', () {
    final request = TutorMapper.request(
      const TutorSendRequest(
        clientMessageId: 'test-uuid',
        content: 'Explain',
        context: TutorQuestionContext(attemptId: 812, itemId: 4410),
      ),
    );
    expect(request['context'], {
      'type': 'EXERCISE_RESULT',
      'attemptId': 812,
      'itemId': 4410,
    });
    expect(TutorMapper.questionContext({'type': 'FUTURE'}), isNull);
    expect(
      TutorMapper.conversation({
        'id': 1,
        'documentRemoved': true,
      }).documentRemoved,
      isTrue,
    );
  });
  test(
    'V2 done metadata authoritative including empty arrays and conversation',
    () {
      final r = TutorStreamReducer(1)
        ..acknowledge(
          const TutorSendReceipt(10, 11, TutorMessageStatus.streaming),
          const TutorSendRequest(clientMessageId: 'test-uuid', content: 'Q'),
        );
      r.apply(
        const TutorDone(
          11,
          TutorMessageStatus.completed,
          'Foreign',
          conversationId: 2,
        ),
      );
      expect(r.message(11)!.content, isEmpty);
      final done = TutorMapper.event('tutor.done', {
        'conversationId': 1,
        'messageId': 11,
        'status': 'COMPLETED',
        'content': 'Final',
        'citations': <Object?>[],
        'actions': <Object?>[],
      })!;
      r.apply(done);
      r.apply(
        const TutorCitations(11, [
          TutorCitation(
            number: 1,
            sourceType: 'MATERIAL',
            sourceId: 3,
            title: 'Late',
          ),
        ], conversationId: 1),
      );
      r.apply(const TutorDelta(11, 1, 'Late delta', conversationId: 1));
      expect(r.message(11)!.content, 'Final');
      expect(r.message(11)!.citations, isEmpty);
      expect(
        TutorMapper.event('tutor.done', {
          'conversationId': -1,
          'messageId': 11,
        }),
        isNull,
      );
    },
  );
  test('source unit and partial error preserve actual response', () {
    for (final unit in ['PAGE', 'SLIDE', 'SHEET', 'SECTION']) {
      expect(TutorMapper.unit(unit), isNot(TutorLocationUnit.unknown));
    }
    expect(TutorMapper.unit('FUTURE'), TutorLocationUnit.unknown);
    final error =
        TutorMapper.event('tutor.error', {
              'conversationId': 1,
              'messageId': 11,
              'status': 'FAILED',
              'content': 'Partial',
              'code': 9504,
            })
            as TutorError;
    expect(error.content, 'Partial');
    expect(error.conversationId, 1);
  });
  test('lagging REST snapshot cannot restart a finalized response', () {
    final r = TutorStreamReducer(1)
      ..snapshot([
        tutorMessage(
          11,
          content: 'Final',
          status: TutorMessageStatus.completed,
        ),
      ]);
    r.snapshot([tutorMessage(11, content: 'Stale')]);
    expect(r.message(11)!.content, 'Final');
    expect(r.message(11)!.status, TutorMessageStatus.completed);
  });

  group('V2 flow', () {
    late FakeTutorRepository repo;
    late FakeTutorRealtime realtime;
    late TutorChatCubit cubit;
    setUp(() {
      repo = FakeTutorRepository();
      realtime = FakeTutorRealtime();
      cubit = TutorChatCubit(
        repo,
        realtime,
        conversationId: 1,
        questionContext: const TutorQuestionContext(
          attemptId: 812,
          itemId: 4410,
        ),
      );
    });
    tearDown(() async {
      await cubit.close();
      await realtime.close();
    });
    test('config failure retains history but prohibits sending', () async {
      repo.onConfig = () async => const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
      );
      repo.history = [
        tutorMessage(11, content: 'Old', status: TutorMessageStatus.completed),
      ];
      await cubit.load();
      expect(cubit.state.messages.single.content, 'Old');
      expect(cubit.state.canSend, isFalse);
      await cubit.ask('Q');
      expect(repo.sent, isEmpty);
      repo.onConfig = null;
      await cubit.load();
      expect(cubit.state.canSend, isTrue);
    });
    test(
      'removed document preserves history and blocks send and attachment',
      () async {
        repo.current = TutorConversation(id: 1, documentRemoved: true);
        repo.history = [
          tutorMessage(
            11,
            content: 'Old',
            status: TutorMessageStatus.completed,
          ),
        ];
        await cubit.load();
        await cubit.ask('Q');
        await cubit.attach();
        expect(cubit.state.messages.single.content, 'Old');
        expect(repo.sent, isEmpty);
        expect(repo.uploads, 0);
      },
    );
    test(
      '9515 requires explicit removal of context before another send',
      () async {
        await cubit.load();
        repo.onSend = (_) async => const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Not found',
            cause: TutorIssue(9515),
          ),
        );
        await cubit.ask('Explain');
        expect(repo.sent.single.context!.itemId, 4410);
        expect(cubit.state.contextRejected, isTrue);
        await cubit.ask('Again');
        expect(repo.sent.length, 1);
        cubit.clearContext();
        repo.onSend = null;
        await cubit.ask('General question');
        expect(repo.sent.last.context, isNull);
      },
    );
    test(
      'rate cooldown prevents duplicates, releases and refreshes allowance',
      () async {
        await cubit.load();
        repo.onSend = (_) async => const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Slow down',
            cause: TutorIssue(9514, retryAfterSeconds: 1),
          ),
        );
        await cubit.ask('Q');
        expect(cubit.state.coolingDown, isTrue);
        expect(TutorIssue.details(cubit.state.failure)!.isLimit, isFalse);
        await cubit.ask('Again');
        expect(repo.sent.length, 1);
        expect(repo.usageReads, greaterThanOrEqualTo(2));
        await Future<void>.delayed(const Duration(milliseconds: 1100));
        expect(cubit.state.canSend, isTrue);
      },
    );
    test(
      'reconnect recovers individual message and stale REST cannot replace done',
      () async {
        await cubit.load();
        await cubit.ask('Q');
        final result = Completer<Result<TutorMessage>>();
        repo.onMessage = (_) => result.future;
        realtime.add(const TutorConnection(true));
        expect(repo.messageReads, 1);
        realtime.add(
          const TutorDone(
            11,
            TutorMessageStatus.completed,
            'Final',
            conversationId: 1,
            citations: [],
            actions: [],
          ),
        );
        result.complete(Result.success(tutorMessage(11, content: 'Old')));
        await tutorTick();
        expect(cubit.state.messages.last.content, 'Final');
        expect(cubit.state.canSend, isTrue);
      },
    );
    test(
      'recovery has five second watchdog and bounded individual reads',
      () async {
        expect(cubit.watchdog, const Duration(seconds: 5));
        await cubit.close();
        cubit = TutorChatCubit(
          repo,
          realtime,
          conversationId: 1,
          watchdog: const Duration(milliseconds: 5),
          recoveryDelays: const [
            Duration(milliseconds: 5),
            Duration(milliseconds: 5),
          ],
        );
        repo.history = [tutorMessage(11)];
        await cubit.load();
        await tutorTick();
        expect(repo.messageReads, 2);
        expect(repo.reads, 1);
        expect(cubit.state.waiting, isTrue);
        await tutorTick();
        expect(repo.messageReads, 2);
      },
    );
    test(
      'foreign conversation event never schedules history refresh',
      () async {
        await cubit.load();
        realtime.add(
          const TutorDone(
            77,
            TutorMessageStatus.completed,
            'Foreign',
            conversationId: 2,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 600));
        expect(repo.reads, 1);
        expect(cubit.state.messages, isEmpty);
      },
    );
    test(
      'duplicate done does not reread usage or change final response',
      () async {
        await cubit.load();
        await cubit.ask('Q');
        const done = TutorDone(
          11,
          TutorMessageStatus.completed,
          'Final',
          conversationId: 1,
          citations: [],
          actions: [],
        );
        realtime.add(done);
        await tutorTick();
        final reads = repo.usageReads;
        realtime.add(done);
        await tutorTick();
        expect(repo.usageReads, reads);
        expect(cubit.state.messages.last.content, 'Final');
      },
    );
    test(
      'late recovery after logout never restores private messages',
      () async {
        repo.history = [tutorMessage(11)];
        await cubit.load();
        final result = Completer<Result<TutorMessage>>();
        repo.onMessage = (_) => result.future;
        final recovery = cubit.recover();
        repo.revision++;
        realtime.add(const TutorSessionEnded());
        result.complete(Result.success(tutorMessage(11, content: 'Private')));
        await recovery;
        expect(cubit.state.messages, isEmpty);
        expect(cubit.state.usage, isNull);
      },
    );
  });
}
