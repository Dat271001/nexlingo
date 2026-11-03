import 'package:nexlingo/features/authentication/domain/entities/email_request_limit.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';

final class EmailOtpStatus {
  const EmailOtpStatus({
    required this.email,
    required this.expiresAt,
    required this.resendAt,
    this.blockedUntil,
  });
  factory EmailOtpStatus.start(OtpChallenge challenge, DateTime now) =>
      EmailOtpStatus(
        email: challenge.email,
        expiresAt: now.add(Duration(seconds: challenge.expiresInSeconds)),
        resendAt: now.add(Duration(seconds: challenge.resendAfterSeconds)),
      );

  final String email;
  final DateTime expiresAt, resendAt;
  final DateTime? blockedUntil;
  bool canVerify(DateTime now) =>
      now.isBefore(expiresAt) &&
      (blockedUntil == null || !now.isBefore(blockedUntil!));
  bool canResend(DateTime now) =>
      !now.isBefore(resendAt) &&
      (blockedUntil == null || !now.isBefore(blockedUntil!));

  EmailOtpStatus withLimit(Object? cause, DateTime now) {
    if (cause is EmailAuthError && (cause.code == 1013 || cause.code == 1014)) {
      return EmailOtpStatus(
        email: email,
        expiresAt: now,
        resendAt: resendAt,
        blockedUntil: blockedUntil,
      );
    }
    if (cause is! EmailRequestLimit) return this;
    final until = cause.retryAt ?? now.add(const Duration(seconds: 60));
    return EmailOtpStatus(
      email: email,
      expiresAt: expiresAt,
      resendAt: resendAt,
      blockedUntil: until,
    );
  }
}
