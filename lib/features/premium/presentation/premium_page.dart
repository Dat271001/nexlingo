import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

enum PremiumPlan { sixMonths, oneYear, lifetime }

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
    final l = context.l10n;
    final theme = Theme.of(context);
    // These are the existing main-branch offers, not the paused VNPAY catalog.
    final offers = [
      (
        PremiumPlan.sixMonths,
        l.premiumSixMonths,
        l.premiumFullAccess,
        '1.099.000đ',
        '690.000đ',
        '-38%',
      ),
      (
        PremiumPlan.oneYear,
        l.premiumOneYear,
        l.premiumAdvancedAccess,
        '2.299.000đ',
        '1.090.000đ',
        '-47%',
      ),
      (
        PremiumPlan.lifetime,
        l.premiumLifetime,
        l.premiumLifetimeAccess,
        '3.499.000đ',
        '1.490.000đ',
        '-42%',
      ),
    ];
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: context.appColors.primarySubtle,
        title: Text(l.premiumTitle),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed:
              widget.onClose ??
              () {
                Navigator.of(context).maybePop();
              },
        ),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
            final inlineAction = constraints.maxHeight < 400 || largeText;
            final action = NexLingoPrimaryButton(
              buttonKey: const Key('premiumUpgrade'),
              label: l.premiumUpgradeAction,
              icon: Icons.workspace_premium_outlined,
              onPressed: () => widget.onUpgradePressed?.call(_selectedPlan),
            );
            final security = Text(
              l.premiumSecurePayment,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            );
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    key: const Key('premiumScroll'),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: NexLingoLayeredContent(
                          header: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ExcludeSemantics(
                                child: Image.asset(
                                  'assets/rive/image.png',
                                  height: AppSpacing.space20,
                                  cacheHeight: 240,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.low,
                                  errorBuilder: (context, error, stackTrace) =>
                                      SizedBox(
                                        height: 128,
                                        child: Icon(
                                          Icons.workspace_premium_outlined,
                                          size: 64,
                                          color: theme.colorScheme.tertiary,
                                        ),
                                      ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.space3),
                              Text(
                                l.premiumTitle,
                                style: theme.textTheme.headlineMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppSpacing.space2),
                              Text(
                                l.premiumSubtitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final offer in offers) ...[
                                _PlanCard(
                                  key: ValueKey('premiumPlan-${offer.$1.name}'),
                                  title: offer.$2,
                                  description: offer.$3,
                                  oldPrice: offer.$4,
                                  price: offer.$5,
                                  discount: offer.$6,
                                  badge: offer.$1 == PremiumPlan.oneYear
                                      ? l.premiumPopular
                                      : null,
                                  selected: _selectedPlan == offer.$1,
                                  onTap: () =>
                                      setState(() => _selectedPlan = offer.$1),
                                ),
                                const SizedBox(height: AppSpacing.space3),
                              ],
                              const SizedBox(height: AppSpacing.space2),
                              _Benefits(),
                              const SizedBox(height: AppSpacing.space5),
                              Text(
                                l.premiumSupportTitle,
                                style: theme.textTheme.titleMedium,
                              ),
                              NexLingoNavigationRow(
                                icon: Icons.support_agent_outlined,
                                title: l.premiumSupportAction,
                                subtitle: l.premiumSupportSubtitle,
                                onTap: widget.onSupportPressed ?? () {},
                              ),
                              if (inlineAction) ...[
                                const SizedBox(height: AppSpacing.space5),
                                action,
                                const SizedBox(height: AppSpacing.space2),
                                security,
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (!inlineAction)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border(
                        top: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              action,
                              const SizedBox(height: AppSpacing.space2),
                              security,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

final class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.description,
    required this.oldPrice,
    required this.price,
    required this.discount,
    required this.selected,
    required this.onTap,
    this.badge,
    super.key,
  });
  final String title, description, oldPrice, price, discount;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.large);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    selected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: selected ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      if (badge != null) ...[
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          badge!,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      Wrap(
                        spacing: AppSpacing.space2,
                        runSpacing: AppSpacing.space1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(price, style: theme.textTheme.titleMedium),
                          Text(
                            oldPrice,
                            style: theme.textTheme.bodySmall?.copyWith(
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          Text(
                            discount,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _Benefits extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final items = [
      (Icons.shield_outlined, l.premiumAnytime, l.premiumUnlimited),
      (Icons.school_outlined, l.premiumContent, l.premiumExclusive),
      (Icons.bar_chart_rounded, l.premiumProgress, l.premiumPersonalized),
    ];
    return Wrap(
      spacing: AppSpacing.space4,
      runSpacing: AppSpacing.space3,
      children: [
        for (final item in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(
                  item.$1,
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Flexible(
                child: Text(
                  '${item.$2} · ${item.$3}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
