import 'package:nexlingo/features/placement_test/domain/entities/assessment_skill_result.dart';

String? assessmentText(Object? value) => value is String ? value : null;

double? _number(Object? value) =>
    value is num && value.isFinite ? value.toDouble() : null;

int? _count(Object? value) {
  final number = _number(value);
  return number != null && number >= 0 && number == number.truncateToDouble()
      ? number.toInt()
      : null;
}

final class AssessmentSkillResultDto {
  const AssessmentSkillResultDto({
    this.cefr,
    this.score,
    this.ability,
    this.posteriorSd,
    this.cefrProbabilities,
    this.answeredCount,
  });

  final String? cefr;
  final int? score;
  final double? ability, posteriorSd;
  final Map<String, double>? cefrProbabilities;
  final int? answeredCount;

  factory AssessmentSkillResultDto.fromJson(Map<String, dynamic> json) {
    final rawProbabilities = json['cefrProbabilities'];
    final probabilities = rawProbabilities is Map
        ? <String, double>{
            for (final entry in rawProbabilities.entries)
              if (entry.key is String)
                if (_number(entry.value) case final probability?)
                  if (probability >= 0 && probability <= 1)
                    entry.key as String: probability,
          }
        : null;
    final sd = _number(json['posteriorSd']);
    return AssessmentSkillResultDto(
      cefr: assessmentText(json['cefr']),
      score: _count(json['score']),
      ability: _number(json['ability']),
      posteriorSd: sd != null && sd >= 0 ? sd : null,
      cefrProbabilities: probabilities == null
          ? null
          : Map.unmodifiable(probabilities),
      answeredCount: _count(json['answeredCount']),
    );
  }

  Map<String, dynamic> toJson() => {
    'cefr': cefr,
    'score': score,
    'ability': ability,
    'posteriorSd': posteriorSd,
    'cefrProbabilities': cefrProbabilities,
    'answeredCount': answeredCount,
  };

  AssessmentSkillResult toDomain() => AssessmentSkillResult(
    cefr: cefr,
    score: score,
    ability: ability,
    posteriorSd: posteriorSd,
    cefrProbabilities: cefrProbabilities == null
        ? null
        : Map.unmodifiable(cefrProbabilities!),
    answeredCount: answeredCount,
  );
}

Map<String, AssessmentSkillResultDto> assessmentSkillsFromJson(Object? value) =>
    value is Map
    ? Map.unmodifiable({
        for (final entry in value.entries)
          if (entry.key is String && entry.value is Map<String, dynamic>)
            entry.key as String: AssessmentSkillResultDto.fromJson(
              entry.value as Map<String, dynamic>,
            ),
      })
    : const {};

Map<String, dynamic> assessmentSkillsToJson(
  Map<String, AssessmentSkillResultDto> skills,
) => skills.map((key, value) => MapEntry(key, value.toJson()));
