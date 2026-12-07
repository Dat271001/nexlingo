import 'dart:async';

import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/notifications/domain/notification_item.dart';
import 'package:nexlingo/features/notifications/domain/notification_repository.dart';
import 'package:nexlingo/features/notifications/domain/notification_target.dart';
import 'package:nexlingo/features/notifications/domain/push_gateway.dart';

const notificationFailure = AppFailure(
  code: AppErrorCode.networkUnavailable,
  message: 'fixture offline',
);
NotificationItem notification(
  int id, {
  bool read = false,
  String? refUrl,
  NotificationTarget? target,
}) => NotificationItem(
  id: id,
  title: 'Practice reminder $id',
  message: 'Your vocabulary review is ready.',
  read: read,
  createdAt: DateTime(2026, 10, 8),
  refUrl: refUrl,
  target: target,
);

class FakeNotificationRepository implements NotificationRepository {
  List<NotificationItem> items = [notification(1), notification(2, read: true)];
  final calls = <String>[];
  int count = 8, pages = 1;
  bool failLoad = false, failMutation = false, failRegister = false;
  Completer<Result<void>>? pendingMutation, pendingRegistration;
  Completer<Result<NotificationPageData>>? pendingLoad;
  Completer<Result<int>>? pendingCount;

  @override
  Future<Result<void>> registerToken(String accountId, String token) async {
    calls.add('register:$accountId:$token');
    return pendingRegistration?.future ??
        (failRegister
            ? const Result.failure(notificationFailure)
            : const Result.success(null));
  }

  @override
  Future<Result<void>> removeToken(String accountId, String token) async {
    calls.add('remove:$accountId:$token');
    return const Result.success(null);
  }

  @override
  Future<Result<NotificationPageData>> load(
    String accountId, {
    int page = 0,
  }) async {
    calls.add('load:$accountId:$page');
    return pendingLoad?.future ??
        (failLoad
            ? const Result.failure(notificationFailure)
            : Result.success(
                NotificationPageData(
                  items: items,
                  currentPage: page,
                  totalPages: pages,
                ),
              ));
  }

  @override
  Future<Result<int>> unreadCount(String accountId) async {
    calls.add('count:$accountId');
    return pendingCount?.future ?? Result.success(count);
  }

  @override
  Future<Result<void>> markRead(String accountId, int id) async {
    calls.add('read:$accountId:$id');
    return pendingMutation?.future ??
        (failMutation
            ? const Result.failure(notificationFailure)
            : const Result.success(null));
  }

  @override
  Future<Result<void>> markAllRead(String accountId) async {
    calls.add('all:$accountId');
    return pendingMutation?.future ??
        (failMutation
            ? const Result.failure(notificationFailure)
            : const Result.success(null));
  }
}

class FakePushGateway implements PushGateway {
  final presented = <PushNotice>[];
  @override
  Future<void> presentForeground(PushNotice notice) async =>
      presented.add(notice);
  final tokens = StreamController<String>.broadcast(sync: true);
  final messages = StreamController<PushNotice>.broadcast(sync: true);
  final taps = StreamController<PushNotice>.broadcast(sync: true);
  String? token = 'device-1';
  PushNotice? initial;
  bool permission = true, available = true;
  int initializations = 0;
  int permissionRequests = 0;
  Completer<bool>? pendingInitialization, pendingPermission;
  Completer<String?>? pendingToken;
  @override
  Future<bool> initialize() async {
    initializations++;
    return pendingInitialization?.future ?? available;
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return pendingPermission?.future ?? permission;
  }

  @override
  Future<String?> getToken() async => pendingToken?.future ?? token;
  @override
  Future<PushNotice?> initialMessage() async => initial;
  @override
  Stream<String> get tokenRefresh => tokens.stream;
  @override
  Stream<PushNotice> get foreground => messages.stream;
  @override
  Stream<PushNotice> get opened => taps.stream;
  Future<void> close() async {
    await tokens.close();
    await messages.close();
    await taps.close();
  }
}
