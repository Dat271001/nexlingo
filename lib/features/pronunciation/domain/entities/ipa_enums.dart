final class UnknownEnumValue<T> {
  const UnknownEnumValue(this.rawValue);

  final String rawValue;
}

sealed class IpaPhonemeTypeValue {
  const IpaPhonemeTypeValue();

  factory IpaPhonemeTypeValue.fromRaw(String? rawValue) {
    switch (rawValue) {
      case 'VOWEL_MONO':
      case 'VOWEL_DIPH':
      case 'CONSONANT':
      case 'SPECIAL':
        return _KnownIpaPhonemeTypeValue(rawValue!);
      default:
        return _UnknownIpaPhonemeTypeValue(rawValue);
    }
  }

  String? get backendValue;
  String? get rawValue;
}

final class _UnknownIpaPhonemeTypeValue extends IpaPhonemeTypeValue {
  const _UnknownIpaPhonemeTypeValue(this.rawValue);

  @override
  final String? rawValue;

  @override
  String? get backendValue => null;
}

final class _KnownIpaPhonemeTypeValue extends IpaPhonemeTypeValue {
  const _KnownIpaPhonemeTypeValue(this.backendValue);

  @override
  final String backendValue;

  @override
  String get rawValue => backendValue;
}

sealed class PronunciationRuleCategoryValue {
  const PronunciationRuleCategoryValue();

  factory PronunciationRuleCategoryValue.fromRaw(String? rawValue) {
    switch (rawValue) {
      case 'WORD_STRESS':
      case 'LINKING_SOUNDS':
      case 'ENDING_SOUNDS':
      case 'CONSONANT_CLUSTERS':
      case 'INTONATION':
        return _KnownPronunciationRuleCategoryValue(rawValue!);
      default:
        return _UnknownPronunciationRuleCategoryValue(rawValue);
    }
  }

  String? get backendValue;
  String? get rawValue;
}

final class _UnknownPronunciationRuleCategoryValue
    extends PronunciationRuleCategoryValue {
  const _UnknownPronunciationRuleCategoryValue(this.rawValue);

  @override
  final String? rawValue;

  @override
  String? get backendValue => null;
}

final class _KnownPronunciationRuleCategoryValue
    extends PronunciationRuleCategoryValue {
  const _KnownPronunciationRuleCategoryValue(this.backendValue);

  @override
  final String backendValue;

  @override
  String get rawValue => backendValue;
}

sealed class IpaMasteryStatusValue {
  const IpaMasteryStatusValue();

  factory IpaMasteryStatusValue.fromRaw(String? rawValue) {
    switch (rawValue) {
      case 'MASTERED':
      case 'LEARNING':
      case 'NEEDS_PRACTICE':
      case 'UNLEARNED':
        return _KnownIpaMasteryStatusValue(rawValue!);
      default:
        return _UnknownIpaMasteryStatusValue(rawValue);
    }
  }

  String? get backendValue;
  String? get rawValue;
}

final class _UnknownIpaMasteryStatusValue extends IpaMasteryStatusValue {
  const _UnknownIpaMasteryStatusValue(this.rawValue);

  @override
  final String? rawValue;

  @override
  String? get backendValue => null;
}

final class _KnownIpaMasteryStatusValue extends IpaMasteryStatusValue {
  const _KnownIpaMasteryStatusValue(this.backendValue);

  @override
  final String backendValue;

  @override
  String get rawValue => backendValue;
}

sealed class IpaCefrLevelValue {
  const IpaCefrLevelValue();

  factory IpaCefrLevelValue.fromRaw(String? rawValue) {
    switch (rawValue) {
      case 'A1':
      case 'A2':
      case 'B1':
      case 'B2':
      case 'C1':
      case 'C2':
        return _KnownIpaCefrLevelValue(rawValue!);
      default:
        return _UnknownIpaCefrLevelValue(rawValue);
    }
  }

  String? get backendValue;
  String? get rawValue;
}

final class _UnknownIpaCefrLevelValue extends IpaCefrLevelValue {
  const _UnknownIpaCefrLevelValue(this.rawValue);

  @override
  final String? rawValue;

  @override
  String? get backendValue => null;
}

final class _KnownIpaCefrLevelValue extends IpaCefrLevelValue {
  const _KnownIpaCefrLevelValue(this.backendValue);

  @override
  final String backendValue;

  @override
  String get rawValue => backendValue;
}
