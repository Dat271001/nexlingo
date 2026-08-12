import 'package:flutter/material.dart';
import 'package:nexlingo/core/responsive/device_class.dart';
import 'package:nexlingo/core/responsive/responsive_info.dart';

typedef ResponsiveWidgetBuilder =
    Widget Function(BuildContext context, ResponsiveInfo info);

final class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({required this.builder, super.key});

  final ResponsiveWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : mediaQuery.size.width;
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : mediaQuery.size.height;
        return builder(
          context,
          ResponsiveInfo(
            width: width,
            height: height,
            orientation: mediaQuery.orientation,
            deviceClass: DeviceClass.fromWidth(width),
            textScaler: mediaQuery.textScaler,
            viewPadding: mediaQuery.viewPadding,
            viewInsets: mediaQuery.viewInsets,
          ),
        );
      },
    );
  }
}
