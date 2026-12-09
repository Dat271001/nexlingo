import 'package:connectivity_plus/connectivity_plus.dart';

/// A disconnected interface is sufficient to skip HTTP, but an interface being
/// present does not prove Internet access. Dio still owns transport failures.
final class BackendConnectivity {
  BackendConnectivity({Future<List<ConnectivityResult>> Function()? check})
    : _check = check ?? Connectivity().checkConnectivity;

  final Future<List<ConnectivityResult>> Function() _check;
  Future<bool>? _pending;

  /// Share only in-flight checks. Recheck on the next request after reconnecting;
  /// no timers, subscription, persisted offline state or automatic POST replay.
  Future<bool> canDispatch() =>
      _pending ??= _read().whenComplete(() => _pending = null);

  Future<bool> _read() async {
    try {
      final interfaces = await _check().timeout(const Duration(seconds: 1));
      return interfaces.isEmpty ||
          interfaces.any((value) => value != ConnectivityResult.none);
    } on Object {
      // Unknown platform state must not falsely block usable network access.
      return true;
    }
  }
}
