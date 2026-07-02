enum PasswordValidationError { empty, tooShort, missingLetter, missingNumber }

abstract final class PasswordValidator {
  static final RegExp _letterPattern = RegExp('[A-Za-z]');
  static final RegExp _numberPattern = RegExp(r'\d');

  static PasswordValidationError? validate(String value) {
    if (value.isEmpty) {
      return PasswordValidationError.empty;
    }
    if (value.length < 8) {
      return PasswordValidationError.tooShort;
    }
    if (!_letterPattern.hasMatch(value)) {
      return PasswordValidationError.missingLetter;
    }
    if (!_numberPattern.hasMatch(value)) {
      return PasswordValidationError.missingNumber;
    }
    return null;
  }
}
