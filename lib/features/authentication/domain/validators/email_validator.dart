enum EmailValidationError { empty, invalid }

abstract final class EmailValidator {
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static EmailValidationError? validate(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return EmailValidationError.empty;
    }
    if (!_emailPattern.hasMatch(normalized)) {
      return EmailValidationError.invalid;
    }
    return null;
  }
}
