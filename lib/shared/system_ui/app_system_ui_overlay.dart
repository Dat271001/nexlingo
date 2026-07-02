import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexlingo/shared/system_ui/status_bar_style.dart';

abstract final class AppSystemUiOverlay {
  static SystemUiOverlayStyle statusBar({
    StatusBarStyle style = StatusBarStyle.auto,
    Color? backgroundColor,
    Brightness? iconBrightness,
    bool transparent = true,
  }) {
    final effectiveIconBrightness =
        iconBrightness ?? _iconBrightnessFor(style, backgroundColor);
    return SystemUiOverlayStyle(
      statusBarColor: transparent
          ? Colors.transparent
          : backgroundColor ?? Colors.transparent,
      statusBarIconBrightness: effectiveIconBrightness,
      statusBarBrightness: _statusBarBrightnessFor(effectiveIconBrightness),
      systemStatusBarContrastEnforced: false,
    );
  }

  static Brightness _iconBrightnessFor(
    StatusBarStyle style,
    Color? backgroundColor,
  ) {
    return switch (style) {
      StatusBarStyle.light => Brightness.light,
      StatusBarStyle.dark => Brightness.dark,
      StatusBarStyle.auto => _autoIconBrightness(backgroundColor),
    };
  }

  static Brightness _autoIconBrightness(Color? backgroundColor) {
    if (backgroundColor == null) {
      return Brightness.dark;
    }
    final backgroundBrightness = ThemeData.estimateBrightnessForColor(
      backgroundColor,
    );
    return backgroundBrightness == Brightness.light
        ? Brightness.dark
        : Brightness.light;
  }

  static Brightness _statusBarBrightnessFor(Brightness iconBrightness) {
    return iconBrightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
  }
}
