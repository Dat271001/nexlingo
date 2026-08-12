import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';

void main() {
  group('AppTheme typography and colors', () {
    test('light theme exposes semantic text colors and text roles', () {
      final theme = AppTheme.light();
      final colors = theme.extension<AppColorScheme>();

      expect(colors, isNotNull);
      expect(theme.textTheme.headlineMedium?.color, colors?.title);
      expect(theme.textTheme.titleLarge?.fontWeight, FontWeight.w700);
      expect(theme.textTheme.bodyMedium?.color, colors?.body);
      expect(theme.textTheme.bodySmall?.color, colors?.muted);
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
