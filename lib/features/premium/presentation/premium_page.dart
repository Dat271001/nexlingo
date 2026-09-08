import 'package:flutter/material.dart';

enum PremiumPlan {
  sixMonths,
  oneYear,
  lifetime,
}

final class PremiumPage extends StatefulWidget {
  const PremiumPage({
    this.onClose,
    this.onSupportPressed,
    this.onUpgradePressed,
    super.key,
  });

  final VoidCallback? onClose;
  final VoidCallback? onSupportPressed;
  final ValueChanged<PremiumPlan>? onUpgradePressed;

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

final class _PremiumPageState extends State<PremiumPage> {
  PremiumPlan _selectedPlan = PremiumPlan.oneYear;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _PremiumColors.background,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: _PremiumBackground(),
          ),

          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final metrics = _PremiumLayoutMetrics.fromHeight(
                  constraints.maxHeight,
                );

                return Column(
                  children: <Widget>[
                    /*
                     * =================================================
                     * MAIN CONTENT
                     * =================================================
                     */
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          18,
                          6,
                          18,
                          metrics.contentBottomPadding,
                        ),
                        child: Column(
                          children: <Widget>[
                            /*
                             * =========================================
                             * CLOSE BUTTON
                             * =========================================
                             */
                            Align(
                              alignment: Alignment.centerLeft,
                              child: _CloseButton(
                                size: metrics.closeButtonSize,
                                onPressed:
                                widget.onClose ??
                                        () {
                                      Navigator.of(
                                        context,
                                      ).maybePop();
                                    },
                              ),
                            ),

                            SizedBox(
                              height: metrics.afterCloseSpacing,
                            ),

                            /*
                             * =========================================
                             * HERO IMAGE
                             * =========================================
                             */
                            _PremiumHeroArtwork(
                              height: metrics.heroHeight,
                            ),

                            SizedBox(
                              height: metrics.heroTitleSpacing,
                            ),

                            /*
                             * =========================================
                             * TITLE
                             * =========================================
                             */
                            _PremiumTitle(
                              fontSize: metrics.titleSize,
                            ),

                            SizedBox(
                              height: metrics.subtitleTopSpacing,
                            ),

                            Text(
                              'Mở khóa toàn bộ lộ trình học,\n'
                                  'luyện phát âm và nội dung nâng cao.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: metrics.subtitleSize,
                                height: 1.32,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            SizedBox(
                              height: metrics.beforePlansSpacing,
                            ),

                            /*
                             * =========================================
                             * 6 MONTHS
                             * =========================================
                             */
                            _PlanCard(
                              height: metrics.planHeight,
                              selected:
                              _selectedPlan ==
                                  PremiumPlan.sixMonths,
                              title: '6 tháng',
                              description:
                              'Truy cập đầy đủ tính năng',
                              oldPrice: '1.099.000đ',
                              price: '690.000đ',
                              discount: '-38%',
                              onTap: () {
                                setState(() {
                                  _selectedPlan =
                                      PremiumPlan.sixMonths;
                                });
                              },
                            ),

                            SizedBox(
                              height: metrics.planSpacing,
                            ),

                            /*
                             * =========================================
                             * 1 YEAR - FEATURED
                             * =========================================
                             */
                            _PlanCard(
                              height: metrics.planHeight,
                              selected:
                              _selectedPlan ==
                                  PremiumPlan.oneYear,
                              title: '1 năm',
                              badge: 'Gói phổ biến nhất',
                              description:
                              'Truy cập đầy đủ tính năng\n'
                                  '+ Nội dung nâng cao',
                              oldPrice: '2.299.000đ',
                              price: '1.090.000đ',
                              discount: '-47%',
                              onTap: () {
                                setState(() {
                                  _selectedPlan =
                                      PremiumPlan.oneYear;
                                });
                              },
                            ),

                            SizedBox(
                              height: metrics.planSpacing,
                            ),

                            /*
                             * =========================================
                             * LIFETIME
                             * =========================================
                             */
                            _PlanCard(
                              height: metrics.planHeight,
                              selected:
                              _selectedPlan ==
                                  PremiumPlan.lifetime,
                              title: 'Trọn đời',
                              description:
                              'Truy cập vĩnh viễn\n'
                                  'Mua 1 lần – Dùng mãi mãi',
                              oldPrice: '3.499.000đ',
                              price: '1.490.000đ',
                              discount: '-42%',
                              onTap: () {
                                setState(() {
                                  _selectedPlan =
                                      PremiumPlan.lifetime;
                                });
                              },
                            ),

                            SizedBox(
                              height: metrics.supportSpacing,
                            ),

                            /*
                             * =========================================
                             * SUPPORT
                             * =========================================
                             */
                            _SupportCard(
                              height: metrics.supportHeight,
                              onPressed:
                              widget.onSupportPressed ??
                                      () {},
                            ),
                          ],
                        ),
                      ),
                    ),

