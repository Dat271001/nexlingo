import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';

abstract final class AppTypography {
  static TextStyle appBarTitle(Color color) =>
      _style(18, 24, FontWeight.w600, color);

  static TextTheme textTheme(AppColorScheme colors) {
    return TextTheme(
      displayLarge: _style(32, 40, FontWeight.w700, colors.title),
      displayMedium: _style(28, 36, FontWeight.w700, colors.title),
      displaySmall: _style(32, 40, FontWeight.w700, colors.title),
      headlineLarge: _style(26, 34, FontWeight.w700, colors.title),
      headlineMedium: _style(24, 32, FontWeight.w700, colors.title),
      headlineSmall: _style(24, 32, FontWeight.w700, colors.title),
      titleLarge: _style(20, 28, FontWeight.w600, colors.title),
      titleMedium: _style(16, 24, FontWeight.w600, colors.title),
      titleSmall: _style(14, 20, FontWeight.w600, colors.title),
      bodyLarge: _style(16, 24, FontWeight.w400, colors.body),
      bodyMedium: _style(14, 22, FontWeight.w400, colors.textSecondary),
      bodySmall: _style(12, 18, FontWeight.w400, colors.textTertiary),
      labelLarge: _style(14, 20, FontWeight.w600, colors.title),
      labelMedium: _style(12, 16, FontWeight.w600, colors.body),
      labelSmall: _style(12, 16, FontWeight.w600, colors.muted),
    );
  }

  static TextStyle sectionTitle(BuildContext context) => Theme.of(
    context,
  ).textTheme.titleMedium!.copyWith(fontSize: 18, height: 24 / 18);

  static TextStyle _style(
    double fontSize,
    double lineHeight,
    FontWeight fontWeight,
    Color color,
  ) {
    return TextStyle(
      fontSize: fontSize,
      height: lineHeight / fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: 0,
    );
  }
}
