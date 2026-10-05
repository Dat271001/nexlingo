import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.child,
    this.backgroundKey,
    this.keyboardCardLift = 0,
    super.key,
  }) : assert(keyboardCardLift >= 0);

  final Widget child;
  final Key? backgroundKey;
  final double keyboardCardLift;

  static const maxCardWidth = 430.0;

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomSafeArea = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _AuthBackdrop(imageKey: backgroundKey),
          SafeArea(
            maintainBottomViewPadding: true,
            child: LayoutBuilder(
              builder: (context, constraints) => Padding(
                padding: EdgeInsets.only(
                  bottom: math.max(0, keyboardInset - bottomSafeArea),
                ),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      // Keep the card anchored; EditableText reveals only the
                      // focused field inside the keyboard-reduced viewport.
                      minHeight: math.max(
                        0,
                        constraints.maxHeight -
                            (keyboardInset > 0 ? keyboardCardLift : 0),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        constraints.maxWidth < 360
                            ? AppSpacing.space4
                            : AppSpacing.space5,
                        AppSpacing.space5,
                        constraints.maxWidth < 360
                            ? AppSpacing.space4
                            : AppSpacing.space5,
                        AppSpacing.space12,
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: maxCardWidth,
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _AuthBackdrop extends StatelessWidget {
  const _AuthBackdrop({this.imageKey});

  final Key? imageKey;

  static final _overlay = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.transparent, AppColors.surface.withValues(alpha: .12)],
    ),
  );

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        'assets/images/background_login.png',
        key: imageKey,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.blue10),
      ),
      IgnorePointer(child: DecoratedBox(decoration: _overlay)),
    ],
  );
}
