import 'package:flutter/material.dart';
import 'package:nexlingo/core/responsive/device_class.dart';

extension SharedBuildContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => theme.textTheme;

  ColorScheme get colorScheme => theme.colorScheme;

  MediaQueryData get mediaQuery => MediaQuery.of(this);

  DeviceClass get deviceClass => DeviceClass.fromWidth(mediaQuery.size.width);

  bool get isCompactLayout => deviceClass == DeviceClass.compact;
}
