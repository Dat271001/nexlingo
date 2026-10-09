import 'package:nexlingo/core/error/result.dart';

import 'notification_item.dart';

abstract interface class NotificationRepository {
  Future<Result<void>> registerToken(String accountId, String token);
  Future<Result<void>> removeToken(String accountId, String token);
  Future<Result<NotificationPageData>> load(String accountId, {int page = 0});
  Future<Result<int>> unreadCount(String accountId);
  Future<Result<void>> markRead(String accountId, int id);
  Future<Result<void>> markAllRead(String accountId);
}
