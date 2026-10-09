final class PushNotice {
  const PushNotice({required this.id, this.refUrl});
  final String id;
  final String? refUrl;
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
