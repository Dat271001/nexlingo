import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/chat/presentation/chat_inbox_cubit.dart';
import 'package:nexlingo/features/premium/domain/billing_models.dart';

import '../premium/billing_fakes.dart';
import 'chat_fakes.dart';

void main() {
  test(
    'former subscribers may open history only when the chat API permits it',
    () async {
      final repository = ChatFake()..allowHistory = true;
      final realtime = ChatRealtimeFake();
      final billing = FakeBillingRepository([])
        ..plan = BillingPlan.values.firstWhere((p) => p != BillingPlan.proMax);
      final inbox = ChatInboxCubit(repository, realtime, billing: billing)
        ..bind('56', role: 'STUDENT');
      expect(inbox.canCreateGroup, isFalse);
      expect((await inbox.canOpenInbox()).dataOrNull, isTrue);
      expect((await inbox.canEnter()).dataOrNull, isFalse);
      repository.allowHistory = false;
      expect((await inbox.canOpenInbox()).dataOrNull, isFalse);
      inbox.bind('77', role: 'TEACHER');
      expect(inbox.canCreateGroup, isTrue);
      expect((await inbox.canOpenInbox()).dataOrNull, isTrue);
      await inbox.close();
      await realtime.dispose();
    },
  );

  test(
    'clear handles duplicates, failure and a stale page without removing contacts',
    () async {
      final repository = ChatFake()..pendingClear = Completer();
      final realtime = ChatRealtimeFake();
      final inbox = ChatInboxCubit(repository, realtime)..bind('56');
      await inbox.load();
      await inbox.loadContacts();
      final pending = inbox.clearConversation(1);
      expect(await inbox.clearConversation(1), isFalse);
      expect(repository.clearedIds, [1]);
      repository.pendingClear!.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.server, message: 'failed'),
        ),
      );
      expect(await pending, isFalse);
      expect(inbox.state.conversations.single.id, 1);
      repository.pendingClear = null;
      repository.pendingList = Completer();
      final oldPage = inbox.load();
      expect(await inbox.clearConversation(1), isTrue);
      repository.pendingList!.complete(
        const Result.success(ChatPage([chatConversation], 0, 1)),
      );
      await oldPage;
      expect(inbox.state.conversations, isEmpty);
      expect(inbox.state.threads.single.contact?.counterpartId, 15);
      expect(inbox.state.threads.single.conversation, isNull);
      repository.pendingList = null;
      repository.listedConversations = [chatConversation];
      await inbox.load();
      expect(inbox.state.conversations.single.id, 1);
      await inbox.close();
      await realtime.dispose();
    },
  );

  test(
    'a clear completed after switching accounts cannot remove a new account thread',
    () async {
      final repository = ChatFake()..pendingClear = Completer();
      final realtime = ChatRealtimeFake();
      final inbox = ChatInboxCubit(repository, realtime)..bind('56');
      await inbox.load();
      final clear = inbox.clearConversation(1);
      inbox.bind('57');
      await inbox.load();
      repository.pendingClear!.complete(const Result.success(null));
      expect(await clear, isFalse);
      expect(inbox.state.conversations.single.id, 1);
      await inbox.close();
      await realtime.dispose();
    },
  );
  test(
    'inbox preserves backend order rather than sorting names, IDs or timestamps',
    () {
      final state = ChatInboxState(
        conversations: [
          ChatConversation(
            id: 20,
            counterpartId: 42,
            counterpartName: 'Zack',
            lastMessageAt: DateTime(2020),
          ),
          ChatConversation(
            id: 1,
            counterpartId: 15,
            counterpartName: 'Aaron',
            lastMessageAt: DateTime(2030),
          ),
        ],
      );
      expect(state.threads.map((thread) => thread.counterpartId), [42, 15]);
    },
  );
  test(
    'one thread per teacher, backend conversations first, new teachers appended',
    () {
      const emma = ChatConversation(
        id: 2,
        counterpartId: 42,
        counterpartName: 'Emma',
        canSend: true,
      );
      const state = ChatInboxState(
        conversations: [emma, chatConversation, chatConversation],
        contacts: [
          ChatContact(
            counterpartId: 15,
            fullName: 'John',
            courseNames: ['Course A', 'Course B'],
            canChat: true,
          ),
          ChatContact(counterpartId: 42, fullName: 'Emma', canChat: true),
          ChatContact(counterpartId: 77, fullName: 'Michael', canChat: true),
          ChatContact(counterpartId: 77, fullName: 'Michael', canChat: true),
        ],
      );
      expect(state.threads.map((t) => t.counterpartId), [42, 15, 77]);
      expect(state.threads[1].conversation?.id, 1);
      expect(state.threads[1].contact?.courseNames, ['Course A', 'Course B']);
    },
  );

  for (final plan in BillingPlan.values) {
    test('entry gate uses backend current plan: ${plan.value}', () async {
      final repository = ChatFake(), realtime = ChatRealtimeFake();
      final events = <String>[];
      final billing = FakeBillingRepository(events)..plan = plan;
      final inbox = ChatInboxCubit(repository, realtime, billing: billing)
        ..bind('56');
      expect((await inbox.canEnter()).dataOrNull, plan == BillingPlan.proMax);
      expect(events, ['plan']);
      expect(repository.contactsCalls, 0);
      expect(repository.openCalls, 0);
      await inbox.close();
      await realtime.dispose();
    });
  }

  test('network failure is not converted into an insufficient plan', () async {
    final realtime = ChatRealtimeFake();
    final billing = FakeBillingRepository([])
      ..planResult = const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
      );
    final inbox = ChatInboxCubit(ChatFake(), realtime, billing: billing)
      ..bind('56');
    expect(
      (await inbox.canEnter()).failureOrNull?.code,
      AppErrorCode.networkUnavailable,
    );
    await inbox.close();
    await realtime.dispose();
  });

  test(
    'plan reads are single-flight and late results cannot cross accounts',
    () async {
      final realtime = ChatRealtimeFake(), billing = _PendingBilling();
      final inbox = ChatInboxCubit(ChatFake(), realtime, billing: billing)
        ..bind('56');
      final first = inbox.canEnter(), second = inbox.canEnter();
      expect(identical(first, second), isTrue);
      inbox.bind('57');
      billing.gate.complete(const Result.success(BillingPlan.proMax));
      expect((await first).failureOrNull?.code, AppErrorCode.sessionExpired);
      expect((await second).isFailure, isTrue);
      await inbox.close();
      await realtime.dispose();
    },
  );

  test(
    'legacy gate maps backend plan requirement to upgrade, not an error',
    () async {
      final repository = ChatFake()
        ..contactsResult = const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Plan required',
            cause: ChatIssue(9451),
          ),
        );
      final realtime = ChatRealtimeFake();
      final inbox = ChatInboxCubit(repository, realtime)..bind('56');
      expect((await inbox.canEnter()).dataOrNull, isFalse);
      await inbox.close();
      await realtime.dispose();
    },
  );

  test(
    'loading teachers does not create conversations or fetch histories',
    () async {
      final repository = ChatFake(), realtime = ChatRealtimeFake();
      final inbox = ChatInboxCubit(repository, realtime)..bind('56');
      await inbox.load();
      await inbox.loadContacts();
      await inbox.loadContacts();
      expect(inbox.state.threads, hasLength(1));
      expect(repository.contactsCalls, 1);
      expect(repository.openCalls, 0);
      expect(repository.cursors, isEmpty);
      await inbox.close();
      await realtime.dispose();
    },
  );

  test(
    'known pair opens without another POST, read-only history is preserved',
    () async {
      final repository = ChatFake(), realtime = ChatRealtimeFake();
      final inbox = ChatInboxCubit(repository, realtime)..bind('56');
      final result = await inbox.openThread(
        ChatThread(conversation: chatConversation.readOnly()),
      );
      expect(result.dataOrNull?.id, 1);
      expect(result.dataOrNull?.canSend, isFalse);
      expect(repository.openCalls, 0);
      await inbox.close();
      await realtime.dispose();
    },
  );

  test('contact plan requirement never creates a conversation', () async {
    final repository = ChatFake(), realtime = ChatRealtimeFake();
    final inbox = ChatInboxCubit(repository, realtime)..bind('56');
    final result = await inbox.openThread(
      const ChatThread(
        contact: ChatContact(
          counterpartId: 15,
          fullName: 'John',
          cannotChatReason: 'PLAN_REQUIRED',
        ),
      ),
    );
    expect((result.failureOrNull?.cause as ChatIssue).code, 9451);
    expect(repository.openCalls, 0);
    await inbox.close();
    await realtime.dispose();
  });

  for (final plan in BillingPlan.values) {
    test(
      'course teacher checks actual ${plan.value} entitlement before contacts',
      () async {
        final repository = ChatFake();
        final realtime = ChatRealtimeFake();
        final events = <String>[];
        final inbox = ChatInboxCubit(
          repository,
          realtime,
          billing: FakeBillingRepository(events)..plan = plan,
        )..bind('56');
        final result = await inbox.courseTeacher(15);
        expect(events, ['plan']);
        if (plan == BillingPlan.proMax) {
          expect(result.dataOrNull?.counterpartId, 15);
          expect(repository.contactsRefreshes, [true]);
        } else {
          expect((result.failureOrNull?.cause as ChatIssue).code, 9451);
          expect(repository.contactsCalls, 0);
        }
        expect(repository.openCalls, 0);
        await inbox.close();
        await realtime.dispose();
      },
    );
  }

  test(
    'course teacher resolves exact ID, never first contact or matching name',
    () async {
      final repository = ChatFake()
        ..contactsResult = const Result.success([
          ChatContact(counterpartId: 42, fullName: 'John Smith', canChat: true),
          ChatContact(
            counterpartId: 15,
            fullName: 'Responsible teacher',
            canChat: true,
          ),
        ]);
      final realtime = ChatRealtimeFake();
      final inbox = ChatInboxCubit(
        repository,
        realtime,
        billing: FakeBillingRepository([])..plan = BillingPlan.proMax,
      )..bind('56');
      expect(
        (await inbox.courseTeacher(15)).dataOrNull?.fullName,
        'Responsible teacher',
      );
      expect((await inbox.courseTeacher(77)).isFailure, isTrue);
      expect((await inbox.courseTeacher(null)).isFailure, isTrue);
      expect(repository.openCalls, 0);
      await inbox.close();
      await realtime.dispose();
    },
  );

  test(
    'course teacher plan network failure is not mapped to upgrade',
    () async {
      final repository = ChatFake(), realtime = ChatRealtimeFake();
      final billing = FakeBillingRepository([])
        ..planResult = const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
        );
      final inbox = ChatInboxCubit(repository, realtime, billing: billing)
        ..bind('56');
      expect(
        (await inbox.courseTeacher(15)).failureOrNull?.code,
        AppErrorCode.networkUnavailable,
      );
      expect(repository.contactsCalls, 0);
      expect(repository.openCalls, 0);
      await inbox.close();
      await realtime.dispose();
    },
  );

  test(
    'new teacher opens only its pair and rejects mismatched response',
    () async {
      final repository = ChatFake()
        ..openResult = const Result.success(
          ChatConversation(id: 2, counterpartId: 42, counterpartName: 'Other'),
        );
      final realtime = ChatRealtimeFake();
      final inbox = ChatInboxCubit(repository, realtime)..bind('56');
      final result = await inbox.openThread(
        const ChatThread(
          contact: ChatContact(
            counterpartId: 15,
            fullName: 'John',
            canChat: true,
          ),
        ),
      );
      expect(repository.openedCounterpartIds, [15]);
      expect(result.failureOrNull?.code, AppErrorCode.parsing);
      await inbox.close();
      await realtime.dispose();
    },
  );
}

class _PendingBilling extends FakeBillingRepository {
  _PendingBilling() : super([]);
  final gate = Completer<Result<BillingPlan>>();
  @override
  Future<Result<BillingPlan>> currentPlan() => gate.future;
}
