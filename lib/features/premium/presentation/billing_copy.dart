import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import '../domain/billing_models.dart';
import 'billing_cubit.dart';

String billingProblemText(AppLocalizations l, BillingProblem problem) =>
    switch (problem) {
      BillingProblem.invalidPurchase => l.billingInvalidPurchase,
      BillingProblem.otherAccount => l.billingOtherAccount,
      BillingProblem.configuration ||
      BillingProblem.planNotFound => l.billingConfiguration,
      BillingProblem.unavailable ||
      BillingProblem.storeUnavailable => l.billingStoreUnavailable,
      BillingProblem.network => l.billingNetwork,
      BillingProblem.refresh => l.billingRefreshFailed,
      BillingProblem.completion => l.billingCompletionFailed,
      BillingProblem.link => l.profileOpenLinkFailed,
      BillingProblem.unknown => l.billingError,
    };

String billingActionText(AppLocalizations l, BillingAction action) =>
    switch (action) {
      BillingAction.launching => l.billingLaunching,
      BillingAction.waiting => l.billingWaiting,
      BillingAction.verifying => l.billingVerifying,
      BillingAction.restoring => l.billingRestoring,
      BillingAction.pending => l.billingPending,
      BillingAction.idle => '',
    };

final class BillingFeedback extends StatelessWidget {
  const BillingFeedback({required this.cubit, required this.child, super.key});
  final BillingCubit cubit;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      BlocListener<BillingCubit, BillingState>(
        bloc: cubit,
        listenWhen: (previous, next) => previous.noticeId != next.noticeId,
        listener: (context, state) {
          final l = context.l10n;
          if (state.problem case final problem?) {
            AppNotification.showError(message: billingProblemText(l, problem));
          } else if (state.notice case final notice?) {
            final message = switch (notice) {
              BillingNotice.success => l.billingSuccess,
              BillingNotice.noPurchases => l.billingNoPurchases,
              BillingNotice.pending => l.billingPending,
              BillingNotice.canceled => l.billingCanceled,
              BillingNotice.inactive => l.billingInactive,
            };
            AppNotification.show(
              AppNotificationData(
                type: notice == BillingNotice.success
                    ? AppNotificationType.success
                    : AppNotificationType.information,
                message: message,
              ),
            );
          }
        },
        child: child,
      );
}
