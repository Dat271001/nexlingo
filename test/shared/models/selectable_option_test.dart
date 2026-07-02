import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/models/selectable_option.dart';

void main() {
  test('SelectableOption keeps stable value, label, and disabled state', () {
    const option = SelectableOption<String>(
      value: 'vi',
      label: 'Vietnamese',
      isEnabled: false,
    );

    expect(option.value, 'vi');
    expect(option.label, 'Vietnamese');
    expect(option.isEnabled, isFalse);
  });
}
