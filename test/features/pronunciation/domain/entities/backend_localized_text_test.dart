import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';

void main() {
  test('resolves Vietnamese content for vi locale', () {
    const text = BackendLocalizedText(vi: 'Nguyen am');

    expect(text.resolve('vi'), 'Nguyen am');
  });

  test('falls back to verified Vietnamese content when English is absent', () {
    const text = BackendLocalizedText(vi: 'Nguyen am');

    expect(text.resolve('en'), 'Nguyen am');
  });

  test('returns null when no verified backend content exists', () {
    const text = BackendLocalizedText();

    expect(text.resolve('vi'), isNull);
  });
}
