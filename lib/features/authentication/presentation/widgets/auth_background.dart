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

  static const Duration _keyboardAnimationDuration = Duration(
    milliseconds: 220,
  );

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    final keyboardInset = mediaQuery.viewInsets.bottom;
    final keyboardVisible = keyboardInset > 0;

    return StatusBarRegion(
      style: StatusBarStyle.light,
      backgroundColor: AppColors.primary,
      child: Scaffold(
        backgroundColor: AppColors.primary,

        // Không cho Scaffold tự resize.
        // Chúng ta tự xử lý keyboard ở AuthCard.
        resizeToAvoidBottomInset: false,

        body: Stack(
          children: <Widget>[
            const Positioned.fill(
              child: _AuthHeaderBackground(),
            ),

            SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final height = constraints.maxHeight;
                  final width = constraints.maxWidth;

                  final isShort = height < 620;

                  final horizontalPadding = width < 360
                      ? AppSpacing.space5
                      : AppSpacing.space6;

                  /*
                   * Keyboard mở:
                   * chỉ TOP của card đi lên.
                   *
                   * BOTTOM của card vẫn luôn = 0.
                   */
                  final cardTop = keyboardVisible
                      ? _keyboardCardTop(
                    height,
                    isShort,
                  )
                      : _cardTop(
                    height,
                    isShort,
                  );

                  final headerTop = _headerTop(
                    isShort: isShort,
                    keyboardVisible: keyboardVisible,
                  );

                  return GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () {
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                    child: Stack(
                      children: <Widget>[
                        /*
                         * =============================================
                         * HEADER
                         * =============================================
                         */
                        AnimatedPositioned(
                          duration: _keyboardAnimationDuration,
                          curve: Curves.easeOutCubic,
                          left: horizontalPadding,
                          right: horizontalPadding,
                          top: headerTop,
                          child: AuthHeader(
                            title: headerTitle,
                            subtitle: headerSubtitle,
                            icon: headerIcon,
                            animation: headerAnimation,
                            compact: compact || keyboardVisible,
                          ),
                        ),

                        /*
                         * =============================================
                         * CARD
                         * =============================================
                         *
                         * QUAN TRỌNG:
                         *
                         * bottom luôn = 0.
                         *
                         * Card trắng vẫn kéo từ cardTop xuống tận
                         * đáy màn hình, kể cả phía sau keyboard.
                         *
                         * Keyboard chỉ che card, không làm card bị
                         * cắt ngắn.
                         */
                        AnimatedPositioned(
                          duration: _keyboardAnimationDuration,
                          curve: Curves.easeOutCubic,
                          left: 0,
                          right: 0,
                          top: cardTop,
                          bottom: 0,
                          child: AuthCard(
                            animation: cardAnimation,

                            // Chỉ CONTENT bên trong xử lý keyboard.
                            bottomInset: keyboardInset,

                            compact: compact || keyboardVisible,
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

  /// Card khi keyboard đóng.
  double _cardTop(
      double height,
      bool isShort,
      ) {
    if (compact) {
      return (isShort ? height * 0.16 : height * 0.18)
          .clamp(
        100.0,
        144.0,
      )
          .toDouble();
    }

    final headerHeight = isShort
        ? height * 0.26
        : height * 0.32;

    return headerHeight
        .clamp(
      124.0,
      320.0,
    )
        .toDouble();
  }

  /// Khi keyboard mở, chỉ đưa TOP card lên.
  ///
  /// Phần bottom card KHÔNG thay đổi.
  double _keyboardCardTop(
      double height,
      bool isShort,
      ) {
    if (compact) {
      return isShort ? 82 : 92;
    }

    if (isShort) {
      return 96;
    }

    if (height < 720) {
      return 108;
    }

    return 118;
  }

  double _headerTop({
    required bool isShort,
    required bool keyboardVisible,
  }) {
    if (keyboardVisible) {
      if (compact) {
        return AppSpacing.space2;
      }

      return isShort
          ? AppSpacing.space2
          : AppSpacing.space3;
    }

    if (compact) {
      return isShort
          ? AppSpacing.space3
          : AppSpacing.space6;
    }

    return isShort
        ? AppSpacing.space4
        : AppSpacing.space8;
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
          colors: <Color>[
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 48,
            right: -36,
            child: _DecorativeCircle(
              size: 132,
              opacity: 0.12,
            ),
          ),
          Positioned(
            top: 180,
            left: -28,
            child: _DecorativeCircle(
              size: 76,
              opacity: 0.1,
            ),
          ),
          Positioned(
            top: 112,
            right: 92,
            child: _DecorativeCircle(
              size: 34,
              opacity: 0.08,
            ),
          ),
        ],
      ),
    );
  }
}

final class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({
    required this.size,
    required this.opacity,
  });

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.onPrimary.withValues(
          alpha: opacity,
        ),
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: size,
      ),
    );
  }
}