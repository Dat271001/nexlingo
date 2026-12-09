import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/notifications/domain/notification_item.dart';
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';

import 'notification_fakes.dart';

void main() {
  late FakeNotificationRepository repo;
  late NotificationCubit cubit;
  setUp(() {
    repo = FakeNotificationRepository();
    cubit = NotificationCubit(repo)..bindAccount('a');
  });
  tearDown(() => cubit.close());

  test('deferred badge starts once and never loads the inbox', () async {
    cubit.bindAccount('b', deferInitialCount: true);
    expect(repo.calls, isNot(contains('count:b')));
    await cubit.loadDeferredCount();
    await cubit.loadDeferredCount();
    expect(repo.calls.where((c) => c == 'count:b'), hasLength(1));
    expect(repo.calls.where((c) => c.startsWith('load:')), isEmpty);
  });

  test(
    'explicit badge refresh consumes deferral and logout cancels it',
    () async {
      cubit.bindAccount('b', deferInitialCount: true);
      await cubit.refreshCount();
      await cubit.loadDeferredCount();
      expect(repo.calls.where((c) => c == 'count:b'), hasLength(1));
      cubit.bindAccount('c', deferInitialCount: true);
      cubit.bindAccount(null);
      await cubit.loadDeferredCount();
      expect(repo.calls, isNot(contains('count:c')));
    },
  );

  test(
    'loads backend items and global count, not partial-list count',
    () async {
      await cubit.refresh();
      await cubit.refreshCount();
      expect(cubit.state.items.length, 2);
      expect(cubit.state.unreadCount, 8);
      expect(cubit.state.loaded, isTrue);
    },
  );
  test(
    'initial error is recoverable, refresh failure retains last good list',
    () async {
      repo.failLoad = true;
      await cubit.refresh();
      expect(cubit.state.loaded, isFalse);
      expect(cubit.state.errorVersion, 1);
      repo.failLoad = false;
      await cubit.refresh();
      repo.failLoad = true;
      await cubit.refresh();
      expect(cubit.state.items.length, 2);
      expect(cubit.state.errorVersion, 2);
      expect(cubit.state.loading, isFalse);
    },
  );
  test(
    'pagination deduplicates IDs and suppresses concurrent load-more',
    () async {
      repo.pages = 2;
      await cubit.refresh();
      repo.pendingLoad = Completer();
      final pending = cubit.loadMore();
      await cubit.loadMore();
      repo.pendingLoad!.complete(
        Result.success(
          NotificationPageData(
            items: [notification(2), notification(3)],
            currentPage: 1,
            totalPages: 2,
          ),
        ),
      );
      await pending;
      expect(cubit.state.items.map((item) => item.id), [1, 2, 3]);
      expect(cubit.state.hasMore, isFalse);
      expect(repo.calls.where((call) => call == 'load:a:1').length, 1);
    },
  );
  test(
    'read failure leaves item intact; success reads then refreshes count',
    () async {
      await cubit.refresh();
      repo.failMutation = true;
      expect(await cubit.markRead(cubit.state.items.first), isFalse);
      expect(cubit.state.items.first.read, isFalse);
      repo.failMutation = false;
      repo.count = 7;
      expect(await cubit.markRead(cubit.state.items.first), isTrue);
      await cubit.refreshCount();
      expect(cubit.state.items.first.read, isTrue);
      expect(cubit.state.unreadCount, 7);
    },
  );
  test(
    'read-all failure is not optimistic; success updates loaded items',
    () async {
      await cubit.refresh();
      repo.failMutation = true;
      await cubit.markAllRead();
      expect(cubit.state.items.first.read, isFalse);
      repo.failMutation = false;
      repo.count = 0;
      await cubit.markAllRead();
      await cubit.refreshCount();
      expect(cubit.state.items.every((item) => item.read), isTrue);
      expect(cubit.state.unreadCount, 0);
    },
  );
  test('mutations lock all other read actions until settled', () async {
    await cubit.refresh();
    repo.pendingMutation = Completer();
    final read = cubit.markRead(cubit.state.items.first);
    await cubit.markAllRead();
    expect(await cubit.markRead(cubit.state.items.first), isFalse);
    expect(cubit.state.readingId, 1);
    expect(repo.calls.where((c) => c.startsWith('read:')).length, 1);
    expect(repo.calls, isNot(contains('all:a')));
    repo.pendingMutation!.complete(const Result.failure(notificationFailure));
    await read;
    expect(cubit.state.mutating, isFalse);
  });
  test(
    'old account load/read responses cannot leak into replacement account',
    () async {
      repo.pendingLoad = Completer();
      final load = cubit.refresh();
      cubit.bindAccount('b');
      repo.pendingLoad!.complete(
        Result.success(
          NotificationPageData(
            items: [notification(9)],
            currentPage: 0,
            totalPages: 1,
          ),
        ),
      );
      await load;
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.loaded, isFalse);
      cubit.bindAccount(null);
      expect(cubit.state.unreadCount, 0);
    },
  );
  test('foreground refreshes inbox only when visible', () async {
    cubit.onForeground();
    expect(repo.calls.where((c) => c.startsWith('load:')), isEmpty);
    cubit.inboxVisible = true;
    cubit.onForeground();
    expect(repo.calls, contains('load:a:0'));
    await cubit.stream.firstWhere((state) => state.loaded);
  });
}
