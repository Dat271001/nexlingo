import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexlingo/shared/system_ui/status_bar_style.dart';

abstract final class AppSystemUiOverlay {
  static SystemUiOverlayStyle statusBar({
    StatusBarStyle style = StatusBarStyle.auto,
    Color? backgroundColor,
    Brightness? iconBrightness,
    bool transparent = true,

    /// Navigation bar / gesture navigation.
    Color navigationBarColor = Colors.transparent,
    Brightness navigationBarIconBrightness = Brightness.dark,
  }) {
    final effectiveIconBrightness =
        iconBrightness ?? _iconBrightnessFor(style, backgroundColor);

    return SystemUiOverlayStyle(
      // ============================================================
      // STATUS BAR
      // ============================================================
      statusBarColor: transparent
          ? Colors.transparent
          : backgroundColor ?? Colors.transparent,

      statusBarIconBrightness: effectiveIconBrightness,

      statusBarBrightness:
      _statusBarBrightnessFor(effectiveIconBrightness),

      systemStatusBarContrastEnforced: false,

      // ============================================================
      // ANDROID NAVIGATION / GESTURE BAR
      // ============================================================

      /// Cho phép nội dung phía sau navigation bar hiển thị.
      systemNavigationBarColor: navigationBarColor,

      /// Không để Android tự thêm divider.
      systemNavigationBarDividerColor: Colors.transparent,

      /// Với keyboard/card sáng thì icon navigation nên dark.
      systemNavigationBarIconBrightness:
      navigationBarIconBrightness,

      /// QUAN TRỌNG:
      /// Android không tự thêm lớp scrim/contrast phía sau
      /// gesture/navigation area.
      systemNavigationBarContrastEnforced: false,
    );
  }

  static Brightness _iconBrightnessFor(
      StatusBarStyle style,
      Color? backgroundColor,
      ) {
    return switch (style) {
      StatusBarStyle.light => Brightness.light,
      StatusBarStyle.dark => Brightness.dark,
      StatusBarStyle.auto =>
          _autoIconBrightness(backgroundColor),
    };
  }

  static Brightness _autoIconBrightness(
      Color? backgroundColor,
      ) {
    if (backgroundColor == null) {
      return Brightness.dark;
    }

    final backgroundBrightness =
    ThemeData.estimateBrightnessForColor(
      backgroundColor,
    );

    return backgroundBrightness == Brightness.light
        ? Brightness.dark
        : Brightness.light;
  }

  static Brightness _statusBarBrightnessFor(
      Brightness iconBrightness,
      ) {
    return iconBrightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
  }
}