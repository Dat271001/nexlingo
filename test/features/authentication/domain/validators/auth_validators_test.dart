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
    test('keeps Login credentials separate from creation policy', () {
      expect(PasswordValidator.validateLoginCredential('legacy'), isNull);
      expect(PasswordValidator.validateNewPassword('legacy'), isNotNull);
    });

    test('matches the backend new-password policy', () {
      expect(
        PasswordValidator.validateNewPassword(''),
        PasswordValidationError.empty,
      );
      expect(
        PasswordValidator.validateNewPassword('short1!'),
        PasswordValidationError.tooShort,
      );
      expect(
        PasswordValidator.validateNewPassword('Password1'),
        PasswordValidationError.missingLetter,
      );
      expect(
        PasswordValidator.validateNewPassword('12345678!'),
        PasswordValidationError.missingLetter,
      );
      expect(
        PasswordValidator.validateNewPassword('Password 1!'),
        PasswordValidationError.missingLetter,
      );
      expect(
        PasswordValidator.validateNewPassword(
          'Aa1!bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
        ),
        PasswordValidationError.missingLetter,
      );
      expect(PasswordValidator.validateNewPassword('Password1!'), isNull);
    });
  });
}
