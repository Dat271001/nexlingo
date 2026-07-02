import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/extensions/string_extensions.dart';

void main() {
  test('StringExtensions exposes blank checks and trimmed nullable value', () {
    expect('   '.isBlank, isTrue);
    expect(' English '.isBlank, isFalse);
    expect('   '.trimmedOrNull, isNull);
    expect(' English '.trimmedOrNull, 'English');
  });
}
