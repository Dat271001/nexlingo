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
    );
  }

  factory AppColorScheme.dark() {
    return const AppColorScheme(
      background: Color(0xFF071311),
      surface: Color(0xFF0B1F1C),
      surfaceRaised: Color(0xFF102A26),
      outline: Color(0xFF2E4A45),
      title: Color(0xFFF8FAFC),
      body: Color(0xFFD6E4E1),
      muted: Color(0xFF9AB0AB),
      inverseText: AppColors.ink900,
      link: AppColors.teal100,
      success: Color(0xFF4ADE80),
      warning: Color(0xFFFBBF24),
      info: Color(0xFF93C5FD),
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
    );
  }
}
