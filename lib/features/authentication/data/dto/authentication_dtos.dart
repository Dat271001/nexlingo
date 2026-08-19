import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';

part 'authentication_dtos.g.dart';

@JsonSerializable()
final class LoginRequestDto {
  const LoginRequestDto({required this.email, required this.password});

  final String email;
  final String password;

  factory LoginRequestDto.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$LoginRequestDtoToJson(this);
}

@JsonSerializable(createToJson: false)
final class RegisterRequestDto {
  const RegisterRequestDto({
    required this.fullName,
    required this.email,
    required this.password,
    this.phone,
  });

  final String fullName;
  final String email;
  final String password;

  final String? phone;

  factory RegisterRequestDto.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestDtoFromJson(json);

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'fullName': fullName,
      'email': email,
      'password': password,
    };
    final phone = this.phone?.trim();
    if (phone != null && phone.isNotEmpty) {
      json['phone'] = phone;
    }
    return json;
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

@JsonSerializable()
final class TokenPairDto {
  const TokenPairDto({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  factory TokenPairDto.fromJson(Map<String, dynamic> json) =>
      _$TokenPairDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TokenPairDtoToJson(this);

  TokenPair toDomain() {
    return TokenPair(accessToken: accessToken, refreshToken: refreshToken);
  }
}

@JsonSerializable()
final class AuthResponseDto {
  const AuthResponseDto({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.userId,
    required this.email,
    required this.fullName,
    required this.role,
    required this.provider,
    this.avatarUrl,
  });

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final int userId;
  final String email;
  final String fullName;
  final String role;
  final String provider;
  final String? avatarUrl;

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResponseDtoToJson(this);

  AuthSession toDomain() {
    return AuthSession(
      user: AuthenticatedUser(
        id: userId.toString(),
        fullName: fullName,
        email: email,
      ),
      tokenPair: TokenPair(
        accessToken: accessToken,
        refreshToken: refreshToken,
      ),
    );
  }
}

@JsonSerializable()
final class UserResponseDto {
  const UserResponseDto({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.provider,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.phone,
    this.avatarUrl,
    this.locale,
  });

  final int id;
  final String email;
  final String? phone;
  final String fullName;
  final String role;
  final String? avatarUrl;
  final String provider;
  final String? locale;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory UserResponseDto.fromJson(Map<String, dynamic> json) =>
      _$UserResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UserResponseDtoToJson(this);

  AuthenticatedUser toDomain() {
    return AuthenticatedUser(
      id: id.toString(),
      fullName: fullName,
      email: email,
    );
  }
}

@JsonSerializable()
final class ChangePasswordRequestDto {
  const ChangePasswordRequestDto({
    required this.oldPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  final String oldPassword;
  final String newPassword;
  final String confirmPassword;

  factory ChangePasswordRequestDto.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ChangePasswordRequestDtoToJson(this);
}

final class AuthSessionDto {
  const AuthSessionDto({required this.user, required this.tokenPair});

  final UserDto user;
  final TokenPairDto tokenPair;

  factory AuthSessionDto.fromJson(Map<String, Object?> json) {
    return AuthSessionDto(
      user: UserDto.fromJson(json['user']! as Map<String, Object?>),
      tokenPair: TokenPairDto.fromJson(
        json['tokenPair']! as Map<String, dynamic>,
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
