import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/authentication/domain/validators/email_validator.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';

void main() {
  group('EmailValidator', () {
    test('rejects empty and malformed values', () {
      expect(EmailValidator.validate(''), EmailValidationError.empty);
      expect(
        EmailValidator.validate('not-an-email'),
        EmailValidationError.invalid,
      );
      expect(EmailValidator.validate('person@example.com'), isNull);
    });
  });

  group('PasswordValidator', () {
    test('requires eight characters with letters and numbers', () {
      expect(PasswordValidator.validate(''), PasswordValidationError.empty);
      expect(
        PasswordValidator.validate('short1'),
        PasswordValidationError.tooShort,
      );
      expect(
        PasswordValidator.validate('password'),
        PasswordValidationError.missingNumber,
      );
      expect(
        PasswordValidator.validate('12345678'),
        PasswordValidationError.missingLetter,
      );
      expect(PasswordValidator.validate('English1'), isNull);
    });
  });
}
