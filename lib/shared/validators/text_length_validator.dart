import 'package:nexlingo/shared/validators/validation_result.dart';

abstract final class TextLengthValidator {
  static ValidationResult validate(
    String value, {
    int? minLength,
    int? maxLength,
  }) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return ValidationResult.empty;
    }
    if (minLength != null && normalized.length < minLength) {
      return ValidationResult.tooShort;
    }
    if (maxLength != null && normalized.length > maxLength) {
      return ValidationResult.tooLong;
    }
    return ValidationResult.valid;
  }
}
