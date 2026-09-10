import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';

void main() {
  test('preserves unknown phoneme type raw value', () {
    final value = IpaPhonemeTypeValue.fromRaw('FUTURE_TYPE');

    expect(value.rawValue, 'FUTURE_TYPE');
    expect(value.backendValue, isNull);
  });

  test('maps known phoneme type to backend value', () {
    final value = IpaPhonemeTypeValue.fromRaw('VOWEL_MONO');

    expect(value.backendValue, 'VOWEL_MONO');
    expect(value.rawValue, 'VOWEL_MONO');
  });

  test('preserves unknown mastery status raw value', () {
    final value = IpaMasteryStatusValue.fromRaw('FUTURE_STATUS');

    expect(value.rawValue, 'FUTURE_STATUS');
    expect(value.backendValue, isNull);
  });
}
