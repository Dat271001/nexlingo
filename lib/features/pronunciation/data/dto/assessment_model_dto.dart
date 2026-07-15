import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';

part 'assessment_model_dto.g.dart';

@JsonSerializable()
final class AssessmentModelDto {
  const AssessmentModelDto({
    required this.name,
    required this.version,
  });

  factory AssessmentModelDto.fromJson(Map<String, dynamic> json) =>
      _$AssessmentModelDtoFromJson(json);

  final String name;
  final String version;

  Map<String, dynamic> toJson() => _$AssessmentModelDtoToJson(this);

  AssessmentModel toEntity() {
    return AssessmentModel(
      name: name,
      version: version,
    );
  }
}
