import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../domain/billing_models.dart';
import 'billing_copy.dart';
import 'billing_cubit.dart';

final class PremiumPage extends StatefulWidget {
  const PremiumPage({
    this.cubit,
    this.onClose,
    this.openLink = openAppExternalLink,
    super.key,
  });
  final BillingCubit? cubit;
  final VoidCallback? onClose;
  final Future<bool> Function(Uri) openLink;
  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

final class _PremiumPageState extends State<PremiumPage>
    with WidgetsBindingObserver {
  BillingPlan? _selected;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(widget.cubit?.load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !(widget.cubit?.state.busy ?? true)) {
      unawaited(widget.cubit?.load());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.cubit == null
      ? _page(
          context,
          const BillingState(
            load: BillingLoad.unsupported,
            purchaseSupported: false,
          ),
        )
      : BlocBuilder<BillingCubit, BillingState>(
          bloc: widget.cubit,
          builder: _page,
        );

  Widget _page(BuildContext context, BillingState state) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final products = state.catalog?.products ?? const <BillingProduct>[];
    final selected =
        _selected ??
        products.where(state.offered).firstOrNull?.plan ??
        state.plan ??
        BillingPlan.basic;
    final product = products.where((p) => p.plan == selected).firstOrNull;
    return Scaffold(
      backgroundColor: colors.surface,
      body: DecoratedBox(
        key: const Key('premiumBackground'),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                colors.primary.withValues(alpha: .12),
                colors.surface,
              ),
              colors.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  key: const Key('billingClose'),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                  onPressed:
                      widget.onClose ?? () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    if (!state.busy) await widget.cubit?.load();
                  },
                  child: SingleChildScrollView(
                    key: const Key('premiumScroll'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 840),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space4,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l.billingTitle,
                                          style: theme.textTheme.headlineSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(
                                          height: AppSpacing.space2,
                                        ),
                                        Text(
                                          l.billingIntro,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                              ),
                                        ),
                                        if (state.plan case final current?) ...[
                                          const SizedBox(
                                            height: AppSpacing.space2,
                                          ),
                                          Text(
                                            '${l.billingCurrentPlan}: ${current.value.replaceAll('_', ' ')}',
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  color: colors.primary,
                                                ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.space2),
                                  ExcludeSemantics(
                                    child: Image.asset(
                                      'assets/rive/image.png',
                                      width: 88,
                                      height: 112,
                                      cacheWidth: 264,
                                    ),
                                  ),
                                ],
                              ),
                              if (state.subscription
                                  case final subscription?) ...[
                                if (subscription.expiresAt case final date?)
                                  Text(
                                    l.billingExpires(
                                      DateFormat.yMMMd(
                                        l.localeName,
                                      ).format(date),
                                    ),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                Text(
                                  subscription.autoRenewing
                                      ? l.billingAutoRenew
                                      : l.billingNotRenewing,
                                  style: theme.textTheme.bodySmall,
                                ),
                                TextButton(
                                  key: const Key('billingManage'),
                                  onPressed: state.busy || state.managing
                                      ? null
                                      : () => widget.cubit?.manage(
                                          widget.openLink,
                                        ),
                                  child: state.managing
                                      ? const SizedBox.square(
                                          dimension: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(l.billingManage),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.space5),
                              if (state.loading && products.isEmpty)
                                NexLingoSkeleton(
                                  label: l.billingLoading,
                                  child: const Row(
                                    children: [
                                      Expanded(child: SkeletonBox(height: 240)),
                                      SizedBox(width: 12),
                                      Expanded(child: SkeletonBox(height: 240)),
                                      SizedBox(width: 12),
                                      Expanded(child: SkeletonBox(height: 240)),
                                    ],
                                  ),
                                )
                              else if (products.isNotEmpty) ...[
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final minimum =
                                        MediaQuery.textScalerOf(
                                              context,
                                            ).scale(14) >
                                            19
                                        ? 176.0
                                        : 112.0;
                                    return SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: SizedBox(
                                        width: math.max(
                                          constraints.maxWidth,
                                          minimum * (products.length + 1) +
                                              12 * products.length,
                                        ),
                                        child: IntrinsicHeight(
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Expanded(
                                                child: _PlanOption(
                                                  plan: BillingPlan.basic,
                                                  state: state,
                                                  selected:
                                                      selected ==
                                                      BillingPlan.basic,
                                                  onTap: state.busy
                                                      ? null
                                                      : () => setState(
                                                          () => _selected =
                                                              BillingPlan.basic,
                                                        ),
                                                ),
                                              ),
                                              for (final p in products) ...[
                                                const SizedBox(
                                                  width: AppSpacing.space3,
                                                ),
                                                Expanded(
                                                  child: _PlanOption(
                                                    plan: p.plan,
                                                    product: p,
                                                    state: state,
                                                    selected:
                                                        selected == p.plan,
                                                    onTap: state.busy
                                                        ? null
                                                        : () => setState(
                                                            () => _selected =
                                                                p.plan,
                                                          ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: AppSpacing.space6),
                                Text(
                                  l.billingCompare,
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                _Comparison(
                                  products: products,
                                  selected: selected,
                                ),
                              ] else
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.space10,
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.auto_stories_outlined,
                                        size: 40,
                                        color: colors.primary,
                                      ),
                                      const SizedBox(height: AppSpacing.space4),
                                      Text(
                                        state.load == BillingLoad.unsupported
                                            ? l.billingNotOpen
                                            : l.billingUnavailable,
                                        style: theme.textTheme.titleMedium,
                                        textAlign: TextAlign.center,
                                      ),
                                      if (state.load ==
                                          BillingLoad.unsupported) ...[
                                        const SizedBox(
                                          height: AppSpacing.space2,
                                        ),
                                        Text(
                                          l.billingKeepLearning,
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              const SizedBox(height: AppSpacing.space6),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (product != null && state.offered(product))
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 840),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: NexLingoPrimaryButton(
                        buttonKey: const Key('billingCheckout'),
                        label: l.premiumUpgradeAction,
                        icon: Icons.arrow_upward_rounded,
                        loading: state.busy,
                        loadingLabel: state.preparing
                            ? l.billingQuerying
                            : billingActionText(l, state.action),
                        onPressed: state.canRequest(product)
                            ? () => widget.cubit?.checkout(product)
                            : null,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _planIcon(BillingPlan plan) => switch (plan) {
  BillingPlan.basic => Icons.spa_outlined,
  BillingPlan.premium => Icons.diamond_outlined,
  BillingPlan.proMax => Icons.workspace_premium_outlined,
};

String _pricePeriod(BuildContext context, StoreOffer offer) {
  final l = context.l10n;
  final match = RegExp(r'^P(\d+)([DWMY])$').firstMatch(offer.period);
  final count = match == null ? 0 : int.parse(match[1]!);
  return switch (match?[2]) {
    'D' => l.billingDays(count),
    'W' => l.billingWeeks(count),
    'M' => l.billingMonths(count),
    'Y' => l.billingYears(count),
    _ => '',
  };
}

final class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.plan,
    required this.state,
    required this.selected,
    required this.onTap,
    this.product,
  });
  final BillingPlan plan;
  final BillingProduct? product;
  final BillingState state;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final l = context.l10n;
    final offer = state.offers
        .where((o) => o.productId == product?.id)
        .firstOrNull;
    final accent = plan == BillingPlan.proMax ? c.tertiary : c.primary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        key: ValueKey('billingPlan-${plan.name}'),
        color: selected
            ? Color.alphaBlend(c.primary.withValues(alpha: .06), c.surface)
            : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          side: BorderSide(
            color: selected ? c.primary : c.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.large),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space2,
              vertical: AppSpacing.space5,
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: accent.withValues(alpha: .1),
                  child: Icon(_planIcon(plan), color: accent, size: 28),
                ),
                const SizedBox(height: AppSpacing.space3),
                Text(
                  plan.value.replaceAll('_', ' '),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.space4),
                if (plan == BillingPlan.basic)
                  Text(
                    l.billingFree,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: c.onSurfaceVariant,
                    ),
                  )
                else if (offer != null) ...[
                  Text(
                    offer.price,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    _pricePeriod(context, offer),
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ] else if (state.loading)
                  NexLingoSkeleton(
                    label: l.billingQuerying,
                    child: const SkeletonLine(),
                  )
                else
                  Text(
                    l.billingPriceUnavailable,
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                const Spacer(),
                const SizedBox(height: AppSpacing.space4),
                Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space2,
                    vertical: AppSpacing.space2,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? c.primary : c.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: selected ? c.primary : c.outlineVariant,
                    ),
                  ),
                  child: Text(
                    selected
                        ? l.billingSelected
                        : state.plan == plan
                        ? l.billingCurrent
                        : l.billingBuy,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: selected ? c.onPrimary : c.primary,
                    ),
                    textAlign: TextAlign.center,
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

final class _Comparison extends StatelessWidget {
  const _Comparison({required this.products, required this.selected});
  final List<BillingProduct> products;
  final BillingPlan selected;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final c = theme.colorScheme;
    final plans = [BillingPlan.basic, ...products.map((p) => p.plan)];
    Widget cell(String value, {BillingPlan? plan, bool heading = false}) =>
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space2,
            vertical: AppSpacing.space3,
          ),
          color: plan == selected ? c.primary.withValues(alpha: .06) : null,
          child: Text(
            value,
            style: heading
                ? theme.textTheme.labelLarge?.copyWith(color: c.primary)
                : theme.textTheme.bodySmall,
          ),
        );
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(
            constraints.maxWidth,
            (MediaQuery.textScalerOf(context).scale(14) > 19 ? 176.0 : 112.0) *
                plans.length,
          ),
          child: Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.top,
            border: TableBorder(
              horizontalInside: BorderSide(color: c.outlineVariant),
            ),
            children: [
              TableRow(
                children: [
                  for (final p in plans)
                    cell(p.value.replaceAll('_', ' '), plan: p, heading: true),
                ],
              ),
              TableRow(
                children: [
                  cell(l.billingBasicDescription, plan: BillingPlan.basic),
                  for (final p in products) cell(p.description, plan: p.plan),
                ],
              ),
              TableRow(
                children: [
                  cell(l.billingFree, plan: BillingPlan.basic),
                  for (final p in products)
                    cell(
                      l.billingDays(p.durationDays).replaceFirst('/ ', ''),
                      plan: p.plan,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
