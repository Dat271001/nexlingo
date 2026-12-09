import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/bloc/tutor_chat_cubit.dart';
import 'tutor_fakes.dart';

void main() {
  late FakeTutorRepository repo;
  late FakeTutorRealtime realtime;
  late TutorChatCubit cubit;
  setUp(() {
    repo = FakeTutorRepository();
    realtime = FakeTutorRealtime();
    var serial = 0;
    cubit = TutorChatCubit(
      repo,
      realtime,
      conversationId: 1,
      uuid: () => 'uuid-${++serial}',
    );
  });
  tearDown(() async {
    await cubit.close();
    await realtime.close();
  });
  test(
    'draft stays local until first valid send; double tap creates once',
    () async {
      await cubit.close();
      cubit = TutorChatCubit(repo, realtime, materialId: 17);
      final created = Completer<Result<TutorConversation>>();
      repo.onCreate = (materialId) {
        expect(materialId, 17);
        return created.future;
      };
      await cubit.load();
      cubit.setActive(false);
      cubit.setActive(true);
      realtime.add(const TutorConnection(true));
      await cubit.ask('   ');
      await cubit.ask('x' * 1001);
      expect(repo.creates, 0);
      expect(repo.reads, 0);
      expect(cubit.state.canSend, isTrue);
      final first = cubit.ask('First question');
      await cubit.ask('Second tap');
      expect(repo.creates, 1);
      expect(repo.sent, isEmpty);
      created.complete(Result.success(repo.current));
      await first;
      expect(repo.sent.single.content, 'First question');
      expect(cubit.state.conversation?.id, repo.current.id);
    },
  );
  test(
    'creation failure leaves draft usable; send retry reuses created conversation',
    () async {
      await cubit.close();
      cubit = TutorChatCubit(repo, realtime);
      const offline = AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'Offline',
      );
      repo.onCreate = (_) async => const Result.failure(offline);
      await cubit.load();
      await cubit.ask('My draft');
      expect(cubit.state.canSend, isTrue);
      expect(cubit.state.pending, isNull);
      expect(repo.sent, isEmpty);
      repo.onCreate = null;
      repo.onSend = (_) async => const Result.failure(offline);
      await cubit.ask('My draft');
      expect(cubit.state.uncertain, isTrue);
      repo.onSend = null;
      await cubit.retrySend();
      expect(repo.creates, 2);
      expect(repo.sent.first.clientMessageId, repo.sent.last.clientMessageId);
    },
  );
  test(
    'bounded history window still reaches older pages and returns to latest',
    () async {
      repo.history = [
        for (var id = 371; id <= 400; id++)
          tutorMessage(id, status: TutorMessageStatus.completed),
      ];
      await cubit.load();
      repo.onMessages = (before) async => Result.success(
        before == null
            ? repo.history
            : [
                for (var id = before - 30; id < before; id++)
                  tutorMessage(id, status: TutorMessageStatus.completed),
              ],
      );
      for (var i = 0; i < 11; i++) {
        await cubit.older();
      }
      expect(cubit.state.messages.length, 300);
      expect(cubit.state.messages.first.id, 41);
      expect(cubit.state.hasOlder, isTrue);
      expect(cubit.state.historyWindow, isTrue);
      expect(cubit.state.canSend, isFalse);
      await cubit.refresh(latest: true);
      expect(cubit.state.messages.last.id, 400);
      expect(cubit.state.historyWindow, isFalse);
      expect(cubit.state.canSend, isTrue);
    },
  );
  test(
    'reconnect after initial conversation failure does not access missing reducer',
    () async {
      repo.onConversation = () async => const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
      );
      await cubit.load();
      realtime.add(const TutorConnection(true));
      cubit.setActive(false);
      cubit.setActive(true);
      await tutorTick();
      expect(cubit.state.conversation, isNull);
      expect(repo.reads, 0);
    },
  );
  test(
    'history failure has retry and cannot appear as a new empty chat',
    () async {
      repo.onMessages = (_) async => const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
      );
      await cubit.load();
      expect(cubit.state.historyUnavailable, isTrue);
      expect(cubit.state.canSend, isFalse);
      repo.onMessages = null;
      await cubit.load();
      expect(cubit.state.historyUnavailable, isFalse);
      expect(cubit.state.canSend, isTrue);
    },
  );
  test(
    'uncertain send does not duplicate optimistic bubble through resume history',
    () async {
      await cubit.load();
      repo.onSend = (_) async => const Result.failure(
        AppFailure(code: AppErrorCode.timeout, message: 'Timeout'),
      );
      await cubit.ask('Question');
      final reads = repo.reads;
      await cubit.refresh();
      expect(repo.reads, reads);
      expect(cubit.state.pending!.content, 'Question');
    },
  );
  test(
    'another device terminal events coalesce into authoritative history',
    () async {
      await cubit.load();
      repo.history = [
        tutorMessage(
          21,
          content: 'Other device answer',
          status: TutorMessageStatus.completed,
        ),
      ];
      realtime.add(
        const TutorDone(
          21,
          TutorMessageStatus.completed,
          'Other device answer',
        ),
      );
      realtime.add(
        const TutorDone(
          22,
          TutorMessageStatus.completed,
          'Another conversation',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(repo.reads, 2);
      expect(cubit.state.messages.map((m) => m.id), [21]);
      expect(cubit.state.messages.single.content, 'Other device answer');
    },
  );
  test(
    'terminal clears bounded waiting immediately and does not keep polling',
    () async {
      await cubit.close();
      cubit = TutorChatCubit(
        repo,
        realtime,
        conversationId: 1,
        watchdog: const Duration(milliseconds: 10),
        recoveryDelays: const [Duration(milliseconds: 10)],
      );
      repo.history = [tutorMessage(11, content: 'Partial')];
      await cubit.load();
      await tutorTick();
      expect(cubit.state.waiting, isTrue);
      realtime.add(const TutorDone(11, TutorMessageStatus.completed, 'Final'));
      await tutorTick();
      expect(cubit.state.waiting, isFalse);
      final reads = repo.reads;
      await tutorTick();
      expect(repo.reads, reads);
    },
  );
  test(
    'older cursor retains current messages and stops at bounded history',
    () async {
      repo.history = [
        for (var id = 31; id <= 60; id++)
          tutorMessage(id, status: TutorMessageStatus.completed),
      ];
      await cubit.load();
      expect(cubit.state.hasOlder, isTrue);
      repo.onMessages = (before) async {
        expect(before, 31);
        return Result.success([
          for (var id = 1; id <= 30; id++)
            tutorMessage(id, status: TutorMessageStatus.completed),
        ]);
      };
      await cubit.older();
      expect(cubit.state.messages.length, 60);
      expect(cubit.state.messages.first.id, 1);
      expect(cubit.state.messages.last.id, 60);
    },
  );
  test(
    'send double tap, early done, ordered deltas and reconciliation',
    () async {
      await cubit.load();
      final work = Completer<Result<TutorSendReceipt>>();
      repo.onSend = (_) => work.future;
      final send = cubit.ask('Question');
      await cubit.ask('Double');
      realtime.add(const TutorDelta(11, 2, 'B'));
      realtime.add(const TutorDelta(11, 1, 'A'));
      realtime.add(
        const TutorDone(11, TutorMessageStatus.completed, 'AB final'),
      );
      work.complete(
        const Result.success(
          TutorSendReceipt(10, 11, TutorMessageStatus.streaming),
        ),
      );
      await send;
      await tutorTick();
      expect(repo.sent.length, 1);
      expect(cubit.state.messages.last.content, 'AB final');
      expect(cubit.state.canSend, isTrue);
    },
  );
  test(
    'timeout retry reuses UUID and payload, failed-answer retry uses new UUID',
    () async {
      await cubit.load();
      repo.onSend = (_) async => const Result.failure(
        AppFailure(code: AppErrorCode.timeout, message: 'private'),
      );
      await cubit.ask('Question');
      expect(cubit.state.uncertain, isTrue);
      expect(cubit.state.pending!.content, 'Question');
      repo.onSend = (_) async => const Result.success(
        TutorSendReceipt(10, 11, TutorMessageStatus.streaming),
      );
      await cubit.retrySend();
      expect(repo.sent[0].clientMessageId, repo.sent[1].clientMessageId);
      realtime.add(const TutorError(11, 9504, 'Partial'));
      await tutorTick();
      await cubit.retryAnswer(cubit.state.messages.last);
      expect(
        repo.sent.last.clientMessageId,
        isNot(repo.sent.first.clientMessageId),
      );
    },
  );
  test('terminal receipt without final content reconciles history', () async {
    await cubit.load();
    repo.history = [
      tutorMessage(
        10,
        role: TutorRole.user,
        content: 'Q',
        status: TutorMessageStatus.completed,
      ),
      tutorMessage(
        11,
        content: 'Cached final',
        status: TutorMessageStatus.completed,
      ),
    ];
    repo.onSend = (_) async => const Result.success(
      TutorSendReceipt(10, 11, TutorMessageStatus.completed),
    );
    await cubit.ask('Q');
    expect(cubit.state.messages.last.content, 'Cached final');
    expect(cubit.state.messages.length, 2);
  });
  test('bounded polling stops, background pauses, resume reads REST', () async {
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
    repo.history = [tutorMessage(11, content: 'Snapshot')];
    await cubit.load();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(cubit.state.waiting, isTrue);
    final reads = repo.reads;
    await tutorTick();
    expect(repo.reads, reads);
    cubit.setActive(false);
    realtime.add(const TutorDelta(11, 1, 'not appended'));
    await tutorTick();
    expect(repo.reads, reads);
    repo.history = [
      tutorMessage(11, content: 'Done', status: TutorMessageStatus.completed),
    ];
    cubit.setActive(true);
    await tutorTick();
    expect(cubit.state.messages.last.content, 'Done');
  });
  test('cancel reads authoritative terminal and keeps content', () async {
    await cubit.load();
    await cubit.ask('Question');
    repo.history = [
      tutorMessage(
        11,
        content: 'Partial',
        status: TutorMessageStatus.cancelled,
      ),
    ];
    await cubit.stop();
    expect(repo.cancels, 1);
    expect(cubit.state.messages.last.status, TutorMessageStatus.cancelled);
    expect(cubit.state.messages.last.content, 'Partial');
  });
  test(
    'document upload, READY event and summary share normal message flow',
    () async {
      await cubit.load();
      repo.doc = const TutorDocument(
        id: 70,
        title: 'Notes.pdf',
        conversationId: 1,
        status: TutorDocumentStatus.pending,
      );
      repo.file = TutorFile(
        name: 'Notes.pdf',
        size: 10,
        openRead: () => const Stream.empty(),
      );
      await cubit.attach();
      await cubit.summary(repo.doc);
      expect(repo.sent, isEmpty);
      repo.doc = const TutorDocument(
        id: 70,
        title: 'Notes.pdf',
        conversationId: 1,
        status: TutorDocumentStatus.ready,
      );
      realtime.add(const TutorDocumentChanged(70));
      await tutorTick();
      await cubit.summary(cubit.state.conversation!.attachments.single);
      expect(repo.sent.single.mode, TutorMessageMode.summary);
      expect(repo.sent.single.documentId, 70);
    },
  );
  test(
    'logout clears content and late requests cannot restore old account',
    () async {
      await cubit.load();
      final work = Completer<Result<TutorSendReceipt>>();
      repo.onSend = (_) => work.future;
      final send = cubit.ask('Private');
      repo.revision++;
      realtime.add(const TutorSessionEnded());
      work.complete(
        const Result.success(
          TutorSendReceipt(10, 11, TutorMessageStatus.streaming),
        ),
      );
      await send;
      expect(cubit.state.messages, isEmpty);
      expect(cubit.state.pending, isNull);
      expect(cubit.state.accessLost, isTrue);
    },
  );
}
