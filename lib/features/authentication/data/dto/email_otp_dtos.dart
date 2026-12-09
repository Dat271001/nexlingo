import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';

final class RegisterOtpResponseDto {
  const RegisterOtpResponseDto({
    required this.email,
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
  });
  final String email;
  final int expiresInSeconds, resendAfterSeconds;

  factory RegisterOtpResponseDto.fromJson(Map<String, dynamic> json) {
    final email = json['email'];
    if (email is! String || email.trim().isEmpty) {
      throw const FormatException('Missing challenge email');
    }
    return RegisterOtpResponseDto(
      email: email,
      expiresInSeconds: _seconds(json['expiresInSeconds']),
      resendAfterSeconds: _seconds(json['resendAfterSeconds'], allowZero: true),
    );
  }

  OtpChallenge toDomain() => OtpChallenge(
    email: email,
    expiresInSeconds: expiresInSeconds,
    resendAfterSeconds: resendAfterSeconds,
  );
}

final class VerifyResetOtpResponseDto {
  const VerifyResetOtpResponseDto(this.resetToken, this.expiresInSeconds);
  final String resetToken;
  final int expiresInSeconds;

  factory VerifyResetOtpResponseDto.fromJson(Map<String, dynamic> json) {
    final token = json['resetToken'];
    if (token is! String || token.trim().isEmpty) {
      throw const FormatException('Missing reset grant');
    }
    return VerifyResetOtpResponseDto(token, _seconds(json['expiresInSeconds']));
  }

  PasswordResetGrant toDomain() =>
      PasswordResetGrant(token: resetToken, expiresInSeconds: expiresInSeconds);
}

int _seconds(Object? value, {bool allowZero = false}) {
  if (value is! int ||
      value < (allowZero ? 0 : 1) ||
      value >
          (8640000000000000 - DateTime.now().millisecondsSinceEpoch) ~/ 1000) {
    throw const FormatException('Invalid challenge lifetime');
  }
  return value;
}
