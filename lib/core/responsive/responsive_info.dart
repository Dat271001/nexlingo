import 'package:flutter/material.dart';
import 'package:nexlingo/core/responsive/device_class.dart';

final class ResponsiveInfo {
  const ResponsiveInfo({
    required this.width,
    required this.height,
    required this.orientation,
    required this.deviceClass,
    required this.textScaler,
    required this.viewPadding,
    required this.viewInsets,
  });

  final double width;
  final double height;
  final Orientation orientation;
  final DeviceClass deviceClass;
  final TextScaler textScaler;
  final EdgeInsets viewPadding;
  final EdgeInsets viewInsets;
}
