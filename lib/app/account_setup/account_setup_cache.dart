import 'dart:convert';

import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class AccountSetupSnapshot {
  const AccountSetupSnapshot({
    required this.backendOnboardingCompleted,
    required this.placementCompleted,
    required this.goalCompleted,
    required this.settingsCompleted,
    required this.completionAcknowledged,
    required this.cachedAt,
    this.nextStep,
    this.activePlacementSessionId,
  });

  final bool? backendOnboardingCompleted;
  final bool? placementCompleted;
  final bool? goalCompleted;
  final bool? settingsCompleted;
  final bool completionAcknowledged;
  final DateTime cachedAt;
  final String? nextStep;
  final int? activePlacementSessionId;

  bool get isHomeFastPathEligible => backendOnboardingCompleted == true;

  Map<String, Object> toJson() => <String, Object>{
    'nextStep': ?nextStep,
    'activePlacementSessionId': ?activePlacementSessionId,
    'backendOnboardingCompleted': ?backendOnboardingCompleted,
    'placementCompleted': ?placementCompleted,
    'goalCompleted': ?goalCompleted,
    'settingsCompleted': ?settingsCompleted,
    'completionAcknowledged': completionAcknowledged,
    'cachedAt': cachedAt.toIso8601String(),
  };

  static AccountSetupSnapshot? fromJson(Map<String, Object?> json) {
    final cachedAtRaw = json['cachedAt'];
    final cachedAt = cachedAtRaw is String
        ? DateTime.tryParse(cachedAtRaw)
        : null;
    if (cachedAt == null) return null;
    return AccountSetupSnapshot(
      backendOnboardingCompleted: json['backendOnboardingCompleted'] as bool?,
      placementCompleted: json['placementCompleted'] as bool?,
      goalCompleted: json['goalCompleted'] as bool?,
      settingsCompleted: json['settingsCompleted'] as bool?,
      completionAcknowledged: json['completionAcknowledged'] == true,
      cachedAt: cachedAt,
      nextStep: json['nextStep'] as String?,
      activePlacementSessionId: json['activePlacementSessionId'] as int?,
    );
  }
}

abstract interface class AccountSetupCache {
  static String? accountKeyFor(AuthenticatedUser user) {
    final id = user.id.trim();
    if (id.isNotEmpty) return 'id:$id';
    return null;
  }

  Future<AccountSetupSnapshot?> read(String accountKey);

  Future<void> write(String accountKey, AccountSetupSnapshot snapshot);

  Future<void> markCompletionAcknowledged(String accountKey);

  Future<void> clear(String accountKey);
}

final class SharedPreferencesAccountSetupCache implements AccountSetupCache {
  const SharedPreferencesAccountSetupCache(this._preferences);

  final SharedPreferences _preferences;

  @override
  Future<AccountSetupSnapshot?> read(String accountKey) async {
    final raw = _preferences.getString(_storageKey(accountKey));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      return AccountSetupSnapshot.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String accountKey, AccountSetupSnapshot snapshot) {
    return _preferences.setString(
      _storageKey(accountKey),
      jsonEncode(snapshot.toJson()),
    );
  }

  @override
  Future<void> markCompletionAcknowledged(String accountKey) async {
    final current = await read(accountKey);
    if (current == null || current.backendOnboardingCompleted != true) return;
    return write(
      accountKey,
      AccountSetupSnapshot(
        backendOnboardingCompleted: current.backendOnboardingCompleted,
        placementCompleted: current.placementCompleted,
        goalCompleted: current.goalCompleted,
        settingsCompleted: current.settingsCompleted,
        completionAcknowledged: true,
        cachedAt: DateTime.now().toUtc(),
        nextStep: current.nextStep,
        activePlacementSessionId: current.activePlacementSessionId,
      ),
    );
  }

  @override
  Future<void> clear(String accountKey) {
    return _preferences.remove(_storageKey(accountKey));
  }

  String _storageKey(String accountKey) {
    return '${StorageKeys.accountSetupCachePrefix}$accountKey';
  }
}
