enum PasswordValidationError { empty, tooShort, missingLetter, missingNumber }

abstract final class PasswordValidator {
  static final RegExp _newPasswordPattern = RegExp(
    r'^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*[@#$%^&+=!])(?=\S+$).{8,72}$',
  );

  static PasswordValidationError? validate(String value) {
    return validateNewPassword(value);
  }

  static PasswordValidationError? validateLoginCredential(String value) {
    if (value.isEmpty) {
      return PasswordValidationError.empty;
    }
    return null;
  }

  static PasswordValidationError? validateNewPassword(String value) {
    if (value.isEmpty) {
      return PasswordValidationError.empty;
    }
    if (value.length < 8) {
      return PasswordValidationError.tooShort;
    }
    if (!_newPasswordPattern.hasMatch(value)) {
      if (!RegExp(r'[0-9]').hasMatch(value)) {
        return PasswordValidationError.missingNumber;
      }
      return PasswordValidationError.missingLetter;
    }
    return null;
  }
}
