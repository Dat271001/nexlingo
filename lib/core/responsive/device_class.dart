import 'package:nexlingo/core/responsive/app_breakpoints.dart';

enum DeviceClass {
  compact,
  medium,
  expanded;

  static DeviceClass fromWidth(double width) {
    if (width < AppBreakpoints.compact) {
      return DeviceClass.compact;
    }
    if (width < AppBreakpoints.medium) {
      return DeviceClass.medium;
    }
    return DeviceClass.expanded;
  }
}
