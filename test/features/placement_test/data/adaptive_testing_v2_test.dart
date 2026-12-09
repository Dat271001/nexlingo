import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/final_assessment/data/final_test_complete_dto.dart';
import 'package:nexlingo/features/onboarding/data/dto/assessment_skill_result_dto.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/placement_test/data/placement_test_repository_impl.dart';
import 'package:nexlingo/features/placement_test/domain/entities/assessment_skill_result.dart';
import 'package:nexlingo/features/placement_test/presentation/bloc/placement_test_bloc.dart';

Map<String, dynamic> bayesianPlacementJson() => {
  'assessmentModel': 'BAYES_1PL_V1',
  'assessmentType': 'ADAPTIVE',
  'assessmentDisclaimer': 'Backend disclaimer',
  'cefrLevel': 'B1',
  'totalQuestions': 20,
  'correctAnswers': 10,
  'vocabScore': 62,
  'pronunciationScore': 83,
  'radarChartData': {'VOCABULARY': 62, 'PRONUNCIATION': 83},
  'skills': {
    'VOCABULARY': {
      'cefr': 'B1',
      'score': 62,
      'ability': 1100,
      'posteriorSd': 42.5,
      'answeredCount': 5.0,
      'cefrProbabilities': {'A2': .7, 'B1': .21, 'B2': .09},
    },
    'PRONUNCIATION': {'cefr': 'B2', 'score': 83},
  },
};

void main() {
  test(
    'nested placement metadata survives DTO roundtrip, domain and state',
    () {
      final dto = PlacementResultResponseDto.fromJson(bayesianPlacementJson());
      final roundTrip = PlacementResultResponseDto.fromJson(dto.toJson());
      final question = mapPlacementQuestion(
        PlacementQuestionResponseDto.fromJson({
          'testCompleted': true,
          'placementResult': roundTrip.toJson(),
        }),
      );
      final result = question.result!;
      expect(result.assessmentModel, 'BAYES_1PL_V1');
      expect(result.assessmentType, 'ADAPTIVE');
      expect(result.assessmentDisclaimer, 'Backend disclaimer');
      expect(result.cefrLevel, 'B1');
      expect(result.correctAnswers, 10);
      expect(result.vocabScore, 62);
      expect(result.radarChartData, {'VOCABULARY': 62, 'PRONUNCIATION': 83});
      final skill = result.skills['VOCABULARY']!;
      expect(skill.ability, 1100.0);
      expect(skill.posteriorSd, 42.5);
      expect(skill.answeredCount, 5);
      expect(skill.estimatedProbability, .21); // Not the largest map entry.
      expect(result.skills['PRONUNCIATION']!.ability, isNull);
      expect(result.skills['PRONUNCIATION']!.estimatedProbability, isNull);
      expect(
        PlacementTestState(
          status: PlacementTestStatus.result,
          result: result,
        ).copyWith(isRecording: false).result,
        same(result),
      );
    },
  );

  for (final model in [null, 'STAIRCASE', 'FUTURE_MODEL']) {
    test('legacy, skipped and future model remain optional: $model', () {
      final dto = PlacementResultResponseDto.fromJson({
        'assessmentModel': ?model,
        'assessmentType': 'SKIPPED',
        'skills': null,
      });
      expect(dto.assessmentModel, model);
      expect(dto.skills, isEmpty);
      expect(dto.vocabScore, isNull);
      final roundTrip = PlacementResultResponseDto.fromJson(dto.toJson());
      expect(roundTrip.assessmentModel, model);
      expect(roundTrip.assessmentType, 'SKIPPED');
    });
  }

  test('invalid optional metadata cannot break an otherwise valid result', () {
    final dto = PlacementResultResponseDto.fromJson({
      'cefrLevel': 'A2',
      'assessmentModel': 10,
      'skills': {
        'GRAMMAR': {
          'cefr': 'A2',
          'score': 62.0,
          'ability': double.nan,
          'posteriorSd': -1,
          'answeredCount': 2.5,
          'cefrProbabilities': {
            'A1': -.1,
            'A2': 1.1,
            'B1': double.infinity,
            'B2': '0.6',
            'C1': null,
            'C2': 0,
          },
        },
        'READING': null,
      },
    });
    expect(dto.assessmentModel, isNull);
    expect(dto.cefrLevel, 'A2');
    final skill = dto.skills['GRAMMAR']!.toDomain();
    expect(skill.score, 62);
    expect(skill.ability, isNull);
    expect(skill.posteriorSd, isNull);
    expect(skill.answeredCount, isNull);
    expect(skill.cefrProbabilities, {'C2': 0.0});
    expect(skill.estimatedProbability, isNull);
  });

  for (final probability in [
    null,
    -.1,
    1.1,
    double.nan,
    double.infinity,
    0.0,
    1.0,
    .62,
  ]) {
    test('probability is validated without normalization: $probability', () {
      final skill = AssessmentSkillResult(
        cefr: 'B1',
        cefrProbabilities: {'B1': ?probability},
      );
      expect(
        skill.estimatedProbability,
        probability != null &&
                probability.isFinite &&
                probability >= 0 &&
                probability <= 1
            ? probability
            : isNull,
      );
    });
  }

  test(
    'final skill list retains order and additive metrics, unlike placement map',
    () {
      final dto = FinalTestCompleteResponseDto.fromJson({
        'assessmentId': 8.0,
        'overallCefr': 'B1',
        'assessmentModel': 'BAYES_1PL_V1',
        'skills': [
          {'cefr': 'B1', 'score': 62, 'ability': 1120.5, 'posteriorSd': 40},
          null,
          {'cefr': 'B2', 'score': 83},
        ],
      });
      final result = FinalTestCompleteResponseDto.fromJson(
        dto.toJson(),
      ).toDomain();
      expect(result.assessmentId, 8);
      expect(result.overallCefr, 'B1');
      expect(result.assessmentModel, 'BAYES_1PL_V1');
      expect(result.skills, hasLength(3));
      expect(result.skills.first.ability, 1120.5);
      expect(result.skills.first.posteriorSd, 40.0);
      expect(result.skills.first.answeredCount, isNull);
      expect(result.skills.first.cefrProbabilities, isNull);
      expect(result.skills[1].score, isNull);
      expect(result.skills.last.score, 83);
    },
  );

  test(
    'absent and malformed optional final metadata preserves completion ID',
    () {
      for (final json in <Map<String, dynamic>>[
        {'assessmentId': 8},
        {'assessmentId': 8, 'assessmentModel': null, 'skills': null},
        {
          'assessmentId': 8,
          'assessmentModel': 'FUTURE',
          'skills': <String, dynamic>{},
        },
      ]) {
        final completion = FinalTestCompleteResponseDto.fromJson(
          json,
        ).toDomain();
        expect(completion.assessmentId, 8);
        expect(completion.skills, isEmpty);
      }
    },
  );

  test('optional skill numbers accept integers and decimals without zeros', () {
    for (final value in [42, 42.5]) {
      final dto = AssessmentSkillResultDto.fromJson({
        'ability': value,
        'posteriorSd': value,
      });
      expect(dto.ability, value.toDouble());
      expect(dto.posteriorSd, value.toDouble());
    }
    final empty = AssessmentSkillResultDto.fromJson({});
    expect(empty.ability, isNull);
    expect(empty.posteriorSd, isNull);
    expect(empty.answeredCount, isNull);
    expect(empty.cefrProbabilities, isNull);
  });
}
