import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';

final class AppColorScheme extends ThemeExtension<AppColorScheme> {
  const AppColorScheme({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.outline,
    required this.title,
    required this.body,
    required this.muted,
    required this.inverseText,
    required this.link,
    required this.success,
    required this.warning,
    required this.info,
    required this.primarySubtle,
    required this.selectedBorder,
    required this.progressSoft,
    required this.surfaceMuted,
    required this.textTertiary,
    required this.textMuted,
  });

  factory AppColorScheme.light() {
    return const AppColorScheme(
      background: AppColors.appBackground,
      surface: AppColors.surface,
      surfaceRaised: AppColors.surfaceElevated,
      outline: AppColors.border,
      title: AppColors.textHighEmphasis,
      body: AppColors.textPrimary,
      muted: AppColors.textSecondary,
      inverseText: AppColors.onPrimary,
      link: AppColors.primaryDark,
      success: AppColors.success,
      warning: AppColors.warning,
      info: AppColors.info,
      primarySubtle: AppColors.blue10,
      selectedBorder: AppColors.blue40,
      progressSoft: AppColors.blue30,
      surfaceMuted: AppNeutralPalette.tone10,
      textTertiary: AppNeutralPalette.tone70,
      textMuted: AppNeutralPalette.tone60,
    );
  }

  factory AppColorScheme.dark() {
    return const AppColorScheme(
      background: AppColors.darkBackground,
      surface: AppColors.darkSurface,
      surfaceRaised: AppColors.darkSurfaceRaised,
      outline: AppColors.darkOutline,
      title: AppColors.neutral50,
      body: AppColors.darkText,
      muted: AppColors.darkMuted,
      inverseText: AppColors.ink900,
      link: AppColors.darkPrimary,
      success: AppColors.darkSuccess,
      warning: AppColors.darkWarning,
      info: AppColors.darkPrimary,
      primarySubtle: AppColors.darkPrimarySurface,
      selectedBorder: AppColors.blue80,
      progressSoft: AppColors.darkPrimarySurface,
      surfaceMuted: AppColors.darkBackground,
      textTertiary: AppColors.darkMuted,
      textMuted: AppColors.neutral400,
    );
  }

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color outline;
  final Color title;
  final Color body;
  final Color muted;
  final Color inverseText;
  final Color link;
  final Color success;
  final Color warning;
  final Color info;
  final Color primarySubtle, selectedBorder, progressSoft, surfaceMuted;
  final Color textTertiary, textMuted;
  Color get textSecondary => muted;
  Color get primaryPressed => link;

  Color get successSurface =>
      Color.alphaBlend(success.withValues(alpha: .10), surface);
  Color get warningSurface =>
      Color.alphaBlend(warning.withValues(alpha: .10), surface);
  Color get infoSurface =>
      Color.alphaBlend(info.withValues(alpha: .08), surface);

  @override
  AppColorScheme copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? outline,
    Color? title,
    Color? body,
    Color? muted,
    Color? inverseText,
    Color? link,
    Color? success,
    Color? warning,
    Color? info,
    Color? primarySubtle,
    Color? selectedBorder,
    Color? progressSoft,
    Color? surfaceMuted,
    Color? textTertiary,
    Color? textMuted,
  }) {
    return AppColorScheme(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      outline: outline ?? this.outline,
      title: title ?? this.title,
      body: body ?? this.body,
      muted: muted ?? this.muted,
      inverseText: inverseText ?? this.inverseText,
      link: link ?? this.link,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      primarySubtle: primarySubtle ?? this.primarySubtle,
      selectedBorder: selectedBorder ?? this.selectedBorder,
      progressSoft: progressSoft ?? this.progressSoft,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textTertiary: textTertiary ?? this.textTertiary,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  AppColorScheme lerp(ThemeExtension<AppColorScheme>? other, double t) {
    if (other is! AppColorScheme) {
      return this;
    }
    return AppColorScheme(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      title: Color.lerp(title, other.title, t)!,
      body: Color.lerp(body, other.body, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      inverseText: Color.lerp(inverseText, other.inverseText, t)!,
      link: Color.lerp(link, other.link, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      primarySubtle: Color.lerp(primarySubtle, other.primarySubtle, t)!,
      selectedBorder: Color.lerp(selectedBorder, other.selectedBorder, t)!,
      progressSoft: Color.lerp(progressSoft, other.progressSoft, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}
