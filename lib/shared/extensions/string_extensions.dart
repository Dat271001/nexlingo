extension StringExtensions on String {
  bool get isBlank => trim().isEmpty;

  bool get isNotBlank => !isBlank;

  String? get trimmedOrNull {
    final value = trim();
    return value.isEmpty ? null : value;
  }
}
