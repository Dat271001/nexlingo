final class AuthenticatedUser {
  const AuthenticatedUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.role,
    this.provider,
    this.avatarUrl,
  });

  final String id;
  final String fullName;
  final String email;
  final String? role, provider, avatarUrl;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthenticatedUser &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            fullName == other.fullName &&
            email == other.email &&
            role == other.role &&
            provider == other.provider &&
            avatarUrl == other.avatarUrl;
  }

  @override
  int get hashCode =>
      Object.hash(id, fullName, email, role, provider, avatarUrl);
}
