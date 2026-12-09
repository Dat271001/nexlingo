enum LearningEngine { vocabulary, pronunciation, speaking, exercise }

/// Wire identifiers are open-ended; only supported engines have capabilities.
final class LearningModuleType {
  const LearningModuleType._(this.code);

  factory LearningModuleType.fromApi(String? value) {
    final code = value?.trim().toUpperCase() ?? '';
    return _aliases[code] ?? LearningModuleType._(code);
  }

  static const vocabulary = LearningModuleType._('VOCABULARY');
  static const pronunciation = LearningModuleType._('PRONUNCIATION');
  static const speaking = LearningModuleType._('SPEAKING');
  static const reading = LearningModuleType._('READING');
  static const listening = LearningModuleType._('LISTENING');
  static const grammar = LearningModuleType._('GRAMMAR');
  static const unknown = LearningModuleType._('');

  static const _aliases = {'IPA_PRONUNCIATION': pronunciation};
  static const engines = <String, LearningEngine>{
    'VOCABULARY': LearningEngine.vocabulary,
    'PRONUNCIATION': LearningEngine.pronunciation,
    'SPEAKING': LearningEngine.speaking,
    'READING': LearningEngine.exercise,
    'LISTENING': LearningEngine.exercise,
    'GRAMMAR': LearningEngine.exercise,
  };

  final String code;
  LearningEngine? get engine => engines[code];
  bool get supported => engine != null;

  @override
  bool operator ==(Object other) =>
      other is LearningModuleType && other.code == code;
  @override
  int get hashCode => code.hashCode;
}
