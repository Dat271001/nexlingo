enum ValidationResult {
  valid,
  empty,
  tooShort,
  tooLong,
  invalid;

  bool get isValid => this == ValidationResult.valid;
}
