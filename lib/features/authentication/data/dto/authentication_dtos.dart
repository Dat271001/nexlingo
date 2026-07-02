import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';

final class LoginRequestDto {
  const LoginRequestDto({required this.email, required this.password});

  final String email;
  final String password;

  factory LoginRequestDto.fromJson(Map<String, Object?> json) {
    return LoginRequestDto(
      email: json['email']! as String,
      password: json['password']! as String,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{'email': email, 'password': password};
  }
}

final class RegisterRequestDto {
  const RegisterRequestDto({
    required this.fullName,
    required this.email,
    required this.password,
  });

  final String fullName;
  final String email;
  final String password;

  factory RegisterRequestDto.fromJson(Map<String, Object?> json) {
    return RegisterRequestDto(
      fullName: json['fullName']! as String,
      email: json['email']! as String,
      password: json['password']! as String,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'fullName': fullName,
      'email': email,
      'password': password,
    };
  }
}

final class VerifyOtpRequestDto {
  const VerifyOtpRequestDto({required this.challengeId, required this.otp});

  final String challengeId;
  final String otp;

  factory VerifyOtpRequestDto.fromJson(Map<String, Object?> json) {
    return VerifyOtpRequestDto(
      challengeId: json['challengeId']! as String,
      otp: json['otp']! as String,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{'challengeId': challengeId, 'otp': otp};
  }
}

final class ResendOtpRequestDto {
  const ResendOtpRequestDto({required this.challengeId});

  final String challengeId;

  factory ResendOtpRequestDto.fromJson(Map<String, Object?> json) {
    return ResendOtpRequestDto(challengeId: json['challengeId']! as String);
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{'challengeId': challengeId};
  }
}

final class UserDto {
  const UserDto({
    required this.id,
    required this.fullName,
    required this.email,
  });

  final String id;
  final String fullName;
  final String email;

  factory UserDto.fromJson(Map<String, Object?> json) {
    return UserDto(
      id: json['id']! as String,
      fullName: json['fullName']! as String,
      email: json['email']! as String,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{'id': id, 'fullName': fullName, 'email': email};
  }

  AuthenticatedUser toDomain() {
    return AuthenticatedUser(id: id, fullName: fullName, email: email);
  }
}

final class TokenPairDto {
  const TokenPairDto({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  factory TokenPairDto.fromJson(Map<String, Object?> json) {
    return TokenPairDto(
      accessToken: json['accessToken']! as String,
      refreshToken: json['refreshToken']! as String,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }

  TokenPair toDomain() {
    return TokenPair(accessToken: accessToken, refreshToken: refreshToken);
  }
}

final class AuthSessionDto {
  const AuthSessionDto({required this.user, required this.tokenPair});

  final UserDto user;
  final TokenPairDto tokenPair;

  factory AuthSessionDto.fromJson(Map<String, Object?> json) {
    return AuthSessionDto(
      user: UserDto.fromJson(json['user']! as Map<String, Object?>),
      tokenPair: TokenPairDto.fromJson(
        json['tokenPair']! as Map<String, Object?>,
      ),
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'user': user.toJson(),
      'tokenPair': tokenPair.toJson(),
    };
  }

  AuthSession toDomain() {
    return AuthSession(user: user.toDomain(), tokenPair: tokenPair.toDomain());
  }
}

final class OtpChallengeDto {
  const OtpChallengeDto({
    required this.challengeId,
    required this.email,
    required this.cooldownSeconds,
  });

  final String challengeId;
  final String email;
  final int cooldownSeconds;

  factory OtpChallengeDto.fromJson(Map<String, Object?> json) {
    return OtpChallengeDto(
      challengeId: json['challengeId']! as String,
      email: json['email']! as String,
      cooldownSeconds: json['cooldownSeconds']! as int,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'challengeId': challengeId,
      'email': email,
      'cooldownSeconds': cooldownSeconds,
    };
  }

  OtpChallenge toDomain() {
    return OtpChallenge(
      challengeId: challengeId,
      email: email,
      cooldownSeconds: cooldownSeconds,
    );
  }
}
