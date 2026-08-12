import 'dart:async';

class SessionExpirationNotifier {
  final StreamController<void> _controller = StreamController<void>.broadcast(
    sync: true,
  );
  bool _hasEmitted = false;

  Stream<void> get stream => _controller.stream;

  void notifyExpired() {
    if (_hasEmitted) {
      return;
    }
    _hasEmitted = true;
    _controller.add(null);
  }

  void reset() {
    _hasEmitted = false;
  }

  Future<void> dispose() {
    return _controller.close();
  }
}
