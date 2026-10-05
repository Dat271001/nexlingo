import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';

void main() {
  test('light canvas is pure white with distinct input and card roles', () {
    final theme = AppTheme.light();
    expect(theme.scaffoldBackgroundColor, Colors.white);
    expect(theme.appBarTheme.backgroundColor, theme.colorScheme.primary);
    expect(theme.navigationBarTheme.backgroundColor, Colors.white);
    expect(theme.cardTheme.color, Colors.white);
    expect(theme.colorScheme.outlineVariant, AppColors.borderSubtle);
    expect(theme.inputDecorationTheme.fillColor, AppColors.surfaceSubtle);
    expect(
      theme.inputDecorationTheme.enabledBorder!.borderSide.color,
      AppColors.inputBorder,
    );
    expect(theme.cardTheme.shadowColor!.a, closeTo(.04, .001));
  });

  test('semantic foregrounds retain AA contrast in both themes', () {
    double contrast(Color a, Color b) {
      final values = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (values.last + .05) / (values.first + .05);
    }

    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final c = theme.colorScheme;
      final app = theme.extension<AppColorScheme>()!;
      for (final pair in [
        (c.onSurface, c.surface),
        (c.onSurfaceVariant, c.surface),
        (c.onPrimary, c.primary),
        (c.onPrimaryContainer, c.primaryContainer),
        (c.onSecondary, c.secondary),
        (c.onSecondaryContainer, c.secondaryContainer),
        (c.onError, c.error),
        (c.onErrorContainer, c.errorContainer),
        (app.success, app.successSurface),
        (app.warning, app.warningSurface),
        (app.info, app.infoSurface),
      ]) {
        expect(
          contrast(pair.$1, pair.$2),
          greaterThanOrEqualTo(4.5),
          reason: '${theme.brightness}: $pair',
        );
      }
      expect(c.surface, app.surface);
      expect(c.outlineVariant, app.outline);
      expect(c.surfaceTint, Colors.transparent);
      expect(theme.appBarTheme.scrolledUnderElevation, 0);
      expect(theme.appBarTheme.backgroundColor, c.primary);
      expect(theme.appBarTheme.foregroundColor, c.onPrimary);
      expect(theme.appBarTheme.iconTheme?.color, c.onPrimary);
      expect(theme.appBarTheme.actionsIconTheme?.color, c.onPrimary);
      expect(theme.appBarTheme.titleTextStyle?.color, c.onPrimary);
      expect(theme.appBarTheme.titleTextStyle?.fontSize, 18);
      expect(theme.appBarTheme.centerTitle, isTrue);
      expect(theme.cardTheme.elevation, 0);
      expect(theme.navigationRailTheme.selectedIconTheme?.color, c.primary);
      expect(theme.navigationRailTheme.indicatorColor, c.primaryContainer);
      expect(
        theme.segmentedButtonTheme.style?.backgroundColor?.resolve({
          WidgetState.selected,
        }),
        c.primaryContainer,
      );
    }
  });
  group('AppTheme typography and colors', () {
    test('light theme exposes semantic text colors and text roles', () {
      final theme = AppTheme.light();
      final colors = theme.extension<AppColorScheme>();

      expect(colors, isNotNull);
      expect(theme.textTheme.headlineMedium?.color, colors?.title);
      expect(theme.textTheme.titleLarge?.fontWeight, FontWeight.w600);
      expect(theme.textTheme.bodyMedium?.color, colors?.textSecondary);
      expect(theme.textTheme.bodySmall?.color, colors?.textTertiary);
      expect(theme.textTheme.labelLarge?.fontWeight, FontWeight.w600);
      expect(theme.textTheme.bodyLarge?.height, 1.5);
      expect(theme.cardTheme.color, colors?.surface);
      expect(theme.cardTheme.surfaceTintColor, Colors.transparent);
      expect(theme.navigationBarTheme.backgroundColor, colors?.surface);
    });

    test(
      'bottom navigation selected state uses primary blue without a pill',
      () {
        final theme = AppTheme.light();
        final selectedStates = <WidgetState>{WidgetState.selected};

        final selectedLabel = theme.navigationBarTheme.labelTextStyle?.resolve(
          selectedStates,
        );
        final selectedIcon = theme.navigationBarTheme.iconTheme?.resolve(
          selectedStates,
        );

        expect(theme.navigationBarTheme.indicatorColor, Colors.transparent);
        expect(selectedLabel?.color, theme.colorScheme.primary);
        expect(selectedIcon?.color, theme.colorScheme.primary);
      },
    );

    test(
      'dark theme uses different semantic surfaces and readable body color',
      () {
        final lightColors = AppTheme.light().extension<AppColorScheme>()!;
        final darkTheme = AppTheme.dark();
        final darkColors = darkTheme.extension<AppColorScheme>()!;

        expect(darkColors.background, isNot(lightColors.background));
        expect(darkTheme.textTheme.bodyLarge?.color, darkColors.body);
        expect(darkTheme.colorScheme.brightness, Brightness.dark);
      },
    );
  });
}
