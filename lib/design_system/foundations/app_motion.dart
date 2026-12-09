import 'package:flutter/widgets.dart';

abstract final class AppMotion {
  static const press = Duration(milliseconds: 120);
  static const component = Duration(milliseconds: 180);
  static const progress = Duration(milliseconds: 220);
  static const screen = Duration(milliseconds: 280);
  static const modal = Duration(milliseconds: 260);
  static const curve = Curves.easeOutCubic;

  static Duration duration(BuildContext context, Duration value) =>
      MediaQuery.maybeDisableAnimationsOf(context) == true
      ? Duration.zero
      : value;

  static bool reducedMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) == true;

  static AnimationStyle sheetStyle(BuildContext context) =>
      reducedMotion(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(duration: modal, reverseDuration: component);

  static Future<void> scrollTo(
    BuildContext context,
    ScrollController controller,
    double offset,
  ) async {
    if (!controller.hasClients) return;
    if (duration(context, component) == Duration.zero) {
      controller.jumpTo(offset);
    } else {
      await controller.animateTo(offset, duration: component, curve: curve);
    }
  }
}
