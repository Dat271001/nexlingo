import 'notification_target.dart';

final class PushNotice {
  const PushNotice({
    required this.id,
    this.refUrl,
    this.target,
    this.title,
    this.body,
    this.messageId,
  });
  final String id;
  final String? messageId;
  final String? refUrl;
  final String? title, body;
  final NotificationTarget? target;
}

abstract interface class PushGateway {
  Future<bool> initialize();
  Future<bool> requestPermission();
  Future<String?> getToken();
  Future<void> presentForeground(PushNotice notice);
  Stream<String> get tokenRefresh;
  Stream<PushNotice> get foreground;
  Stream<PushNotice> get opened;
  Future<PushNotice?> initialMessage();
}
