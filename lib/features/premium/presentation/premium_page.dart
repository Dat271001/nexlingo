import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_button_action.dart';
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
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(
      context,
      title: Text(context.l10n.billingTitle),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: widget.onClose ?? () => Navigator.of(context).maybePop(),
      ),
    ),
    body: SafeArea(
      top: false,
      child: widget.cubit == null
          ? _body(context, const BillingState(load: BillingLoad.failed))
          : BlocBuilder<BillingCubit, BillingState>(
              bloc: widget.cubit,
              builder: _body,
            ),
    ),
  );

  Widget _body(BuildContext context, BillingState state) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: () async {
        if (!state.busy) await widget.cubit?.load();
      },
      child: SingleChildScrollView(
        key: const Key('premiumScroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.billingCurrentPlan,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.space1),
                            Text(
                              state.plan?.value.replaceAll('_', ' ') ??
                                  (state.loading
                                      ? l.billingLoading
                                      : l.billingUnavailable),
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: AppSpacing.space2),
                            if (state.plan != null)
                              Text(
                                state.plan == BillingPlan.basic
                                    ? l.billingBasicAccess
                                    : l.billingPaidAccess,
                                style: theme.textTheme.bodyMedium,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space3),
                      ExcludeSemantics(
                        child: Image.asset(
                          'assets/rive/image.png',
                          width: 64,
                          height: 64,
                          cacheWidth: 192,
                        ),
                      ),
                    ],
                  ),
                  if (state.subscription case final subscription?) ...[
                    const SizedBox(height: AppSpacing.space2),
                    if (subscription.expiresAt case final date?)
                      Text(
                        l.billingExpires(
                          DateFormat.yMMMd(l.localeName).format(date),
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                    Text(
                      subscription.autoRenewing
                          ? l.billingAutoRenew
                          : l.billingNotRenewing,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.space5),
                  if (state.loading && state.catalog == null)
                    NexLingoSkeleton(
                      label: l.billingLoading,
                      child: const Column(
                        children: [
                          SkeletonBox(height: 200, width: double.infinity),
                          SizedBox(height: AppSpacing.space3),
                          SkeletonBox(height: 200, width: double.infinity),
                        ],
                      ),
                    )
                  else if (state.catalog?.products.isNotEmpty ?? false)
                    for (final product in state.catalog!.products) ...[
                      _BillingPlanCard(
                        product: product,
                        state: state,
                        onBuy: () => widget.cubit?.buy(product),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                    ]
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.space6,
                      ),
                      child: Text(
                        l.billingUnavailable,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (state.action != BillingAction.idle)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                      child: Text(
                        billingActionText(l, state.action),
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (state.load == BillingLoad.failed ||
                      state.offers.isEmpty && !state.loading)
                    TextButton.icon(
                      onPressed: widget.cubit == null || state.busy
                          ? null
                          : widget.cubit!.load,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l.billingReload),
                    ),
                  Text(
                    l.billingSecure,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.space2,
                    children: [
                      NexLingoButtonAction(
                        loading: state.action == BillingAction.restoring,
                        onPressed: widget.cubit == null || !state.canRestore
                            ? null
                            : () => widget.cubit!.restore(),
                        builder: (context, onPressed, loading) =>
                            TextButton.icon(
                              key: const Key('billingRestore'),
                              onPressed: onPressed,
                              icon: loading
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.restore_rounded),
                              label: Text(l.billingRestore),
                            ),
                      ),
                      if (state.subscription != null && state.catalog != null)
                        NexLingoButtonAction(
                          loading: state.managing,
                          onPressed: state.busy
                              ? null
                              : () => widget.cubit!.manage(widget.openLink),
                          builder: (context, onPressed, loading) =>
                              TextButton.icon(
                                key: const Key('billingManage'),
                                onPressed: onPressed,
                                icon: loading
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.open_in_new_rounded),
                                label: Text(l.billingManage),
                              ),
                        ),
                    ],
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => _open(AppExternalLinks.terms),
                        child: Text(l.registrationLegalTerms),
                      ),
                      TextButton(
                        onPressed: () => _open(AppExternalLinks.privacy),
                        child: Text(l.registrationLegalPrivacy),
                      ),
                      TextButton(
                        onPressed: () => _open(AppExternalLinks.support),
                        child: Text(l.premiumSupportAction),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(Uri uri) async {
    try {
      if (await widget.openLink(uri)) return;
    } on Object {
      /* Shared notification below; no platform error text. */
    }
    if (mounted) {
      AppNotification.showError(message: context.l10n.profileOpenLinkFailed);
    }
  }
}

final class _BillingPlanCard extends StatelessWidget {
  const _BillingPlanCard({
    required this.product,
    required this.state,
    required this.onBuy,
  });
  final BillingProduct product;
  final BillingState state;
  final VoidCallback onBuy;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = context.l10n;
    final offer = state.offers
        .where((p) => p.productId == product.id)
        .firstOrNull;
    final current = state.plan == product.plan;
    final loading = state.busy && state.productId == product.id;
    final period = offer == null
        ? null
        : RegExp(r'^P(\d+)([DWMY])$').firstMatch(offer.period);
    final count = period == null ? 0 : int.parse(period[1]!);
    final duration = switch (period?[2]) {
      'D' => l.billingDays(count),
      'W' => l.billingWeeks(count),
      'M' => l.billingMonths(count),
      'Y' => l.billingYears(count),
      _ => '',
    };
    return DecoratedBox(
      key: ValueKey('billingPlan-${product.plan.name}'),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(
          color: product.plan == BillingPlan.proMax
              ? colors.primary.withValues(alpha: .45)
              : colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  color: colors.primary,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Text(
                    product.plan.value.replaceAll('_', ' '),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (current)
                  Icon(
                    Icons.check_circle_rounded,
                    color: colors.primary,
                    semanticLabel: l.billingCurrent,
                  ),
              ],
            ),
            if (product.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(product.description, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.space4),
            if (offer != null)
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.space2,
                children: [
                  Text(
                    offer.price,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  Text(duration, style: theme.textTheme.bodySmall),
                ],
              )
            else if (state.loading)
              NexLingoSkeleton(
                label: l.billingQuerying,
                child: const SkeletonLine(fraction: .55),
              )
            else
              Text(l.billingUnavailable, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.space4),
            if (state.offered(product))
              NexLingoPrimaryButton(
                buttonKey: ValueKey('billingBuy-${product.plan.name}'),
                label: state.plan == BillingPlan.premium
                    ? l.billingUpgrade
                    : l.billingBuy,
                icon: Icons.arrow_forward_rounded,
                loading: loading,
                loadingLabel: loading
                    ? billingActionText(l, state.action)
                    : null,
                onPressed: state.canBuy(product) ? onBuy : null,
              )
            else if (state.plan != null)
              Text(
                current ? l.billingCurrent : l.billingIncluded,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
