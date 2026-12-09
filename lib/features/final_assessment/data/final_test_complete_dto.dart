import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/onboarding/data/dto/assessment_skill_result_dto.dart';

final class FinalTestCompleteResponseDto {
  const FinalTestCompleteResponseDto({
    required this.assessmentId,
    this.overallCefr,
    this.assessmentModel,
    this.skills = const [],
  });

  final int assessmentId;
  final String? overallCefr, assessmentModel;
  final List<AssessmentSkillResultDto> skills;

  factory FinalTestCompleteResponseDto.fromJson(Map<String, dynamic> json) {
    final id = json['assessmentId'];
    if (id is! num || !id.isFinite || id <= 0 || id != id.truncateToDouble()) {
      throw const FormatException('Missing assessmentId');
    }
    final skills = json['skills'];
    return FinalTestCompleteResponseDto(
      assessmentId: id.toInt(),
      overallCefr: assessmentText(json['overallCefr']),
      assessmentModel: assessmentText(json['assessmentModel']),
      // Preserve array positions even when one optional result is malformed.
      skills: skills is List
          ? List.unmodifiable([
              for (final value in skills)
                value is Map<String, dynamic>
                    ? AssessmentSkillResultDto.fromJson(value)
                    : const AssessmentSkillResultDto(),
            ])
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'assessmentId': assessmentId,
    'overallCefr': overallCefr,
    'assessmentModel': assessmentModel,
    'skills': skills.map((skill) => skill.toJson()).toList(),
  };

  FinalAssessmentCompletion toDomain() => FinalAssessmentCompletion(
    assessmentId: assessmentId,
    overallCefr: overallCefr,
    assessmentModel: assessmentModel,
    skills: List.unmodifiable(skills.map((skill) => skill.toDomain())),
  );
}
