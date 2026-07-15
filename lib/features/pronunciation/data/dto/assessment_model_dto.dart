import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';

part 'assessment_model_dto.g.dart';

@JsonSerializable()
final class AssessmentModelDto {
  const AssessmentModelDto({
    required this.name,
    required this.version,
    required this.dataFreezeVersion,
    required this.scoreMappingVersion,
  });

  factory AssessmentModelDto.fromJson(Map<String, dynamic> json) =>
      _$AssessmentModelDtoFromJson(json);

  final String name;
  final String version;
  final String dataFreezeVersion;
  final String scoreMappingVersion;

  Map<String, dynamic> toJson() => _$AssessmentModelDtoToJson(this);

  AssessmentModel toEntity() {
    return AssessmentModel(
      name: name,
      version: version,
      dataFreezeVersion: dataFreezeVersion,
      scoreMappingVersion: scoreMappingVersion,
    );
  }
}
