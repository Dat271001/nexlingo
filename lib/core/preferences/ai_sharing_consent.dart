import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An explicit choice is local to one account and one installation.
final class AiSharingConsent {
  AiSharingConsent(this._preferences);
  final SharedPreferences _preferences;
  final _pending = <String, Future<bool>>{};
  final _choices = <String, ValueNotifier<bool?>>{};

  String _key(String id) => 'privacy.aiSharing.v1.$id';

  ValueNotifier<bool?> _choice(String id) => _choices.putIfAbsent(
    id,
    () => ValueNotifier(_preferences.getBool(_key(id))),
  );

  ValueListenable<bool?> listen(String id) => _choice(id);

  bool? choice(String id) => _choice(id).value;

  Future<bool> request(
    String id,
    Future<bool?> Function() ask, {
    bool fromSettings = false,
  }) {
    final existing = choice(id);
    if (!fromSettings && existing != null) return Future.value(existing);
    return _pending.putIfAbsent(
      id,
      () => _decide(id, ask).whenComplete(() {
        _pending.remove(id);
      }),
    );
  }

  Future<bool> _decide(String id, Future<bool?> Function() ask) async {
    final decision = await ask();
    if (decision == null) return false;
    // A failed write must never grant access via the preferences memory cache.
    final current = _choice(id);
    current.value = false;
    if (!await _preferences.setBool(_key(id), decision)) {
      throw StateError('Could not persist AI sharing choice');
    }
    current.value = decision;
    return decision;
  }
}
