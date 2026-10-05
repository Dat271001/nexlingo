/// Secure identity and coarse auth state. Detailed steps are never persisted here.
final class SessionSnapshot {
  const SessionSnapshot({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.updatedAt,
    this.role,
    this.provider,
    this.avatarUrl,
    this.onboardingCompleted,
    this.hasOnboardingStatus = true,
  });

  final String userId, fullName, email;
  final String? role, provider, avatarUrl;
  final bool? onboardingCompleted;
  final bool hasOnboardingStatus;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
    'userId': userId,
    'fullName': fullName,
    'email': email,
    'role': role,
    'provider': provider,
    'avatarUrl': avatarUrl,
    'onboardingCompleted': onboardingCompleted,
    'authContractVersion': 2,
    'hasOnboardingStatus': hasOnboardingStatus,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  static SessionSnapshot? fromJson(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    try {
      final id = value['userId'] as String;
      if (id.trim().isEmpty) return null;
      return SessionSnapshot(
        userId: id,
        fullName: value['fullName'] as String,
        email: value['email'] as String,
        role: value['role'] as String?,
        provider: value['provider'] as String?,
        avatarUrl: value['avatarUrl'] as String?,
        onboardingCompleted: value['onboardingCompleted'] as bool?,
        hasOnboardingStatus:
            value['authContractVersion'] == 2 &&
            value['hasOnboardingStatus'] == true,
        updatedAt: DateTime.parse(value['updatedAt'] as String),
      );
    } catch (_) {
      return null;
    }
  }
}
