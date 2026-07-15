// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attempt_list_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttemptListResponseDto _$AttemptListResponseDtoFromJson(
        Map<String, dynamic> json) =>
    AttemptListResponseDto(
      items: (json['items'] as List<dynamic>)
          .map((e) => AttemptListItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      pageSize: (json['pageSize'] as num).toInt(),
      totalItems: (json['totalItems'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
    );

Map<String, dynamic> _$AttemptListResponseDtoToJson(
        AttemptListResponseDto instance) =>
    <String, dynamic>{
      'items': instance.items,
      'page': instance.page,
      'pageSize': instance.pageSize,
      'totalItems': instance.totalItems,
      'totalPages': instance.totalPages,
    };
