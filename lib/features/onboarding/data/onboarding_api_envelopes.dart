import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';

final class ApiResponseRoadmapProgressDto {
  const ApiResponseRoadmapProgressDto({required this.success, this.data});
  final bool success;
  final RoadmapProgressDto? data;
  factory ApiResponseRoadmapProgressDto.fromJson(Map<String, dynamic> json) =>
      ApiResponseRoadmapProgressDto(
        success: json['success'] as bool,
        data: json['data'] == null
            ? null
            : RoadmapProgressDto.fromJson(json['data'] as Map<String, dynamic>),
      );
  RoadmapProgressDto requireData() =>
      _requireData(success: success, data: data);
}

final class ApiResponseRoadmapGenerationStatusDto {
  const ApiResponseRoadmapGenerationStatusDto({
    required this.success,
    this.data,
  });
  final bool success;
  final RoadmapGenerationStatusDto? data;
  factory ApiResponseRoadmapGenerationStatusDto.fromJson(
    Map<String, dynamic> json,
  ) => ApiResponseRoadmapGenerationStatusDto(
    success: json['success'] as bool,
    data: json['data'] == null
        ? null
        : RoadmapGenerationStatusDto.fromJson(
            json['data'] as Map<String, dynamic>,
          ),
  );
  RoadmapGenerationStatusDto requireData() =>
      _requireData(success: success, data: data);
}

final class ApiResponseOnboardingRoadmapDto {
  const ApiResponseOnboardingRoadmapDto({required this.success, this.data});

  final bool success;
  final OnboardingRoadmapDto? data;

  factory ApiResponseOnboardingRoadmapDto.fromJson(Map<String, dynamic> json) =>
      ApiResponseOnboardingRoadmapDto(
        success: json['success'] as bool,
        data: json['data'] == null
            ? null
            : OnboardingRoadmapDto.fromJson(
                json['data'] as Map<String, dynamic>,
              ),
      );

  OnboardingRoadmapDto requireData() =>
      _requireData(success: success, data: data);
}

final class OnboardingApiResponseContractException implements Exception {
  const OnboardingApiResponseContractException(this.message);

  final String message;

  @override
  String toString() => 'OnboardingApiResponseContractException: $message';
}

final class ApiResponseOnboardingStatusResponseDto {
  const ApiResponseOnboardingStatusResponseDto({
    required this.success,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  final bool success;
  final String? message;
  final OnboardingStatusResponseDto? data;
  final DateTime? timestamp;

  factory ApiResponseOnboardingStatusResponseDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return ApiResponseOnboardingStatusResponseDto(
      success: json['success'] as bool,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : OnboardingStatusResponseDto.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
      timestamp: json['timestamp'] == null
          ? null
          : DateTime.parse(json['timestamp'] as String),
    );
  }

  OnboardingStatusResponseDto requireData() {
    return _requireData(success: success, data: data);
  }
}

final class ApiResponsePlacementQuestionResponseDto {
  const ApiResponsePlacementQuestionResponseDto({
    required this.success,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  final bool success;
  final String? message;
  final PlacementQuestionResponseDto? data;
  final DateTime? timestamp;

  factory ApiResponsePlacementQuestionResponseDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return ApiResponsePlacementQuestionResponseDto(
      success: json['success'] as bool,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : PlacementQuestionResponseDto.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
      timestamp: json['timestamp'] == null
          ? null
          : DateTime.parse(json['timestamp'] as String),
    );
  }

  PlacementQuestionResponseDto requireData() {
    return _requireData(success: success, data: data);
  }
}

final class ApiResponsePlacementResultResponseDto {
  const ApiResponsePlacementResultResponseDto({
    required this.success,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  final bool success;
  final String? message;
  final PlacementResultResponseDto? data;
  final DateTime? timestamp;

  factory ApiResponsePlacementResultResponseDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return ApiResponsePlacementResultResponseDto(
      success: json['success'] as bool,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : PlacementResultResponseDto.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
      timestamp: json['timestamp'] == null
          ? null
          : DateTime.parse(json['timestamp'] as String),
    );
  }

  PlacementResultResponseDto requireData() {
    return _requireData(success: success, data: data);
  }
}

final class ApiResponsePronunciationScoreResultDto {
  const ApiResponsePronunciationScoreResultDto({
    required this.success,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  final bool success;
  final String? message;
  final PronunciationScoreResultDto? data;
  final DateTime? timestamp;

  factory ApiResponsePronunciationScoreResultDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return ApiResponsePronunciationScoreResultDto(
      success: json['success'] as bool,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : PronunciationScoreResultDto.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
      timestamp: json['timestamp'] == null
          ? null
          : DateTime.parse(json['timestamp'] as String),
    );
  }

  PronunciationScoreResultDto requireData() {
    return _requireData(success: success, data: data);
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
      throw const OnboardingApiResponseContractException(
        'Backend API response declared failure',
      );
    }
  }
}

T _requireData<T>({required bool success, required T? data}) {
  if (!success) {
    throw const OnboardingApiResponseContractException(
      'Backend API response declared failure',
    );
  }
  if (data == null) {
    throw const OnboardingApiResponseContractException(
      'Backend API response omitted required data',
    );
  }
  return data;
}
