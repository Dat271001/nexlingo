import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color blue10 = Color(0xFFF5F9FF);
  static const Color blue20 = Color(0xFFEAF2FF);
  static const Color blue30 = Color(0xFFD8E8FF);
  static const Color blue40 = Color(0xFFB8D5FF);
  static const Color blue50 = Color(0xFF8EBBFF);
  static const Color blue60 = Color(0xFF5C99F5);
  // Slightly deeper than the reference to retain AA white button labels.
  static const Color blue70 = Color(0xFF2E70DA);
  static const Color blue80 = Color(0xFF1F5FC7);
  static const Color blue90 = Color(0xFF17499D);
  static const Color blue100 = Color(0xFF12376F);
  static const Color primary = blue70;
  static const Color primaryDark = blue80;
  static const Color primaryLight = blue20;
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = blue90;

  static const Color secondary = Color(0xFF0F766E);
  static const Color secondaryDark = Color(0xFF115E59);
  static const Color secondaryLight = Color(0xFFEAF7F5);
  static const Color onSecondary = Color(0xFFFFFFFF);

  static const Color accent = Color(0xFFFFB547);
  static const Color accentDark = Color(0xFFD98B13);
  static const Color accentLight = Color(0xFFFFF4DE);

  static const Color neutral0 = Color(0xFFFFFFFF);
  // Compatibility aliases retain the existing ascending-darkness convention.
  static const Color neutral25 = AppNeutralPalette.tone10;
  static const Color neutral50 = AppNeutralPalette.tone20;
  static const Color neutral100 = AppNeutralPalette.tone30;
  static const Color neutral200 = AppNeutralPalette.tone40;
  static const Color neutral300 = AppNeutralPalette.tone50;
  static const Color neutral400 = AppNeutralPalette.tone60;
  static const Color neutral500 = AppNeutralPalette.tone70;
  static const Color neutral600 = AppNeutralPalette.tone80;
  static const Color neutral700 = Color(0xFF374151);
  static const Color neutral800 = AppNeutralPalette.tone90;
  static const Color neutral900 = AppNeutralPalette.tone100;

  static const Color appBackground = neutral0;
  static const Color surface = neutral0;
  static const Color surfaceSubtle = Color(0xFFF8FAFD);
  static const Color borderSubtle = Color(0xFFE8EEF6);
  static const Color inputBorder = Color(0xFFDCE5F0);
  static const Color surfaceElevated = neutral0;
  static const Color surfaceVariant = neutral100;
  static const Color cardBackground = neutral0;
  static const Color divider = borderSubtle;
  static const Color border = borderSubtle;
  static const Color disabledBackground = neutral100;
  static const Color disabledText = neutral400;
  static const Color textSecondary = ink500;
  static const Color textPrimary = Color(0xFF172554);
  static const Color textHighEmphasis = textPrimary;

  static const Color success = Color(0xFF16784F);
  static const Color successBackground = Color(0xFFE9F8F1);
  static const Color warning = Color(0xFF966000);
  static const Color warningBackground = Color(0xFFFFF7E6);
  static const Color error = Color(0xFFBA3039);
  static const Color errorBackground = Color(0xFFFDECEC);
  static const Color information = primaryDark;
  static const Color informationBackground = Color(0xFFEBF3FF);

  static const Color pronunciationExcellent = Color(0xFF22C55E);
  static const Color pronunciationAcceptable = Color(0xFF84CC16);
  static const Color pronunciationNeedsImprovement = Color(0xFFF59E0B);
  static const Color pronunciationIncorrect = Color(0xFFEF4444);
  static const Color pronunciationUnprocessed = Color(0xFF94A3B8);
  static const Color pronunciationCurrent = primary;
  static const Color phonemeHighlightBackground = primaryLight;

  static const Color info = information;
  static const Color white = neutral0;

  static const Color teal50 = Color(0xFFEFFDFB);
  static const Color teal100 = Color(0xFFCCFBF1);
  static const Color teal500 = Color(0xFF14B8A6);
  static const Color teal700 = Color(0xFF0F766E);
  static const Color teal800 = Color(0xFF115E59);

  static const Color ink900 = Color(0xFF0F172A);
  static const Color ink800 = Color(0xFF1E293B);
  static const Color ink700 = Color(0xFF334155);
  static const Color ink500 = Color(0xFF64748B);
  static const Color ink300 = Color(0xFFCBD5E1);
  static const Color ink100 = Color(0xFFF1F5F9);
  static const Color ink50 = Color(0xFFF8FAFC);

  static const Color darkBackground = Color(0xFF121418);
  static const Color darkSurface = Color(0xFF1B1E24);
  static const Color darkSurfaceRaised = Color(0xFF242830);
  static const Color darkOutline = Color(0xFF3E4550);
  static const Color darkText = Color(0xFFE4E7EC);
  static const Color darkMuted = Color(0xFFAFB8C6);
  static const Color darkPrimary = Color(0xFF91B9FF);
  static const Color darkPrimarySurface = Color(0xFF203657);
  static const Color darkSecondary = Color(0xFF79D5C8);
  static const Color darkSecondarySurface = Color(0xFF183D38);
  static const Color darkSuccess = Color(0xFF7ED5A9);
  static const Color darkWarning = Color(0xFFF2C16B);
  static const Color darkError = Color(0xFFFFB3B7);
  static const Color darkErrorSurface = Color(0xFF51252C);
}

/// Raw reference scale; feature widgets consume theme roles, not these tones.
abstract final class AppNeutralPalette {
  static const Color tone0 = Color(0xFFFFFFFF);
  static const Color tone10 = Color(0xFFFAFAFA);
  static const Color tone20 = Color(0xFFF6F7F9);
  static const Color tone30 = Color(0xFFEEF0F3);
  static const Color tone40 = Color(0xFFE2E5E9);
  static const Color tone50 = Color(0xFFC8CDD4);
  static const Color tone60 = Color(0xFF9CA3AF);
  static const Color tone70 = Color(0xFF6B7280);
  static const Color tone80 = Color(0xFF4B5563);
  static const Color tone90 = Color(0xFF252A31);
  static const Color tone100 = Color(0xFF111318);
}
