import 'package:nexlingo/shared/validators/validation_result.dart';

abstract final class RequiredTextValidator {
  static ValidationResult validate(String value) {
    return value.trim().isEmpty
        ? ValidationResult.empty
        : ValidationResult.valid;
  }
}
