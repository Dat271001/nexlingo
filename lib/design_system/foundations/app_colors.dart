import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF5B5FEF);
  static const Color primaryDark = Color(0xFF4549C8);
  static const Color primaryLight = Color(0xFFEEF0FF);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF30349F);

  static const Color secondary = Color(0xFF25B99A);
  static const Color secondaryDark = Color(0xFF168E77);
  static const Color secondaryLight = Color(0xFFE7F8F3);
  static const Color onSecondary = Color(0xFFFFFFFF);

  static const Color accent = Color(0xFFFFB547);
  static const Color accentDark = Color(0xFFD98B13);
  static const Color accentLight = Color(0xFFFFF4DE);

  static const Color neutral0 = Color(0xFFFFFFFF);
  static const Color neutral25 = Color(0xFFFCFCFD);
  static const Color neutral50 = Color(0xFFF8F9FC);
  static const Color neutral100 = Color(0xFFF1F3F9);
  static const Color neutral200 = Color(0xFFE4E7EC);
  static const Color neutral300 = Color(0xFFD0D5DD);
  static const Color neutral400 = Color(0xFF98A2B3);
  static const Color neutral500 = Color(0xFF667085);
  static const Color neutral600 = Color(0xFF475467);
  static const Color neutral700 = Color(0xFF344054);
  static const Color neutral800 = Color(0xFF1D2939);
  static const Color neutral900 = Color(0xFF101828);

  static const Color appBackground = neutral50;
  static const Color surface = neutral0;
  static const Color surfaceElevated = neutral0;
  static const Color surfaceVariant = neutral100;
  static const Color cardBackground = neutral0;
  static const Color divider = Color(0xFFEAECF0);
  static const Color border = neutral200;
  static const Color disabledBackground = neutral100;
  static const Color disabledText = neutral400;
  static const Color textSecondary = neutral500;
  static const Color textPrimary = neutral800;
  static const Color textHighEmphasis = neutral900;

  static const Color success = Color(0xFF22A06B);
  static const Color successBackground = Color(0xFFE9F8F1);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBackground = Color(0xFFFFF7E6);
  static const Color error = Color(0xFFE5484D);
  static const Color errorBackground = Color(0xFFFDECEC);
  static const Color information = Color(0xFF3B82F6);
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
}
