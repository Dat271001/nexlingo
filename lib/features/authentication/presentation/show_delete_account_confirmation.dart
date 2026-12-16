import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';

final _openDeleteDialogs = Expando<bool>();

Future<void> showDeleteAccountConfirmation(
  BuildContext context, {
  required VoidCallback? onManageSubscriptions,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final session = context.read<SessionBloc>();
  final previous = session.state;
  if (_openDeleteDialogs[navigator] == true ||
      previous is! SessionAuthenticated ||
      previous.isDeletingAccount) {
    return;
  }
  final l = context.l10n;
  // Settings can open before StoreKit has reported the account's subscriptions.
  final apple = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  SessionState expectedSession = previous;
  _openDeleteDialogs[navigator] = true;
  try {
    await showNexLingoDialog(
      context: context,
      dialogKey: const Key('deleteAccountConfirmationDialog'),
      title: l.deleteAccountConfirmationTitle,
      message: apple ? null : l.deleteAccountConfirmationMessage,
      body: apple
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.deleteAccountConfirmationMessage),
                const SizedBox(height: AppSpacing.space3),
                Text(l.deleteAccountAppleSubscriptionWarning),
                TextButton(
                  key: const Key('deleteAccountManageSubscriptions'),
                  onPressed: onManageSubscriptions,
                  child: Text(l.billingManage),
                ),
              ],
            )
          : null,
      icon: Icons.person_remove_outlined,
      destructive: true,
      primaryLabel: l.deleteAccountButton,
      primaryKey: const Key('deleteAccountConfirmButton'),
      secondaryLabel: l.placementLogoutCancel,
      secondaryKey: const Key('deleteAccountCancelButton'),
      onPrimary: () async {
        if (!context.mounted ||
            session.isClosed ||
            session.state != expectedSession) {
          return true;
        }
        final completed = session.stream.firstWhere(
          (next) => next is! SessionAuthenticated || !next.isDeletingAccount,
        );
        session.add(SessionAccountDeletionRequested(userId: previous.user.id));
        try {
          final next = await completed;
          if (next is SessionAuthenticated &&
              next.accountDeletionFailure != null) {
            expectedSession = next;
            return false;
          }
          return true;
        } on StateError {
          // Session disposal must not leave a pending confirmation callback.
          return true;
        }
      },
    );
  } finally {
    _openDeleteDialogs[navigator] = false;
  }
}
