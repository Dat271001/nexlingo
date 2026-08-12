import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';

part 'assessment_model_dto.freezed.dart';
part 'assessment_model_dto.g.dart';

@freezed
abstract class AssessmentModelDto with _$AssessmentModelDto {
  const factory AssessmentModelDto({
    required String name,
    required String version,
    required String dataFreezeVersion,
    required String scoreMappingVersion,
  }) = _AssessmentModelDto;

  const AssessmentModelDto._();

  factory AssessmentModelDto.fromJson(Map<String, dynamic> json) =>
      _$AssessmentModelDtoFromJson(json);

  AssessmentModel toEntity() {
    return AssessmentModel(
      name: name,
      version: version,
      dataFreezeVersion: dataFreezeVersion,
      scoreMappingVersion: scoreMappingVersion,
    );
  }
}
