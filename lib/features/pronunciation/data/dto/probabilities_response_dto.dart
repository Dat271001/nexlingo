import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_probabilities.dart';

part 'probabilities_response_dto.g.dart';

@JsonSerializable()
final class ProbabilitiesResponseDto {
  const ProbabilitiesResponseDto({
    required this.wrong,
    required this.nearlyCorrect,
    required this.correct,
  });

  factory ProbabilitiesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ProbabilitiesResponseDtoFromJson(json);

  @JsonKey(name: 'WRONG')
  final double wrong;
  @JsonKey(name: 'NEARLY_CORRECT')
  final double nearlyCorrect;
  @JsonKey(name: 'CORRECT')
  final double correct;

  Map<String, dynamic> toJson() => _$ProbabilitiesResponseDtoToJson(this);

  AssessmentProbabilities toEntity() {
    return AssessmentProbabilities(
      wrong: wrong,
      nearlyCorrect: nearlyCorrect,
      correct: correct,
    );
  }
}
