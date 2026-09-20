import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class CacheStorage {
  Future<Map<String, dynamic>> read();
  Future<void> write(Map<String, dynamic> data);
}

final class PreferencesCacheStorage implements CacheStorage {
  static const _key = 'nexlingo.swr.v1';
  @override
  Future<Map<String, dynamic>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  @override
  Future<void> write(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    if (data.isEmpty) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, jsonEncode(data));
    }
  }
}

final class CacheCodec<T> {
  const CacheCodec({required this.encode, required this.decode});
  final Object? Function(T) encode;
  final T Function(Object?) decode;
}
