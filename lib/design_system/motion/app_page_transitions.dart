import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../foundations/app_motion.dart';

/// One route transition for the whole app. It keeps the native route lifecycle
/// and back gesture while giving pushed screens a predictable Material motion.
final class AppSharedAxisPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppSharedAxisPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reducedMotion(context)) return child;
    return SharedAxisTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      transitionType: SharedAxisTransitionType.horizontal,
      fillColor: Theme.of(context).colorScheme.surface,
      child: child,
    );
  }
}
