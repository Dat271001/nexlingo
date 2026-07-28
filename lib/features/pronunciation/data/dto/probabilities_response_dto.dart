import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';

part 'probabilities_response_dto.freezed.dart';
part 'probabilities_response_dto.g.dart';

@freezed
abstract class ProbabilitiesResponseDto with _$ProbabilitiesResponseDto {
  const factory ProbabilitiesResponseDto({
    @JsonKey(name: 'WRONG') required double wrong,
    @JsonKey(name: 'NEARLY_CORRECT') required double nearlyCorrect,
    @JsonKey(name: 'CORRECT') required double correct,
  }) = _ProbabilitiesResponseDto;

  const ProbabilitiesResponseDto._();

  factory ProbabilitiesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ProbabilitiesResponseDtoFromJson(json);

  AssessmentProbabilities toEntity() {
    return AssessmentProbabilities(
      wrong: wrong,
      nearlyCorrect: nearlyCorrect,
      correct: correct,
    );
  }
}
