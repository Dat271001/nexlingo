import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_item_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';

part 'attempt_list_response_dto.freezed.dart';
part 'attempt_list_response_dto.g.dart';

@freezed
abstract class AttemptListResponseDto with _$AttemptListResponseDto {
  const factory AttemptListResponseDto({
    @Default(<AttemptListItemDto>[]) List<AttemptListItemDto> items,
    required int page,
    required int pageSize,
    required int totalItems,
    required int totalPages,
  }) = _AttemptListResponseDto;

  const AttemptListResponseDto._();

  factory AttemptListResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AttemptListResponseDtoFromJson(json);

  PronunciationAttemptPage toEntity() {
    return PronunciationAttemptPage(
      items: items.map((item) => item.toEntity()).toList(),
      page: page,
      pageSize: pageSize,
      totalItems: totalItems,
      totalPages: totalPages,
    );
  }
}
