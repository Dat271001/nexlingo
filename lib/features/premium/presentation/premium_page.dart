import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../domain/billing_models.dart';
import 'billing_copy.dart';
import 'billing_cubit.dart';
import 'premium_loading.dart';
import 'premium_plan_comparison.dart';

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
  bool _startingCheckout = false;

  Future<void> _openLegal(Uri uri) async {
    try {
      if (await widget.openLink(uri)) return;
    } on Object {
      // Use the shared link failure message for launcher errors.
    }
    if (mounted) {
      AppNotification.showError(message: context.l10n.profileOpenLinkFailed);
    }
  }

  Future<void> _checkout(BillingProduct product) async {
    if (_startingCheckout) {
      return;
    }
    setState(() => _startingCheckout = true);
    try {
      // Paint the locked button before Play can cover the Flutter surface.
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) {
        await widget.cubit?.checkout(product);
      }
    } finally {
      if (mounted) {
        setState(() => _startingCheckout = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(widget.cubit?.load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !_startingCheckout &&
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
      : BlocConsumer<BillingCubit, BillingState>(
          bloc: widget.cubit,
          listenWhen: (previous, next) =>
              next.load == BillingLoad.initial &&
              next.noticeId == 0 &&
              next.action == BillingAction.idle,
          listener: (_, state) {
            _selected = null;
            unawaited(widget.cubit?.load());
          },
          builder: _page,
        );

  Widget _page(BuildContext context, BillingState state) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final busy = _startingCheckout || state.busy;
    final products = state.catalog?.products ?? const <BillingProduct>[];
    final apple = defaultTargetPlatform == TargetPlatform.iOS;
    final retry =
        !state.loading &&
        state.load != BillingLoad.unsupported &&
        (state.planUnavailable ||
            state.load == BillingLoad.failed ||
            (state.load == BillingLoad.ready &&
                (products.isEmpty ||
                    products.any(
                      (p) => !state.offers.any((o) => o.productId == p.id),
                    ))));
    final coldLoading = state.loading && products.isEmpty;
    const plans = BillingPlan.values;
    final selected =
        (plans.contains(_selected) ? _selected : null) ??
        products.where(state.offered).firstOrNull?.plan ??
        state.displayedPlan ??
        BillingPlan.premium;
    final product = products.where((p) => p.plan == selected).firstOrNull;
    final renewal =
        selected == state.displayedPlan && selected != BillingPlan.basic;
    final hasPrice =
        product != null &&
        state.offers.any(
          (offer) =>
              offer.productId == product.id && offer.price.trim().isNotEmpty,
        );
    // Apple manages subscriptions at account level, even before a restore.
    final canManage =
        widget.cubit != null &&
        !busy &&
        !state.managing &&
        state.action != BillingAction.pending &&
        (apple ||
            (state.subscription != null &&
                state.catalog != null &&
                state.purchaseSupported &&
                state.load == BillingLoad.ready));
    final canRenew =
        canManage &&
        (apple ||
            (!state.planUnavailable &&
                hasPrice &&
                state.subscription?.productId == product.id));
    final manageLowerPlan =
        state.displayedPlan != null &&
        selected.index < state.displayedPlan!.index &&
        (apple || state.subscription != null);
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
                colors.primary.withValues(alpha: .04),
                colors.surface,
              ),
              colors.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    key: const Key('billingClose'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    icon: const Icon(Icons.close_rounded),
                    onPressed:
                        widget.onClose ??
                        () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
              Expanded(
                child: NexLingoRefreshIndicator(
                  onRefresh: () async {
                    if (!busy) {
                      await widget.cubit?.load();
                    }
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
                              if (state.sandboxSubscription case final test?)
                                Text(
                                  '${l.billingTestSubscription} · ${billingPlanLabel(context, test.plan)}',
                                  style: theme.textTheme.bodyMedium,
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
                                  onPressed: busy || state.managing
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
                              if (coldLoading)
                                PremiumLoading(
                                  planCount: BillingPlan.values.length,
                                )
                              else ...[
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final stacked =
                                        plans.length == 1 ||
                                        constraints.maxWidth < 280 ||
                                        MediaQuery.textScalerOf(
                                              context,
                                            ).scale(14) >
                                            18;
                                    final options = [
                                      for (final plan in plans)
                                        _PlanOption(
                                          plan: plan,
                                          product: products
                                              .where((p) => p.plan == plan)
                                              .firstOrNull,
                                          state: state,
                                          selected: selected == plan,
                                          horizontal: stacked,
                                          onTap: busy
                                              ? null
                                              : () => setState(
                                                  () => _selected = plan,
                                                ),
                                        ),
                                    ];
                                    if (stacked) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (
                                            var i = 0;
                                            i < options.length;
                                            i++
                                          ) ...[
                                            if (i > 0)
                                              const SizedBox(
                                                height: AppSpacing.space2,
                                              ),
                                            options[i],
                                          ],
                                        ],
                                      );
                                    }
                                    return IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (
                                            var i = 0;
                                            i < options.length;
                                            i++
                                          ) ...[
                                            if (i > 0)
                                              const SizedBox(
                                                width: AppSpacing.space2,
                                              ),
                                            Expanded(child: options[i]),
                                          ],
                                        ],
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
                                PremiumPlanComparison(
                                  plans: plans,
                                  selected: selected,
                                  products: products,
                                ),
                              ],
                              if (!coldLoading && products.isEmpty)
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
                              if (retry)
                                TextButton.icon(
                                  key: const Key('billingReload'),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: Text(l.billingReload),
                                  onPressed: busy ? null : widget.cubit?.load,
                                ),
                              if (apple && !coldLoading) ...[
                                const SizedBox(height: AppSpacing.space4),
                                Text(
                                  l.billingAppleRenewal,
                                  style: theme.textTheme.bodySmall,
                                ),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  children: [
                                    if (state.purchaseSupported)
                                      TextButton(
                                        key: const Key('billingRestore'),
                                        onPressed:
                                            state.canRestore && !state.preparing
                                            ? widget.cubit?.restore
                                            : null,
                                        child: Text(l.billingRestore),
                                      ),
                                    if (state.subscription == null)
                                      TextButton(
                                        key: const Key('billingManage'),
                                        onPressed: state.managing || busy
                                            ? null
                                            : () => widget.cubit?.manage(
                                                widget.openLink,
                                              ),
                                        child: Text(l.billingManage),
                                      ),
                                    TextButton(
                                      key: const Key('billingTerms'),
                                      onPressed: () =>
                                          _openLegal(AppExternalLinks.terms),
                                      child: Text(l.profileTermsOfService),
                                    ),
                                    TextButton(
                                      key: const Key('billingPrivacy'),
                                      onPressed: () =>
                                          _openLegal(AppExternalLinks.privacy),
                                      child: Text(l.profilePrivacyPolicy),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: AppSpacing.space6),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (coldLoading)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: ContentConstraints.formMaxWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: NexLingoSkeleton(
                        key: const Key('billingCheckoutLoading'),
                        label: l.billingLoading,
                        child: const SkeletonBox(
                          height: 52,
                          width: double.infinity,
                        ),
                      ),
                    ),
                  ),
                )
              else if ((product != null && state.offered(product)) ||
                  (renewal && (apple || product != null)))
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: ContentConstraints.formMaxWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: NexLingoPrimaryButton(
                        buttonKey: const Key('billingCheckout'),
                        label: renewal
                            ? l.billingRenew
                            : l.premiumUpgradeAction,
                        icon: renewal
                            ? Icons.autorenew_rounded
                            : Icons.arrow_upward_rounded,
                        loading: busy || state.managing,
                        loadingLabel: state.managing
                            ? l.billingRenew
                            : state.preparing ||
                                  (_startingCheckout &&
                                      state.action == BillingAction.idle)
                            ? l.billingQuerying
                            : billingActionText(l, state.action),
                        onPressed: renewal
                            ? (canRenew
                                  ? () => widget.cubit?.manage(widget.openLink)
                                  : null)
                            : (product != null &&
                                      hasPrice &&
                                      state.load == BillingLoad.ready &&
                                      !state.managing &&
                                      !_startingCheckout &&
                                      state.canRequest(product)
                                  ? () => _checkout(product)
                                  : null),
                      ),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: NexLingoPrimaryButton(
                    buttonKey: const Key('billingPlanStatus'),
                    label: state.action == BillingAction.pending
                        ? billingActionText(l, state.action)
                        : manageLowerPlan
                        ? l.billingManage
                        : selected == state.displayedPlan
                        ? l.billingYourPlan
                        : l.billingUnavailable,
                    onPressed: manageLowerPlan && canManage
                        ? () => widget.cubit?.manage(widget.openLink)
                        : null,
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
  if (defaultTargetPlatform == TargetPlatform.iOS && offer.period == 'P1M') {
    return l.billingAppleMonth;
  }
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
    required this.horizontal,
    this.product,
  });
  final BillingPlan plan;
  final BillingProduct? product;
  final BillingState state;
  final bool selected;
  final bool horizontal;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final l = context.l10n;
    final offer = state.offers
        .where((o) => o.productId == product?.id && o.price.trim().isNotEmpty)
        .firstOrNull;
    final accent = plan == BillingPlan.proMax ? c.tertiary : c.primary;
    final planSurface = switch (plan) {
      BillingPlan.basic => c.surface,
      BillingPlan.premium => c.primaryContainer.withValues(alpha: .55),
      BillingPlan.proMax => c.tertiaryContainer.withValues(alpha: .65),
    };
    final name = Text(
      billingPlanLabel(context, plan),
      style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
      textAlign: horizontal ? TextAlign.start : TextAlign.center,
    );
    final purpose = Text(
      switch (plan) {
        BillingPlan.basic => l.billingBasicFocus,
        BillingPlan.premium => l.billingPremiumFocus,
        BillingPlan.proMax => l.billingProFocus,
      },
      style: theme.textTheme.bodySmall?.copyWith(color: c.onSurfaceVariant),
      textAlign: horizontal ? TextAlign.start : TextAlign.center,
    );
    final price = plan == BillingPlan.basic
        ? Text(l.billingFree, style: theme.textTheme.titleSmall)
        : offer != null
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                offer.price,
                style: theme.textTheme.titleSmall?.copyWith(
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
            ],
          )
        : state.loading
        ? NexLingoSkeleton(
            label: l.billingQuerying,
            child: const SkeletonLine(),
          )
        : Semantics(
            label: l.billingPriceUnavailable,
            child: const ExcludeSemantics(
              child: Text('--', textAlign: TextAlign.center),
            ),
          );
    final badge = state.displayedPlan == plan
        ? Container(
            key: ValueKey('billingCurrentBadge-${plan.name}'),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space2,
              vertical: AppSpacing.space1,
            ),
            decoration: BoxDecoration(
              color: plan == BillingPlan.proMax
                  ? c.tertiaryContainer
                  : c.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: Text(
              l.billingYourPlan,
              style: theme.textTheme.labelSmall?.copyWith(
                color: plan == BillingPlan.proMax
                    ? c.onTertiaryContainer
                    : c.onPrimaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
          )
        : const SizedBox(height: AppSpacing.space6);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        key: ValueKey('billingPlan-${plan.name}'),
        color: planSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          side: BorderSide(
            color: selected ? accent : c.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.large),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space2,
              vertical: AppSpacing.space3,
            ),
            child: horizontal
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(_planIcon(plan), color: accent, size: 24),
                          const SizedBox(width: AppSpacing.space3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [name, purpose],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      price,
                      const SizedBox(height: AppSpacing.space2),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: badge,
                      ),
                    ],
                  )
                : Column(
                    children: [
                      badge,
                      const SizedBox(height: AppSpacing.space2),
                      Icon(_planIcon(plan), color: accent, size: 24),
                      const SizedBox(height: AppSpacing.space2),
                      name,
                      const SizedBox(height: AppSpacing.space1),
                      purpose,
                      const SizedBox(height: AppSpacing.space3),
                      price,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