                    /*
                     * =================================================
                     * STICKY PURCHASE AREA
                     * =================================================
                     */
                    _PremiumBottomArea(
                      compact: metrics.compact,
                      onUpgradePressed: () {
                        widget.onUpgradePressed?.call(
                          _selectedPlan,
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/* =============================================================================
 * RESPONSIVE METRICS
 * =============================================================================
 */

final class _PremiumLayoutMetrics {
  const _PremiumLayoutMetrics({
    required this.compact,
    required this.heroHeight,
    required this.closeButtonSize,
    required this.titleSize,
    required this.subtitleSize,
    required this.planHeight,
    required this.planSpacing,
    required this.supportHeight,
    required this.afterCloseSpacing,
    required this.heroTitleSpacing,
    required this.subtitleTopSpacing,
    required this.beforePlansSpacing,
    required this.supportSpacing,
    required this.contentBottomPadding,
  });

  factory _PremiumLayoutMetrics.fromHeight(
      double height,
      ) {
    /*
     * Các máy khoảng 700-760 logical pixels
     * phải compact mạnh để nhìn được gần như full screen.
     */
    if (height < 750) {
      return const _PremiumLayoutMetrics(
        compact: true,
        heroHeight: 150,
        closeButtonSize: 40,
        titleSize: 27,
        subtitleSize: 13.5,
        planHeight: 80,
        planSpacing: 9,
        supportHeight: 64,
        afterCloseSpacing: 0,
        heroTitleSpacing: 3,
        subtitleTopSpacing: 10,
        beforePlansSpacing: 16,
        supportSpacing: 16,
        contentBottomPadding: 12,
      );
    }

    if (height < 850) {
      return const _PremiumLayoutMetrics(
        compact: false,
        heroHeight: 178,
        closeButtonSize: 42,
        titleSize: 29,
        subtitleSize: 14,
        planHeight: 86,
        planSpacing: 11,
        supportHeight: 68,
        afterCloseSpacing: 0,
        heroTitleSpacing: 5,
        subtitleTopSpacing: 11,
        beforePlansSpacing: 18,
        supportSpacing: 18,
        contentBottomPadding: 14,
      );
    }

    return const _PremiumLayoutMetrics(
      compact: false,
      heroHeight: 200,
      closeButtonSize: 44,
      titleSize: 31,
      subtitleSize: 15,
      planHeight: 92,
      planSpacing: 12,
      supportHeight: 72,
      afterCloseSpacing: 2,
      heroTitleSpacing: 6,
      subtitleTopSpacing: 12,
      beforePlansSpacing: 20,
      supportSpacing: 20,
      contentBottomPadding: 16,
    );
  }

  final bool compact;

  final double heroHeight;
  final double closeButtonSize;

  final double titleSize;
  final double subtitleSize;

  final double planHeight;
  final double planSpacing;

  final double supportHeight;

  final double afterCloseSpacing;
  final double heroTitleSpacing;
  final double subtitleTopSpacing;
  final double beforePlansSpacing;
  final double supportSpacing;
  final double contentBottomPadding;
}

/* =============================================================================
 * COLORS
 * =============================================================================
 */

abstract final class _PremiumColors {
  static const Color background = Color(0xFF03122C);
  static const Color backgroundDark = Color(0xFF01091A);

  static const Color surface = Color(0xFF0C2244);
  static const Color surfaceSelected = Color(0xFF0C2F60);

  static const Color primary = Color(0xFF2563EB);
  static const Color primaryBright = Color(0xFF20BFFF);

  static const Color cyan = Color(0xFF28D7FF);

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFA8B8D2);

  static const Color border = Color(0xFF294873);
}

/* =============================================================================
 * BACKGROUND
 * =============================================================================
 */

final class _PremiumBackground extends StatelessWidget {
  const _PremiumBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.72),
          radius: 1.18,
          colors: <Color>[
            Color(0xFF0C4A96),
            Color(0xFF062B61),
            _PremiumColors.background,
            _PremiumColors.backgroundDark,
          ],
          stops: <double>[
            0,
            0.30,
            0.67,
            1,
          ],
        ),
      ),
    );
  }
}

