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

  /// Keyboard height.
  ///
  /// Chỉ dùng để giới hạn vùng CONTENT.
  ///
  /// Không dùng để thay đổi chiều cao/background của card.
  final double bottomInset;

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: _AuthCardContent(
        bottomInset: bottomInset,
        compact: compact,
        child: child,
      ),
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(
              0,
              (1 - animation.value) * 56,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

final class _AuthCardContent extends StatelessWidget {
  const _AuthCardContent({
    required this.bottomInset,
    required this.compact,
    required this.child,
  });

  final double bottomInset;
  final bool compact;
  final Widget child;

  static const Duration _keyboardAnimationDuration = Duration(
    milliseconds: 220,
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      /*
       * ===========================================================
       * BACKGROUND CARD
       * ===========================================================
       *
       * Background này fill TOÀN BỘ AuthCard.
       *
       * Nó không bị keyboardInset làm ngắn đi.
       */
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(
            AppRadius.x2Large,
          ),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.neutral900.withValues(
              alpha: 0.08,
            ),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(
            AppRadius.x2Large,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, cardConstraints) {
            /*
             * Tránh trường hợp keyboardInset lớn hơn
             * chiều cao thực tế của card.
             */
            final availableHeight = cardConstraints.maxHeight;

            final effectiveBottomInset = bottomInset
                .clamp(
              0.0,
              (availableHeight - 80)
                  .clamp(0.0, double.infinity),
            )
                .toDouble();

            return Stack(
              children: <Widget>[
                /*
                 * Không cần thêm background trắng ở đây.
                 *
                 * DecoratedBox bên ngoài đã fill toàn bộ card,
                 * kể cả phần phía sau keyboard.
                 */

                /*
                 * =================================================
                 * CONTENT AREA
                 * =================================================
                 *
                 * Chỉ phần này được nâng lên khỏi keyboard.
                 */
                AnimatedPositioned(
                  duration: _keyboardAnimationDuration,
                  curve: Curves.easeOutCubic,
                  top: 0,
                  left: 0,
                  right: 0,

                  /*
                   * KEYBOARD MỞ:
                   *
                   * contentBottom = keyboard height
                   *
                   * Card background vẫn bottom = 0.
                   */
                  bottom: effectiveBottomInset,

                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final height = constraints.maxHeight;

                      final isShort = height < 460;

                      final horizontalPadding = width < 360
                          ? AppSpacing.space5
                          : AppSpacing.space6;

                      final verticalPadding = _verticalPadding(
                        compact: compact,
                        isShort: isShort,
                      );

                      return SingleChildScrollView(
                        keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,

                        /*
                         * Không cộng keyboardInset vào padding nữa.
                         *
                         * Vì AnimatedPositioned.bottom đã đưa
                         * toàn bộ content area lên trên keyboard.
                         */
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          verticalPadding,
                          horizontalPadding,
                          verticalPadding,
                        ),

                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 520,
                            ),
                            child: child,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  double _verticalPadding({
    required bool compact,
    required bool isShort,
  }) {
    if (compact) {
      return isShort
          ? AppSpacing.space4
          : AppSpacing.space5;
    }

    return isShort
        ? AppSpacing.space5
        : AppSpacing.space8;
  }
}