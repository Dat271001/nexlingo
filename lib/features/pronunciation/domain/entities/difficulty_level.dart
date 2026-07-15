enum DifficultyLevel {
  beginner,
  intermediate,
  advanced;

  static DifficultyLevel fromString(String value) {
    final normalized = value.toLowerCase();
    return switch (normalized) {
      'beginner' => DifficultyLevel.beginner,
      'intermediate' => DifficultyLevel.intermediate,
      'advanced' => DifficultyLevel.advanced,
      _ => throw ArgumentError('Unknown difficulty level: $value'),
    };
  }
}
