final class SelectableOption<T> {
  const SelectableOption({
    required this.value,
    required this.label,
    this.description,
    this.isEnabled = true,
  });

  final T value;
  final String label;
  final String? description;
  final bool isEnabled;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SelectableOption<T> &&
            runtimeType == other.runtimeType &&
            value == other.value &&
            label == other.label &&
            description == other.description &&
            isEnabled == other.isEnabled;
  }

  @override
  int get hashCode => Object.hash(value, label, description, isEnabled);
}
