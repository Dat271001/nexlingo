import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';

extension AppThemeExtensions on BuildContext {
  AppColorScheme get appColors {
    return Theme.of(this).extension<AppColorScheme>()!;
  }
}
