final class OtpChallenge {
  const OtpChallenge({
    required this.email,
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
  });

  final String email;
  final int expiresInSeconds, resendAfterSeconds;
}

final class PasswordResetGrant {
  const PasswordResetGrant({
    required this.token,
    required this.expiresInSeconds,
  });
  final String token;
  final int expiresInSeconds;

  @override
  String toString() => 'PasswordResetGrant(redacted)';
}