/* =============================================================================
 * CLOSE
 * =============================================================================
 */

final class _CloseButton extends StatelessWidget {
  const _CloseButton({
    required this.size,
    required this.onPressed,
  });

  final double size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: Colors.white.withValues(
            alpha: 0.07,
          ),
          side: BorderSide(
            color: Colors.white.withValues(
              alpha: 0.27,
            ),
          ),
        ),
        icon: Icon(
          Icons.close_rounded,
          color: Colors.white,
          size: size * 0.5,
        ),
      ),
    );
  }
}

/* =============================================================================
 * HERO
 * =============================================================================
 */

final class _PremiumHeroArtwork
    extends StatelessWidget {
  const _PremiumHeroArtwork({
    required this.height,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          /*
           * Glow hòa asset vào background.
           */
          Container(
            width: height,
            height: height,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(
                    0xFF22AEFF,
                  ).withValues(
                    alpha: 0.24,
                  ),
                  blurRadius: 70,
                  spreadRadius: 12,
                ),
              ],
            ),
          ),


          Image.asset(
            'assets/images/premium/premium_hero.png',
            width: double.infinity,
            height: height,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (
                context,
                error,
                stackTrace,
                ) {

              return _HeroFallback(
                height: height,
              );
            },
          ),
        ],
      ),
    );
  }
}

final class _HeroFallback extends StatelessWidget {
  const _HeroFallback({
    required this.height,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: height * 0.70,
        height: height * 0.70,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            34,
          ),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFF38C8FF),
              Color(0xFF1667E8),
              Color(0xFF0D3E9E),
            ],
          ),
          border: Border.all(
            color: Colors.white54,
            width: 2,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: _PremiumColors.primaryBright
                  .withValues(
                alpha: 0.40,
              ),
              blurRadius: 40,
            ),
          ],
        ),
        child: const Icon(
          Icons.workspace_premium_rounded,
          color: Colors.white,
          size: 68,
        ),
      ),
    );
  }
}

/* =============================================================================
 * TITLE
 * =============================================================================
 */

final class _PremiumTitle extends StatelessWidget {
  const _PremiumTitle({
    required this.fontSize,
  });

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: ShaderMask(
        shaderCallback: (bounds) {
          return const LinearGradient(
            colors: <Color>[
              Colors.white,
              Color(0xFFCCF2FF),
              Color(0xFF38BDFF),
            ],
          ).createShader(bounds);
        },
        child: Text(
          'NEXLINGO PREMIUM',
          maxLines: 1,
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            height: 1,
            letterSpacing: -0.7,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

/* =============================================================================
 * PLAN CARD
 * =============================================================================
 */

final class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.height,
    required this.selected,
    required this.title,
    required this.description,
    required this.oldPrice,
    required this.price,
    required this.discount,
    required this.onTap,
    this.badge,
  });

  final double height;

  final bool selected;

