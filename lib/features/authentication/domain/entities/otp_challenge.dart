final class OtpChallenge {
  const OtpChallenge({
    required this.challengeId,
    required this.email,
    required this.cooldownSeconds,
  });

  final String challengeId;
  final String email;
  final int cooldownSeconds;
}
