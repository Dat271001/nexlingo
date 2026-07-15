import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_item_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';

part 'attempt_list_response_dto.g.dart';

@JsonSerializable()
final class AttemptListResponseDto {
  const AttemptListResponseDto({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.totalPages,
  });

  factory AttemptListResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AttemptListResponseDtoFromJson(json);

  final List<AttemptListItemDto> items;
  final int page;
  final int pageSize;
  final int totalItems;
  final int totalPages;

  Map<String, dynamic> toJson() => _$AttemptListResponseDtoToJson(this);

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
