import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';

final _openLogoutDialogs = Expando<bool>();

Future<void> showLogoutConfirmation(BuildContext context) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  if (_openLogoutDialogs[navigator] == true) return;
  final session = context.read<SessionBloc>();
  final previousSession = session.state;
  final l10n = context.l10n;
  _openLogoutDialogs[navigator] = true;
  try {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('logoutConfirmationDialog'),
        title: Text(l10n.logoutConfirmationTitle),
        titleTextStyle: Theme.of(dialogContext).textTheme.titleLarge,
        content: Text(l10n.logoutConfirmationMessage),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.space6,
          0,
          AppSpacing.space6,
          AppSpacing.space6,
        ),
        actions: <Widget>[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: TextButton(
                    key: const Key('logoutCancelButton'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(64, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space2,
                        vertical: AppSpacing.space3,
                      ),
                    ),
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: Text(
                      l10n.placementLogoutCancel,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: FilledButton(
                    key: const Key('logoutConfirmButton'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(64, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space2,
                        vertical: AppSpacing.space3,
                      ),
                    ),
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: Text(l10n.logoutButton, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (confirmed == true &&
        context.mounted &&
        !session.isClosed &&
        session.state == previousSession) {
      session.add(const SessionLogoutRequested());
    }
  } finally {
    _openLogoutDialogs[navigator] = false;
  }
}
