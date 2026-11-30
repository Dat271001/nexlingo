import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/foundations/app_typography.dart';
import 'package:nexlingo/design_system/motion/app_page_transitions.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';

abstract final class AppTheme {
  static ThemeData light() {
    final appColors = AppColorScheme.light();
    return _buildTheme(
      scheme: _scheme(appColors, Brightness.light),
      appColors: appColors,
      scaffoldBackgroundColor: appColors.background,
    );
  }

  static ThemeData dark() {
    final appColors = AppColorScheme.dark();
    return _buildTheme(
      scheme: _scheme(appColors, Brightness.dark),
      appColors: appColors,
      scaffoldBackgroundColor: appColors.background,
    );
  }

  static ColorScheme _scheme(AppColorScheme colors, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return ColorScheme(
      brightness: brightness,
      primary: dark ? AppColors.darkPrimary : AppColors.primary,
      onPrimary: dark ? AppColors.ink900 : AppColors.onPrimary,
      primaryContainer: dark
          ? AppColors.darkPrimarySurface
          : AppColors.primaryLight,
      onPrimaryContainer: dark
          ? AppColors.darkPrimary
          : AppColors.onPrimaryContainer,
      primaryFixed: AppColors.primaryLight,
      primaryFixedDim: AppColors.darkPrimary,
      onPrimaryFixed: AppColors.onPrimaryContainer,
      onPrimaryFixedVariant: AppColors.primaryDark,
      secondary: dark ? AppColors.darkSecondary : AppColors.secondary,
      onSecondary: dark ? AppColors.ink900 : AppColors.onSecondary,
      secondaryContainer: dark
          ? AppColors.darkSecondarySurface
          : AppColors.secondaryLight,
      onSecondaryContainer: dark
          ? AppColors.darkSecondary
          : AppColors.secondaryDark,
      secondaryFixed: AppColors.secondaryLight,
      secondaryFixedDim: AppColors.darkSecondary,
      onSecondaryFixed: AppColors.secondaryDark,
      onSecondaryFixedVariant: AppColors.secondaryDark,
      tertiary: colors.warning,
      onTertiary: dark ? AppColors.ink900 : AppColors.neutral0,
      tertiaryContainer: colors.warningSurface,
      onTertiaryContainer: colors.warning,
      tertiaryFixed: AppColors.accentLight,
      tertiaryFixedDim: AppColors.accent,
      onTertiaryFixed: AppColors.warning,
      onTertiaryFixedVariant: AppColors.warning,
      error: dark ? AppColors.darkError : AppColors.error,
      onError: dark ? AppColors.darkErrorSurface : AppColors.neutral0,
      errorContainer: dark
          ? AppColors.darkErrorSurface
          : AppColors.errorBackground,
      onErrorContainer: dark ? AppColors.darkError : AppColors.error,
      surface: colors.surface,
      onSurface: colors.body,
      surfaceDim: dark ? colors.background : AppColors.neutral100,
      surfaceBright: dark ? colors.surfaceRaised : AppColors.neutral0,
      surfaceContainerLowest: dark ? colors.background : AppColors.neutral0,
      surfaceContainerLow: dark ? colors.surface : AppColors.neutral50,
      surfaceContainer: dark ? colors.surfaceRaised : AppColors.neutral100,
      surfaceContainerHigh: dark ? AppColors.neutral800 : AppColors.neutral100,
      surfaceContainerHighest: dark
          ? AppColors.neutral700
          : AppColors.neutral200,
      onSurfaceVariant: colors.muted,
      outline: dark ? AppColors.neutral500 : AppColors.neutral400,
      outlineVariant: colors.outline,
      inverseSurface: dark ? AppColors.neutral100 : AppColors.neutral800,
      onInverseSurface: dark ? AppColors.neutral800 : AppColors.neutral50,
      inversePrimary: dark ? AppColors.primaryDark : AppColors.darkPrimary,
      shadow: AppColors.neutral900,
      scrim: AppColors.neutral900,
      surfaceTint: Colors.transparent,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required AppColorScheme appColors,
    required Color scaffoldBackgroundColor,
  }) {
    const family = 'Roboto';
    final textTheme = AppTypography.textTheme(
      appColors,
    ).apply(fontFamily: family);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
    );
    const actionPadding = EdgeInsets.symmetric(
      horizontal: AppSpacing.space4,
      vertical: AppSpacing.space3,
    );
    return ThemeData(
      fontFamily: family,
      colorScheme: scheme,
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: AppSharedAxisPageTransitionsBuilder(),
          TargetPlatform.linux: AppSharedAxisPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppSharedAxisPageTransitionsBuilder(),
        },
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[appColors],
      iconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        size: AppMetrics.icon,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: AppSpacing.space6,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        iconTheme: IconThemeData(color: scheme.onPrimary),
        actionsIconTheme: IconThemeData(color: scheme.onPrimary),
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: AppMetrics.appBarHeight,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: AppSystemUiOverlay.statusBar(
          style: StatusBarStyle.auto,
          backgroundColor: scheme.primary,
        ),
        titleTextStyle: AppTypography.appBarTitle(scheme.onPrimary),
      ),
      cardTheme: CardThemeData(
        color: appColors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: AppColors.blue100.withValues(alpha: 0.04),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          side: BorderSide(color: appColors.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: appColors.surfaceMuted,
        labelStyle: textTheme.bodyMedium?.copyWith(color: appColors.muted),
        floatingLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.primary,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: appColors.muted),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          borderSide: BorderSide(
            color: scheme.brightness == Brightness.dark
                ? scheme.outlineVariant
                : AppColors.inputBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              disabledBackgroundColor: scheme.surfaceContainerHighest,
              disabledForegroundColor: scheme.onSurfaceVariant,
              textStyle: textTheme.labelLarge,
              minimumSize: const Size(0, AppMetrics.buttonHeight),
              padding: actionPadding,
              shape: buttonShape,
              elevation: 0,
            ).copyWith(
              animationDuration: AppMotion.press,
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.disabled)) {
                  return scheme.surfaceContainerHighest;
                }
                return states.contains(WidgetState.pressed)
                    ? appColors.primaryPressed
                    : scheme.primary;
              }),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          backgroundColor: scheme.surface,
          disabledForegroundColor: scheme.onSurfaceVariant,
          minimumSize: const Size(0, AppMetrics.touchTarget),
          padding: actionPadding,
          textStyle: textTheme.labelLarge,
          side: BorderSide(color: scheme.surfaceContainerHighest),
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: appColors.link,
          textStyle: textTheme.labelLarge,
          minimumSize: const Size(0, AppMetrics.touchTarget),
          padding: actionPadding,
          shape: buttonShape,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppMetrics.touchTarget),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return null;
            return states.contains(WidgetState.selected)
                ? scheme.primaryContainer
                : scheme.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return null;
            return states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant;
          }),
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primaryContainer
              : scheme.surface,
        ),
        labelStyle: textTheme.labelLarge,
        checkmarkColor: scheme.primary,
        side: BorderSide(color: scheme.outlineVariant),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space2,
          vertical: AppSpacing.space1,
        ),
        elevation: 0,
        pressElevation: 0,
        shadowColor: Colors.transparent,
        selectedShadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        iconColor: scheme.onSurfaceVariant,
        selectedColor: scheme.primary,
        selectedTileColor: scheme.primaryContainer,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        dragHandleColor: scheme.outline,
        dragHandleSize: const Size(32, 4),
        constraints: const BoxConstraints(maxWidth: 640),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.x2Large),
          ),
        ),
      ),
      bannerTheme: MaterialBannerThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        contentTextStyle: textTheme.bodyMedium,
        padding: const EdgeInsets.all(AppSpacing.space4),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: appColors.progressSoft,
        circularTrackColor: appColors.progressSoft,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: appColors.surface,
        indicatorColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? scheme.primary : appColors.muted,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.primary : appColors.muted,
            size: 24,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(
          color: scheme.primary,
          size: AppMetrics.icon,
        ),
        unselectedIconTheme: IconThemeData(
          color: scheme.onSurfaceVariant,
          size: AppMetrics.icon,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.primary,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
