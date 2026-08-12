import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/responsive/device_class.dart';

void main() {
  group('DeviceClass', () {
    test('classifies compact widths below 600', () {
      expect(DeviceClass.fromWidth(320), DeviceClass.compact);
      expect(DeviceClass.fromWidth(599), DeviceClass.compact);
    });

    test('classifies medium widths from 600 to below 840', () {
      expect(DeviceClass.fromWidth(600), DeviceClass.medium);
      expect(DeviceClass.fromWidth(839), DeviceClass.medium);
    });

    test('classifies expanded widths from 840', () {
      expect(DeviceClass.fromWidth(840), DeviceClass.expanded);
      expect(DeviceClass.fromWidth(1200), DeviceClass.expanded);
    });
  });
}
