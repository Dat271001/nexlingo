import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexlingo/shared/system_ui/app_system_ui_overlay.dart';
import 'package:nexlingo/shared/system_ui/status_bar_style.dart';

final class StatusBarRegion extends StatelessWidget {
  const StatusBarRegion({
    required this.child,
    this.style = StatusBarStyle.auto,
    this.backgroundColor,
    this.iconBrightness,
    this.transparent = true,
    this.navigationBarColor = Colors.transparent,
    this.navigationBarIconBrightness = Brightness.dark,
    super.key,
  });

  final Widget child;

  final StatusBarStyle style;
  final Color? backgroundColor;
  final Brightness? iconBrightness;
  final bool transparent;

  final Color navigationBarColor;
  final Brightness navigationBarIconBrightness;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUiOverlay.statusBar(
        style: style,
        backgroundColor: backgroundColor,
        iconBrightness: iconBrightness,
        transparent: transparent,

        // Navigation / gesture area
        navigationBarColor: navigationBarColor,
        navigationBarIconBrightness:
        navigationBarIconBrightness,
      ),
      child: child,
    );
  }
}