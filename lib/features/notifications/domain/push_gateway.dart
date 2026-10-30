import 'notification_target.dart';

final class PushNotice {
  const PushNotice({required this.id, this.refUrl, this.target});
  final String id;
  final String? refUrl;
  final NotificationTarget? target;
}

abstract interface class PushGateway {
  Future<bool> initialize();
  Future<bool> requestPermission();
  Future<String?> getToken();
  Stream<String> get tokenRefresh;
  Stream<PushNotice> get foreground;
  Stream<PushNotice> get opened;
  Future<PushNotice?> initialMessage();
}
