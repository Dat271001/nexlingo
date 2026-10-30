import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/data/dto/email_otp_dtos.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';

final class ApiResponseRegisterOtpDto {
  ApiResponseRegisterOtpDto.fromJson(Map<String, dynamic> json)
    : success = json['success'] == true,
      data = json['success'] == true && json['data'] is Map<String, dynamic>
          ? RegisterOtpResponseDto.fromJson(
              json['data'] as Map<String, dynamic>,
            )
          : null;
  final bool success;
  final RegisterOtpResponseDto? data;
  RegisterOtpResponseDto requireData() =>
      _requireData(success: success, data: data);
}

final class ApiResponseResetOtpDto {
  ApiResponseResetOtpDto.fromJson(Map<String, dynamic> json)
    : success = json['success'] == true,
      data = json['success'] == true && json['data'] is Map<String, dynamic>
          ? VerifyResetOtpResponseDto.fromJson(
              json['data'] as Map<String, dynamic>,
            )
          : null;
  final bool success;
  final VerifyResetOtpResponseDto? data;
  VerifyResetOtpResponseDto requireData() =>
      _requireData(success: success, data: data);
}

final class ApiResponseContractException implements Exception {
  const ApiResponseContractException(this.message);

  final String message;

  @override
  String toString() => 'ApiResponseContractException: $message';
}

final class ApiResponseAuthResponseDto {
  const ApiResponseAuthResponseDto({
    required this.success,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  final bool success;
  final String? message;
  final AuthResponseDto? data;
  final DateTime? timestamp;

  factory ApiResponseAuthResponseDto.fromJson(Map<String, dynamic> json) {
    final success = json['success'] is bool
        ? json['success'] as bool
        : json['code'] == 1000;
    if (!success) {
      final failure = OAuthFailure.fromBackendCode(
        json['code'] ?? json['errorCode'],
      );
      if (failure != null) throw failure;
    }
    return ApiResponseAuthResponseDto(
      success: success,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : AuthResponseDto.fromJson(json['data'] as Map<String, dynamic>),
      timestamp: json['timestamp'] == null
          ? null
          : DateTime.parse(json['timestamp'] as String),
    );
  }

  AuthResponseDto requireData() {
    return _requireData(success: success, data: data);
  }
}

final class ApiResponseUserResponseDto {
  const ApiResponseUserResponseDto({
    required this.success,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  final bool success;
  final String? message;
  final UserResponseDto? data;
  final DateTime? timestamp;

  factory ApiResponseUserResponseDto.fromJson(Map<String, dynamic> json) {
    return ApiResponseUserResponseDto(
      success: json['success'] as bool,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : UserResponseDto.fromJson(json['data'] as Map<String, dynamic>),
      timestamp: json['timestamp'] == null
          ? null
          : DateTime.parse(json['timestamp'] as String),
    );
  }

  UserResponseDto requireData() {
    return _requireData(success: success, data: data);
  }
}

final class ApiResponseTokenPairDto {
  const ApiResponseTokenPairDto(this.success, this.data);
  final bool success;
  final TokenPairDto? data;

  factory ApiResponseTokenPairDto.fromJson(Map<String, dynamic> json) =>
      ApiResponseTokenPairDto(
        json['success'] == true,
        json['data'] is Map<String, dynamic>
            ? TokenPairDto.fromJson(json['data'] as Map<String, dynamic>)
            : null,
      );

  TokenPairDto requireData() {
    final tokens = _requireData(success: success, data: data);
    if (tokens.accessToken.trim().isEmpty ||
        tokens.refreshToken.trim().isEmpty) {
      throw const ApiResponseContractException('Missing rotated tokens');
    }
    return tokens;
  }
}

final class ApiResponseVoidDto {
  const ApiResponseVoidDto({
    required this.success,
    required this.message,
    required this.timestamp,
  });

  final bool success;
  final String? message;
  final DateTime? timestamp;

  factory ApiResponseVoidDto.fromJson(Map<String, dynamic> json) {
    return ApiResponseVoidDto(
      success: json['success'] as bool,
      message: json['message'] as String?,
      timestamp: json['timestamp'] == null
          ? null
          : DateTime.parse(json['timestamp'] as String),
    );
  }

  void requireSuccess() {
    if (!success) {
      throw const ApiResponseContractException(
        'Backend API response declared failure',
      );
    }
  }
}

T _requireData<T>({required bool success, required T? data}) {
  if (!success) {
    throw const ApiResponseContractException(
      'Backend API response declared failure',
    );
  }
  if (data == null) {
    throw const ApiResponseContractException(
      'Backend API response omitted required data',
    );
  }
  return data;
}
