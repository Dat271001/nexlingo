import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_learning_dtos.dart';

void main() {
  test('phoneme DTO accepts optional OpenAPI fields without throwing', () {
    final dto = IpaPhonemeResponseDto.fromJson(<String, Object?>{
      'id': 7,
      'symbol': '/ae/',
    });

    expect(dto.id, 7);
    expect(dto.symbol, '/ae/');
    expect(dto.nameVi, isNull);
  });

  test('practice result DTO accepts missing optional score metrics', () {
    final dto = PronunciationResultResponseDto.fromJson(<String, Object?>{
      'phonemes': <Object?>[],
    });

    expect(dto.overallScore, isNull);
    expect(dto.phonemes, isEmpty);
  });
}
