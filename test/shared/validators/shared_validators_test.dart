import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/validators/required_text_validator.dart';
import 'package:nexlingo/shared/validators/text_length_validator.dart';
import 'package:nexlingo/shared/validators/validation_result.dart';

void main() {
  group('RequiredTextValidator', () {
    test('rejects blank text and accepts trimmed text', () {
      expect(RequiredTextValidator.validate('   '), ValidationResult.empty);
      expect(
        RequiredTextValidator.validate(' Nexlingo '),
        ValidationResult.valid,
      );
    });
  });

  group('TextLengthValidator', () {
    test('validates minimum and maximum length', () {
      expect(
        TextLengthValidator.validate('abc', minLength: 4),
        ValidationResult.tooShort,
      );
      expect(
        TextLengthValidator.validate('abcdef', maxLength: 5),
        ValidationResult.tooLong,
      );
      expect(
        TextLengthValidator.validate('abcde', minLength: 4, maxLength: 6),
        ValidationResult.valid,
      );
    });
  });
}
