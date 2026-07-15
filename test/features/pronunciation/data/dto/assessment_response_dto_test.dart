import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/assessment_response_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

void main() {
  test('maps complete AssessmentResponse from OpenAPI fields', () {
    final dto = AssessmentResponseDto.fromJson(const <String, dynamic>{
      'attemptId': 'b80aaf50-931e-41a1-a4f4-2a36a1da82ab',
      'targetText': 'Hello world',
      'score': 91,
      'classification': 'CORRECT',
      'confidence': 0.86,
      'probabilities': <String, dynamic>{
        'WRONG': 0.01,
        'NEARLY_CORRECT': 0.13,
        'CORRECT': 0.86,
      },
      'model': <String, dynamic>{
        'name': 'wav2vec2-pronunciation',
        'version': 'wav2vec2-pronunciation-v1',
        'dataFreezeVersion': 'data-freeze-v1',
        'scoreMappingVersion': 'score-mapping-v1',
      },
      'createdAt': '2026-07-15T13:32:09.487152Z',
    });

    final entity = dto.toEntity();

    expect(entity.attemptId, 'b80aaf50-931e-41a1-a4f4-2a36a1da82ab');
    expect(entity.classification, PronunciationClassification.correct);
    expect(entity.probabilities.wrong, 0.01);
    expect(entity.probabilities.nearlyCorrect, 0.13);
    expect(entity.probabilities.correct, 0.86);
    expect(entity.model.dataFreezeVersion, 'data-freeze-v1');
    expect(entity.model.scoreMappingVersion, 'score-mapping-v1');
  });
}
