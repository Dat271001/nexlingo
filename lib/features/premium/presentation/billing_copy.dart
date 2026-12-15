import 'package:flutter/foundation.dart';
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
      BillingProblem.unavailable =>
        defaultTargetPlatform == TargetPlatform.iOS
            ? l.billingAppleUnavailable
            : l.billingItemUnavailable,
      BillingProblem.offerChanged => l.billingOfferChanged,
      BillingProblem.alreadyOwned =>
        defaultTargetPlatform == TargetPlatform.iOS
            ? l.billingAppleOwned
            : l.billingAlreadyOwned,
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

final class BillingFeedback extends StatefulWidget {
  const BillingFeedback({required this.cubit, required this.child, super.key});
  final BillingCubit cubit;
  final Widget child;
  @override
  State<BillingFeedback> createState() => _BillingFeedbackState();
}

final class _BillingFeedbackState extends State<BillingFeedback> {
  AppNotificationData? _owned;

  void _dismissOwned() {
    if (_owned != null && identical(_owned, AppNotification.listenable.value)) {
      AppNotification.dismissCurrent();
    }
    _owned = null;
  }

  @override
  void dispose() {
    final owned = _owned;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (owned != null && identical(owned, AppNotification.listenable.value)) {
        AppNotification.dismissCurrent();
      }
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<BillingCubit, BillingState>(
        bloc: widget.cubit,
        listenWhen: (previous, next) =>
            previous.noticeId != next.noticeId ||
            (next.noticeId == 0 &&
                next.load == BillingLoad.initial &&
                next.action == BillingAction.idle),
        listener: (context, state) {
          if (state.load == BillingLoad.initial && state.noticeId == 0) {
            _dismissOwned();
            return;
          }
          final l = context.l10n;
          if (state.problem case final problem?) {
            if (state.suppressProblemFeedback) {
              _dismissOwned();
              return;
            }
            // Play owns checkout error UI; do not report it a second time.
            if (state.storeCheckoutFailure) {
              _dismissOwned();
              return;
            }
            AppNotification.showError(message: billingProblemText(l, problem));
          } else if (state.notice case final notice?) {
            final message = switch (notice) {
              BillingNotice.success => l.billingSuccess,
              BillingNotice.restored => l.billingRestored,
              BillingNotice.noPurchases => l.billingNoPurchases,
              BillingNotice.pending => l.billingPending,
              BillingNotice.canceled => l.billingCanceled,
              BillingNotice.inactive => l.billingInactive,
            };
            AppNotification.show(
              AppNotificationData(
                type:
                    notice == BillingNotice.success ||
                        notice == BillingNotice.restored
                    ? AppNotificationType.success
                    : AppNotificationType.information,
                message: message,
              ),
            );
          } else {
            return;
          }
          _owned = AppNotification.listenable.value;
        },
        child: widget.child,
      );
}
