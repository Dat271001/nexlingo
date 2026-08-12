import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_card.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_header.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';

final class AuthBackground extends StatelessWidget {
  const AuthBackground({
    required this.headerTitle,
    required this.headerSubtitle,
    required this.headerIcon,
    required this.headerAnimation,
    required this.cardAnimation,
    required this.child,
    this.compact = false,
    super.key,
  });

  final String headerTitle;
  final String headerSubtitle;
  final IconData headerIcon;
  final Animation<double> headerAnimation;
  final Animation<double> cardAnimation;
  final Widget child;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return StatusBarRegion(
      style: StatusBarStyle.light,
      backgroundColor: AppColors.primary,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Stack(
          children: <Widget>[
            const Positioned.fill(child: _AuthHeaderBackground()),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final height = constraints.maxHeight;
                  final width = constraints.maxWidth;
                  final isShort = height < 620;
                  final cardTop = _cardTop(height, isShort);
                  final horizontalPadding = width < 360
                      ? AppSpacing.space5
                      : AppSpacing.space6;
                  return GestureDetector(
                    onTap: FocusScope.of(context).unfocus,
                    child: Stack(
                      children: <Widget>[
                        Positioned(
                          left: horizontalPadding,
                          right: horizontalPadding,
                          top: _headerTop(isShort),
                          child: AuthHeader(
                            title: headerTitle,
                            subtitle: headerSubtitle,
                            icon: headerIcon,
                            animation: headerAnimation,
                            compact: compact,
                          ),
                        ),
                        Positioned.fill(
                          top: cardTop,
                          child: AuthCard(
                            animation: cardAnimation,
                            bottomInset: mediaQuery.viewInsets.bottom,
                            compact: compact,
                            child: child,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _cardTop(double height, bool isShort) {
    if (compact) {
      return (isShort ? height * 0.16 : height * 0.18)
          .clamp(100.0, 144.0)
          .toDouble();
    }
    final headerHeight = isShort ? height * 0.26 : height * 0.32;
    return headerHeight.clamp(124.0, 320.0).toDouble();
  }

  double _headerTop(bool isShort) {
    if (compact) {
      return isShort ? AppSpacing.space3 : AppSpacing.space6;
    }
    return isShort ? AppSpacing.space4 : AppSpacing.space8;
  }
}

final class _AuthHeaderBackground extends StatelessWidget {
  const _AuthHeaderBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 48,
            right: -36,
            child: _DecorativeCircle(size: 132, opacity: 0.12),
          ),
          Positioned(
            top: 180,
            left: -28,
            child: _DecorativeCircle(size: 76, opacity: 0.1),
          ),
          Positioned(
            top: 112,
            right: 92,
            child: _DecorativeCircle(size: 34, opacity: 0.08),
          ),
        ],
      ),
    );
  }
}

final class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.onPrimary.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(dimension: size),
    );
  }
}