  final String title;
  final String description;
  final String oldPrice;
  final String price;
  final String discount;
  final String? badge;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 180,
          ),
          curve: Curves.easeOutCubic,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: selected
                  ? const <Color>[
                Color(0xFF10396F),
                Color(0xFF0A234A),
              ]
                  : const <Color>[
                Color(0xFF102A51),
                Color(0xFF0A1E3D),
              ],
            ),
            borderRadius: BorderRadius.circular(
              20,
            ),
            border: Border.all(
              color: selected
                  ? _PremiumColors.cyan
                  : _PremiumColors.border,
              width: selected ? 1.8 : 1,
            ),
            boxShadow: selected
                ? <BoxShadow>[
              BoxShadow(
                color: _PremiumColors.cyan
                    .withValues(
                  alpha: 0.17,
                ),
                blurRadius: 18,
              ),
            ]
                : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  15,
                  11,
                  13,
                  10,
                ),
                child: Row(
                  children: <Widget>[
                    /*
                     * ===============================================
                     * RADIO
                     * ===============================================
                     */
                    _PlanRadio(
                      selected: selected,
                    ),

                    const SizedBox(width: 12),

                    /*
                     * ===============================================
                     * PLAN INFO
                     * ===============================================
                     */
                    Expanded(
                      flex: 55,
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    height: 1,
                                    fontWeight:
                                    FontWeight.w800,
                                  ),
                                ),
                              ),

                              if (badge != null) ...<Widget>[
                                const SizedBox(width: 7),

                                Flexible(
                                  child: Container(
                                    padding:
                                    const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration:
                                    BoxDecoration(
                                      color:
                                      _PremiumColors
                                          .primary,
                                      borderRadius:
                                      BorderRadius.circular(
                                        100,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize:
                                      MainAxisSize.min,
                                      children: <Widget>[
                                        const Icon(
                                          Icons.star_rounded,
                                          color: Colors.white,
                                          size: 11,
                                        ),

                                        const SizedBox(
                                          width: 3,
                                        ),

                                        Flexible(
                                          child: Text(
                                            badge!,
                                            maxLines: 1,
                                            overflow:
                                            TextOverflow
                                                .ellipsis,
                                            style:
                                            const TextStyle(
                                              color:
                                              Colors.white,
                                              fontSize: 9.5,
                                              height: 1,
                                              fontWeight:
                                              FontWeight
                                                  .w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),

                          const SizedBox(height: 7),

                          Row(
                            crossAxisAlignment:
                            CrossAxisAlignment.center,
                            children: <Widget>[
                              Container(
                                width: 24,
                                height: 24,
                                alignment:
                                Alignment.center,
                                decoration:
                                BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                    _PremiumColors
                                        .primaryBright
                                        .withValues(
                                      alpha: 0.55,
                                    ),
                                  ),
                                ),
                                child: const Icon(
                                  Icons
                                      .workspace_premium_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                              ),

                              const SizedBox(width: 7),

                              Expanded(
                                child: Text(
                                  description,
                                  maxLines: 2,
                                  overflow:
                                  TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _PremiumColors
                                        .textSecondary,
                                    fontSize: 11.5,
                                    height: 1.23,
                                    fontWeight:
                                    FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 10),

                    /*
                     * ===============================================
                     * PRICE
                     * ===============================================
                     */
                    Expanded(
                      flex: 35,
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        crossAxisAlignment:
                        CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            oldPrice,
                            maxLines: 1,
                            style: TextStyle(
                              color: Colors.white
                                  .withValues(
                                alpha: 0.62,
                              ),
                              fontSize: 12,
                              height: 1.1,
                              decoration:
                              TextDecoration.lineThrough,
                              decorationColor:
                              Colors.white70,
                              decorationThickness: 1.5,
                            ),
                          ),

                          const SizedBox(height: 3),

                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment:
                            Alignment.centerRight,
                            child: Text(
                              price,
                              maxLines: 1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                height: 1,
                                fontWeight:
                                FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              /*
               * ===============================================
               * DISCOUNT BADGE
               * ===============================================
               */
              Positioned(
                top: -10,
                right: 8,
                child: _DiscountBadge(
                  text: discount,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* =============================================================================
 * RADIO
 * =============================================================================
 */

final class _PlanRadio extends StatelessWidget {
  const _PlanRadio({
    required this.selected,
  });

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(
        milliseconds: 160,
      ),
      width: 28,
      height: 28,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected
              ? _PremiumColors.cyan
              : Colors.white.withValues(
            alpha: 0.92,
          ),
          width: 1.8,
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 160,
        ),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected
              ? _PremiumColors.cyan
              : Colors.transparent,
          boxShadow: selected
              ? <BoxShadow>[
            BoxShadow(
              color: _PremiumColors.cyan
                  .withValues(
                alpha: 0.55,
              ),
              blurRadius: 8,
            ),
          ]
              : null,
        ),
      ),
    );
  }
}

/* =============================================================================
 * DISCOUNT BADGE
 * =============================================================================
 */

final class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF39C6FF),
            Color(0xFF0874F2),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(7),
          topRight: Radius.circular(7),
          bottomLeft: Radius.circular(7),
          bottomRight: Radius.circular(13),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _PremiumColors.primary
                .withValues(
              alpha: 0.22,
            ),
            blurRadius: 8,
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

/* =============================================================================
 * SUPPORT
 * =============================================================================
 */

final class _SupportCard extends StatelessWidget {
  const _SupportCard({
    required this.height,
    required this.onPressed,
  });

  final double height;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF082042),
        borderRadius: BorderRadius.circular(
          18,
        ),
        border: Border.all(
          color: _PremiumColors.border,
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xFF28B8FF),
                  Color(0xFF1856DF),
                ],
              ),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),

          const SizedBox(width: 10),

          const Expanded(
            child: Column(
              mainAxisAlignment:
              MainAxisAlignment.center,
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Bạn cần tư vấn lộ trình học\n'
                      'hoặc hỗ trợ?',
                  maxLines: 2,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  'NexLingo luôn sẵn sàng giúp bạn!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color:
                    _PremiumColors.textSecondary,
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          SizedBox(
            height: 36,
            child: OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(
                  color:
                  _PremiumColors.primaryBright,
                ),
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 15,
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Hỗ trợ',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(width: 2),

                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* =============================================================================
 * BOTTOM PURCHASE AREA
 * =============================================================================
 */

final class _PremiumBottomArea extends StatelessWidget {
  const _PremiumBottomArea({
    required this.compact,
    required this.onUpgradePressed,
  });

  final bool compact;
  final VoidCallback onUpgradePressed;

  @override
  Widget build(BuildContext context) {
    final bottom =
        MediaQuery.paddingOf(context).bottom;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        18,
        compact ? 9 : 11,
        18,
        bottom + (compact ? 7 : 9),
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF5F9FF),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const _PremiumBenefits(),

          SizedBox(
            height: compact ? 8 : 10,
          ),

          /*
           * =========================================================
           * REAL BUTTON
           * =========================================================
           */
          SizedBox(
            width: double.infinity,
            height: compact ? 48 : 52,
            child: FilledButton.icon(
              onPressed: onUpgradePressed,
              style: FilledButton.styleFrom(
                backgroundColor:
                _PremiumColors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.zero,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                    16,
                  ),
                ),
                textStyle: TextStyle(
                  fontSize: compact ? 16 : 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              icon: Icon(
                Icons.workspace_premium_rounded,
                size: compact ? 20 : 22,
              ),
              label: const Text(
                'Nâng cấp ngay',
              ),
            ),
          ),

          const SizedBox(height: 6),

          const Row(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.lock_rounded,
                color: Color(0xFF9AAAC2),
                size: 13,
              ),

              SizedBox(width: 5),

              Text(
                'Thanh toán an toàn & bảo mật',
                style: TextStyle(
                  color: Color(0xFF9AAAC2),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/* =============================================================================
 * BENEFITS
 * =============================================================================
 */

final class _PremiumBenefits extends StatelessWidget {
  const _PremiumBenefits();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: <Widget>[
        Expanded(
          child: _BenefitItem(
            icon: Icons.shield_rounded,
            title: 'Học mọi lúc',
            subtitle: 'Không giới hạn',
          ),
        ),

        SizedBox(width: 5),

        Expanded(
          child: _BenefitItem(
            icon: Icons.school_rounded,
            title: 'Nội dung',
            subtitle: 'Độc quyền',
          ),
        ),

        SizedBox(width: 5),

        Expanded(
          child: _BenefitItem(
            icon: Icons.bar_chart_rounded,
            title: 'Tiến độ',
            subtitle: 'Cá nhân hóa',
          ),
        ),
      ],
    );
  }
}

final class _BenefitItem extends StatelessWidget {
  const _BenefitItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 31,
          height: 31,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _PremiumColors.primary
                .withValues(
              alpha: 0.10,
            ),
          ),
          child: Icon(
            icon,
            color: _PremiumColors.primary,
            size: 16,
          ),
        ),

        const SizedBox(width: 6),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF10254A),
                  fontSize: 9.5,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF71829D),
                  fontSize: 8.8,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}