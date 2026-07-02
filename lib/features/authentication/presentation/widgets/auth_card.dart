import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class AuthCard extends StatelessWidget {
  const AuthCard({
    required this.animation,
    required this.child,
    required this.bottomInset,
    this.compact = false,
    super.key,
  });

  final Animation<double> animation;
  final Widget child;
  final double bottomInset;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, (1 - animation.value) * 56),
            child: child,
          ),
        );
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.x2Large),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.neutral900.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isShort = constraints.maxHeight < 460;
            final horizontalPadding = width < 360
                ? AppSpacing.space5
                : AppSpacing.space6;
            final verticalPadding = compact
                ? isShort
                      ? AppSpacing.space4
                      : AppSpacing.space5
                : isShort
                ? AppSpacing.space6
                : AppSpacing.space8;
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                verticalPadding,
                horizontalPadding,
                verticalPadding + bottomInset,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: child,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
